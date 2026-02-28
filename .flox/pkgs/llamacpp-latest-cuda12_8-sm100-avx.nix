# llama.cpp (git HEAD) for NVIDIA B200, GB200 (SM100) — AVX — CUDA 12.8 (driver 550+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "100"; isa = "avx"; cudaVersion = "12_8"; useLatestSource = true; }
