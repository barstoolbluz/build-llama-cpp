# llama.cpp (git HEAD) for NVIDIA B300, GB300 (SM103) — AVX — CUDA 13.1 (driver 590+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "103"; isa = "avx"; cudaVersion = "13_1"; useLatestSource = true; }
