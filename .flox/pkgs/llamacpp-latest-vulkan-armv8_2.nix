# llama.cpp (git HEAD) with Vulkan GPU acceleration — ARMv8.2 (aarch64)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "vulkan"; isa = "armv8_2"; useLatestSource = true; }
