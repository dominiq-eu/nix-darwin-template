#! /usr/bin/env bash
#

# Update the nix package sources
cd ~/.config/nix && nix flake update

# Rebuild aka. update and apply the configuration
if ! sudo darwin-rebuild switch --flake ~/.config/nix; then
  exit 255
fi

