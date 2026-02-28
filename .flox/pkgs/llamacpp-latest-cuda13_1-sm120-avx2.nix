# llama.cpp (git HEAD) for NVIDIA R100 (SM120) — AVX2 — CUDA 13.1 (driver 590+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "120"; isa = "avx2"; cudaVersion = "13_1"; useLatestSource = true; }
