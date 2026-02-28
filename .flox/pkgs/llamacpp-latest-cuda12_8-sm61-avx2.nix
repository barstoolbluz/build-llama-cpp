# llama.cpp (git HEAD) for NVIDIA P40, GTX 1080 Ti (SM61) — AVX2 — CUDA 12.8 (driver 550+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "61"; isa = "avx2"; cudaVersion = "12_8"; useLatestSource = true; }
