# llama.cpp (git HEAD) for NVIDIA GB200 (SM100) — ARMv8.2 — CUDA 12.8 (driver 550+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "100"; isa = "armv8_2"; cudaVersion = "12_8"; useLatestSource = true; }
