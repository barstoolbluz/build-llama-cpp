# llama.cpp (git HEAD) for NVIDIA H100, H200, L40S (SM90) — AVX — CUDA 12.8 (driver 550+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "90"; isa = "avx"; cudaVersion = "12_8"; useLatestSource = true; }
