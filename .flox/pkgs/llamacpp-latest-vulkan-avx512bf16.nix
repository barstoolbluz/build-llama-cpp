# llama.cpp (git HEAD) with Vulkan GPU acceleration — AVX-512 BF16 (x86_64)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "vulkan"; isa = "avx512bf16"; useLatestSource = true; }
