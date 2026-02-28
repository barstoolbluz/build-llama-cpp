# llama.cpp (git HEAD) for NVIDIA B300, GB300 (SM103) — AVX-512 — CUDA 13.0 (driver 580+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "103"; isa = "avx512"; cudaVersion = "13_0"; useLatestSource = true; }
