# llama.cpp (git HEAD) for NVIDIA A40, RTX 3090 (SM86) — AVX-512 VNNI — CUDA 12.9 (driver 560+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "86"; isa = "avx512vnni"; cudaVersion = "12_9"; useLatestSource = true; }
