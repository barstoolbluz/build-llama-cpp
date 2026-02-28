# llama.cpp (git HEAD) for NVIDIA GB200 (SM100) — ARMv9 — CUDA 12.8 (driver 550+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "100"; isa = "armv9"; cudaVersion = "12_8"; useLatestSource = true; }
