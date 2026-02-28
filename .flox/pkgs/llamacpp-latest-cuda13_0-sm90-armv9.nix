# llama.cpp (git HEAD) for NVIDIA GH200 (SM90) — ARMv9 — CUDA 13.0 (driver 580+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "90"; isa = "armv9"; cudaVersion = "13_0"; useLatestSource = true; }
