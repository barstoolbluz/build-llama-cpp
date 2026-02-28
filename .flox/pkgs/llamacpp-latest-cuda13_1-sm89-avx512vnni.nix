# llama.cpp (git HEAD) for NVIDIA L40, RTX 4090 (SM89) — AVX-512 VNNI — CUDA 13.1 (driver 590+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "89"; isa = "avx512vnni"; cudaVersion = "13_1"; useLatestSource = true; }
