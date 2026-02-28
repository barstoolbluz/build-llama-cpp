# llama.cpp (git HEAD) for NVIDIA B200, GB200 (SM100) — AVX-512 BF16 — CUDA 12.9 (driver 560+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "100"; isa = "avx512bf16"; cudaVersion = "12_9"; useLatestSource = true; }
