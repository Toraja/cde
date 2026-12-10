#!/bin/bash
set -e

mise exec helm --command 'helm completion fish > ~/.config/fish/completions/helm.fish && \
  helm plugin list | grep --word-regexp diff > /dev/null || helm plugin install https://github.com/databus23/helm-diff --verify=false'
