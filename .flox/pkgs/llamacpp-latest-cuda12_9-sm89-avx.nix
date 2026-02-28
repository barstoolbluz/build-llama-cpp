# llama.cpp (git HEAD) for NVIDIA L40, RTX 4090 (SM89) — AVX — CUDA 12.9 (driver 560+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "89"; isa = "avx"; cudaVersion = "12_9"; useLatestSource = true; }
