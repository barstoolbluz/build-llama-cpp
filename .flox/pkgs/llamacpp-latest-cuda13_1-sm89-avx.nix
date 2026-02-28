# llama.cpp (git HEAD) for NVIDIA L40, RTX 4090 (SM89) — AVX — CUDA 13.1 (driver 590+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "89"; isa = "avx"; cudaVersion = "13_1"; useLatestSource = true; }
