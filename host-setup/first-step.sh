#!/bin/bash

set -euo pipefail

script_dir=$(dirname "$0")
repo_root=$(git rev-parse --show-toplevel)
fixture_dir=$repo_root/host-setup/fixtures
PATH="$HOME/.local/bin:$PATH"

_base() {
  sudo apt-get update
  sudo apt-get install --no-install-recommends --yes \
    curl
}

_bashrc() {
  # Create shell directories
  mkdir --parents ~/.bashrc.d ~/.local/share/bash-completion/completions/ ~/.config/fish/{completions,conf.d}

  # Setup bashrc
  grep --quiet '# Added by host setup' ~/.bashrc || cat $fixture_dir/bashrc >>~/.bashrc
}

_mise() {
  curl --location --silent --show-error --fail --retry 5 --retry-delay 3 https://mise.run | sh

  mise completion --include-bash-completion-lib bash >~/.local/share/bash-completion/completions/mise.bash
  mise activate bash >~/.bashrc.d/mise.bash

  cp --recursive $fixture_dir/fish ~/.config/
  mise completion fish >~/.config/fish/completions/mise.fish
}

_mise_install() {
  cp --recursive $fixture_dir/mise ~/.config/
  mise install
}

_ghrls() {
  curl --proto '=https' --tlsv1.2 -LsSf https://github.com/Toraja/github-release-downloader/releases/latest/download/github-release-downloader-installer.sh | sh
  ghrls completion fish >~/.config/fish/completions/ghrls.fish
}

_encrypt() {
  email='cde@localhost'

  read -s -p 'Enter GPG key passphrase: ' pass
  printf '%s' "$pass" | gpg --batch --pinentry-mode loopback --passphrase-fd "0" --quick-generate-key "cde <${email}>" default default 1y
  unset pass

  sops encrypt --pgp $(gpg --with-colons --fingerprint "$email" | awk -F: '$1=="fpr" {print $10; exit}') $repo_root/.env >$repo_root/.enc.env

  rm $repo_root/.env
}

main() {
  _base
  _bashrc
  _mise
  _mise_install
  _ghrls
  _encrypt
}

if [[ $# -eq 0 ]]; then
  main
else
  case "${1}" in
  _base | _bashrc | _mise | _mise_install | _ghrls | _encrypt) "$@" ;;
  *)
    echo "Usage: $0 [_base | _bashrc | _mise | _mise_install | _ghrls | _encrypt]" >&2; exit 1
    ;;
  esac
fi
