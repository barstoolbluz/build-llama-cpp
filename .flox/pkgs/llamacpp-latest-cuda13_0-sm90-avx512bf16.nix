# llama.cpp (git HEAD) for NVIDIA H100, H200, L40S (SM90) — AVX-512 BF16 — CUDA 13.0 (driver 580+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "90"; isa = "avx512bf16"; cudaVersion = "13_0"; useLatestSource = true; }
