# llama.cpp (git HEAD) for NVIDIA A40, RTX 3090 (SM86) — AVX2 — CUDA 12.8 (driver 550+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "86"; isa = "avx2"; cudaVersion = "12_8"; useLatestSource = true; }
