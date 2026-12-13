#!/usr/bin/env bash
# Update the whole system: bump flake inputs, rebuild NixOS, then switch
# home-manager. Same steps as README.md, stopping at the first failure.

set -euo pipefail

DOTFILES="${DOTFILES:-$HOME/dotfiles}"
cd "$DOTFILES"

step() { printf '\n\e[34m==> %s\e[0m\n' "$*"; }

step "Updating flake inputs"
nix flake update

step "Rebuilding NixOS"
sudo nixos-rebuild switch --flake .

step "Switching home-manager"
home-manager switch --flake .

printf '\n\e[32mSystem updated.\e[0m\n'
