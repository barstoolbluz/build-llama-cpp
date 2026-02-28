# llama.cpp (git HEAD) for NVIDIA A40, RTX 3090 (SM86) — AVX2 — CUDA 13.1 (driver 590+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "86"; isa = "avx2"; cudaVersion = "13_1"; useLatestSource = true; }
