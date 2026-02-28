# llama.cpp (git HEAD) for NVIDIA R100 (SM120) — AVX-512 BF16 — CUDA 12.8 (driver 550+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "120"; isa = "avx512bf16"; cudaVersion = "12_8"; useLatestSource = true; }
