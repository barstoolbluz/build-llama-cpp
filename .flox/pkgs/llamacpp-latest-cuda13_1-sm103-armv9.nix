# llama.cpp (git HEAD) for NVIDIA GB300 (SM103) — ARMv9 — CUDA 13.1 (driver 590+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "103"; isa = "armv9"; cudaVersion = "13_1"; useLatestSource = true; }
