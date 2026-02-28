# llama.cpp (git HEAD) CPU-only with OpenBLAS — AVX2 (x86_64)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cpu"; isa = "avx2"; useLatestSource = true; }
