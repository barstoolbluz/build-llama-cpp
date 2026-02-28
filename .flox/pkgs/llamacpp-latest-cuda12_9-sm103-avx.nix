# llama.cpp (git HEAD) for NVIDIA B300, GB300 (SM103) — AVX — CUDA 12.9 (driver 560+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "103"; isa = "avx"; cudaVersion = "12_9"; useLatestSource = true; }
