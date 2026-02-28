# llama.cpp (git HEAD) for NVIDIA A40, RTX 3090 (SM86) — AVX — CUDA 13.1 (driver 590+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "86"; isa = "avx"; cudaVersion = "13_1"; useLatestSource = true; }
