# llama.cpp (git HEAD) for NVIDIA A100, A30 (SM80) — AVX-512 VNNI — CUDA 12.8 (driver 550+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "80"; isa = "avx512vnni"; cudaVersion = "12_8"; useLatestSource = true; }
