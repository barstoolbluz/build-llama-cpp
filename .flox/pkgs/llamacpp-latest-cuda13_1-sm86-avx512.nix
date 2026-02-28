# llama.cpp (git HEAD) for NVIDIA A40, RTX 3090 (SM86) — AVX-512 — CUDA 13.1 (driver 590+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "86"; isa = "avx512"; cudaVersion = "13_1"; useLatestSource = true; }
