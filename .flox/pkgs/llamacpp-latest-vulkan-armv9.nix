# llama.cpp (git HEAD) with Vulkan GPU acceleration — ARMv9 (aarch64)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "vulkan"; isa = "armv9"; useLatestSource = true; }
