# llama.cpp (git HEAD) for NVIDIA GB200 (SM100) — ARMv8.2 — CUDA 13.1 (driver 590+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "100"; isa = "armv8_2"; cudaVersion = "13_1"; useLatestSource = true; }
