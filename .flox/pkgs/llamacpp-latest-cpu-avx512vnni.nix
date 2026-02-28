# llama.cpp (git HEAD) CPU-only with OpenBLAS — AVX-512 VNNI (x86_64)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cpu"; isa = "avx512vnni"; useLatestSource = true; }
