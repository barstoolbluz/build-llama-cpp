# llama.cpp (git HEAD) — platform-detecting default (CUDA fat binary / Metal / CPU)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCppDefault.nix { useLatestSource = true; }
