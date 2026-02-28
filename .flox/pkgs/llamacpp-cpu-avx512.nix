# llama.cpp CPU-only with OpenBLAS — AVX-512 (x86_64)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cpu"; isa = "avx512"; }
