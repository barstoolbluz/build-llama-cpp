# llama.cpp (git HEAD) for NVIDIA L40, RTX 4090 (SM89) — AVX-512 BF16 — CUDA 13.0 (driver 580+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "89"; isa = "avx512bf16"; cudaVersion = "13_0"; useLatestSource = true; }
