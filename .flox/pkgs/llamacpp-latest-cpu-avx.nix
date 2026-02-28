# llama.cpp (git HEAD) CPU-only with OpenBLAS — AVX (x86_64)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cpu"; isa = "avx"; useLatestSource = true; }
