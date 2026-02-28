# llama.cpp (git HEAD) CPU-only with OpenBLAS — ARMv8.2 (aarch64)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cpu"; isa = "armv8_2"; useLatestSource = true; }
