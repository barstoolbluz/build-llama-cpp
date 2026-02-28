# llama.cpp (git HEAD) with Vulkan GPU acceleration — AVX2 (x86_64)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "vulkan"; isa = "avx2"; useLatestSource = true; }
