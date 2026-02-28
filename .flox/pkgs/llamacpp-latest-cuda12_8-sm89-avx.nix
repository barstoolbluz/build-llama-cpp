# llama.cpp (git HEAD) for NVIDIA L40, RTX 4090 (SM89) — AVX — CUDA 12.8 (driver 550+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "89"; isa = "avx"; cudaVersion = "12_8"; useLatestSource = true; }
