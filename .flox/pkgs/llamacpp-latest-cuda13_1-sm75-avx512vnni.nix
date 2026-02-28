# llama.cpp (git HEAD) for NVIDIA T4, RTX 2080 Ti (SM75) — AVX-512 VNNI — CUDA 13.1 (driver 590+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "75"; isa = "avx512vnni"; cudaVersion = "13_1"; useLatestSource = true; }
