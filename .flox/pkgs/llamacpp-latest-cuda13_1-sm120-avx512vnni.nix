# llama.cpp (git HEAD) for NVIDIA R100 (SM120) — AVX-512 VNNI — CUDA 13.1 (driver 590+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "120"; isa = "avx512vnni"; cudaVersion = "13_1"; useLatestSource = true; }
