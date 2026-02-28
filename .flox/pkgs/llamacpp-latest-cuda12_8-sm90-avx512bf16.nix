# llama.cpp (git HEAD) for NVIDIA H100, H200, L40S (SM90) — AVX-512 BF16 — CUDA 12.8 (driver 550+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "90"; isa = "avx512bf16"; cudaVersion = "12_8"; useLatestSource = true; }
