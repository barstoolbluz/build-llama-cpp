# llama.cpp (git HEAD) for NVIDIA B200, GB200 (SM100) — AVX-512 VNNI — CUDA 13.0 (driver 580+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "100"; isa = "avx512vnni"; cudaVersion = "13_0"; useLatestSource = true; }
