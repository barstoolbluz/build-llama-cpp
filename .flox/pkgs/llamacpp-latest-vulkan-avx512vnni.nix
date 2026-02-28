# llama.cpp (git HEAD) with Vulkan GPU acceleration — AVX-512 VNNI (x86_64)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "vulkan"; isa = "avx512vnni"; useLatestSource = true; }
