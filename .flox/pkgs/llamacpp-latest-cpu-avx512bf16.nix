# llama.cpp (git HEAD) CPU-only with OpenBLAS — AVX-512 BF16 (x86_64)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cpu"; isa = "avx512bf16"; useLatestSource = true; }
