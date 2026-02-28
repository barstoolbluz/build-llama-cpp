# llama.cpp (git HEAD) for NVIDIA GH200 (SM90) — ARMv8.2 — CUDA 12.9 (driver 560+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "90"; isa = "armv8_2"; cudaVersion = "12_9"; useLatestSource = true; }
