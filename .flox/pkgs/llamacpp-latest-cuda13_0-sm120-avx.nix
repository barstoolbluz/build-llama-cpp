# llama.cpp (git HEAD) for NVIDIA R100 (SM120) — AVX — CUDA 13.0 (driver 580+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "120"; isa = "avx"; cudaVersion = "13_0"; useLatestSource = true; }
