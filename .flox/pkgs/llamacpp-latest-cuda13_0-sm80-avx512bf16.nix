# llama.cpp (git HEAD) for NVIDIA A100, A30 (SM80) — AVX-512 BF16 — CUDA 13.0 (driver 580+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "80"; isa = "avx512bf16"; cudaVersion = "13_0"; useLatestSource = true; }
