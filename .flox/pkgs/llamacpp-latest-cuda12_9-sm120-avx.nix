# llama.cpp (git HEAD) for NVIDIA R100 (SM120) — AVX — CUDA 12.9 (driver 560+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "120"; isa = "avx"; cudaVersion = "12_9"; useLatestSource = true; }
