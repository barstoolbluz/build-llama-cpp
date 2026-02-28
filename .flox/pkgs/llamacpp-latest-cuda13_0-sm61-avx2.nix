# llama.cpp (git HEAD) for NVIDIA P40, GTX 1080 Ti (SM61) — AVX2 — CUDA 13.0 (driver 580+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "61"; isa = "avx2"; cudaVersion = "13_0"; useLatestSource = true; }
