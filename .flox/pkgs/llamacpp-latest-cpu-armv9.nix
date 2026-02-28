# llama.cpp (git HEAD) CPU-only with OpenBLAS — ARMv9 (aarch64)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cpu"; isa = "armv9"; useLatestSource = true; }
