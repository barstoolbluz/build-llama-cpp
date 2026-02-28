# llama.cpp (git HEAD) with Vulkan GPU acceleration — AVX (x86_64)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "vulkan"; isa = "avx"; useLatestSource = true; }
