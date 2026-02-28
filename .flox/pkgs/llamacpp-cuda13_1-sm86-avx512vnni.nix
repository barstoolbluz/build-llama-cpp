# llama.cpp for NVIDIA A40, RTX 3090 (SM86) — AVX-512 VNNI — CUDA 13.1 (driver 590+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "86"; isa = "avx512vnni"; cudaVersion = "13_1"; }
