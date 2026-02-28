# llama.cpp (git HEAD) for NVIDIA B200, GB200 (SM100) — AVX — CUDA 13.1 (driver 590+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "100"; isa = "avx"; cudaVersion = "13_1"; useLatestSource = true; }
