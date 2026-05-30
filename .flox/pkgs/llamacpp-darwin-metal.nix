# llama.cpp with Metal GPU acceleration — Apple Silicon (macOS aarch64)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "metal"; }
