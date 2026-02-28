# llama.cpp (git HEAD) for NVIDIA R100 (SM120) — AVX-512 — CUDA 13.1 (driver 590+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "120"; isa = "avx512"; cudaVersion = "13_1"; useLatestSource = true; }
