# llama.cpp (git HEAD) for NVIDIA GH200 (SM90) — ARMv9 — CUDA 13.1 (driver 590+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "90"; isa = "armv9"; cudaVersion = "13_1"; useLatestSource = true; }
