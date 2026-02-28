# llama.cpp (git HEAD) for NVIDIA T4, RTX 2080 Ti (SM75) — AVX — CUDA 13.0 (driver 580+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "75"; isa = "avx"; cudaVersion = "13_0"; useLatestSource = true; }
