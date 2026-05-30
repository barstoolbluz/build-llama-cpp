# CLAUDE.md

This file provides guidance to Claude Code when working with code in this repository.

## Project Overview

This is a Flox-based repository that packages llama.cpp with per-architecture optimization. It uses a **parametric builder** pattern: a single `mkLlamaCpp.nix` function with lookup tables, where each variant file is a 3-line thin wrapper. All 396 variants (198 pinned + 198 latest) coexist on a single branch. A platform-detecting default (`llamacpp`) provides sensible defaults per platform (CUDA fat binary on x86_64-linux, Metal on aarch64-darwin, CPU on aarch64-linux).

## Architecture

### Parametric Builder Pattern

```
.flox/pkgs/lib/
├── mkLlamaCpp.nix        # Parametric builder for explicit variants
├── mkLlamaCppDefault.nix # Platform-detecting builder for default package
├── cpu-isa.nix           # 7 ISA definitions (5 x86_64 + 2 aarch64)
├── gpu-metadata.nix      # 9 SM architectures with capabilities and GPU names
└── cuda-metadata.nix     # CUDA version → overlay name, min driver, optional nixpkgs pin

.flox/pkgs/
├── llamacpp.nix               # Default: platform-detecting (CUDA fat / Metal / CPU)
├── llamacpp-latest.nix        # Default (git HEAD): platform-detecting
├── llamacpp-cuda*.nix         # 182 pinned CUDA variant wrappers (3 lines each)
├── llamacpp-cpu-*.nix         # 7 pinned CPU variant wrappers (3 lines each)
├── llamacpp-vulkan-*.nix      # 7 pinned Vulkan variant wrappers (3 lines each)
├── llamacpp-darwin-metal.nix  # 1 pinned Metal variant (Apple Silicon)
├── llamacpp-latest-cuda*.nix  # 182 latest CUDA variant wrappers (3 lines each)
├── llamacpp-latest-cpu-*.nix  # 7 latest CPU variant wrappers (3 lines each)
├── llamacpp-latest-vulkan-*.nix # 7 latest Vulkan variant wrappers (3 lines each)
└── llamacpp-latest-darwin-metal.nix # 1 latest Metal variant (Apple Silicon)
```

Each variant file is a 3-line wrapper:
```nix
# Pinned variant (uses nixpkgs llama-cpp version):
# llama.cpp for NVIDIA H100/H200/L40S (SM90) — AVX2 — CUDA 12.9 (driver 560+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "90"; isa = "avx2"; cudaVersion = "12_9"; }

# Latest variant (builds from git HEAD):
# llama.cpp (git HEAD) for NVIDIA H100/H200/L40S (SM90) — AVX2 — CUDA 12.9 (driver 560+)
{ pkgs ? import <nixpkgs> {} }:
import ./lib/mkLlamaCpp.nix { backend = "cuda"; sm = "90"; isa = "avx2"; cudaVersion = "12_9"; useLatestSource = true; }
```

### Variant Matrix (396 total = 198 pinned + 198 latest)

| Backend | Pinned | Latest | Description |
|---------|--------|--------|-------------|
| Default | 1      | 1      | Platform-detecting: CUDA fat binary / Metal / CPU |
| CUDA    | 182    | 182    | SM61–SM120 × ISA × CUDA 12.9/12.8/13.0/13.1 |
| CPU     | 7      | 7      | 5 x86_64 + 2 aarch64, OpenBLAS acceleration |
| Vulkan  | 7      | 7      | 5 x86_64 + 2 aarch64, Vulkan GPU acceleration |
| Metal   | 1      | 1      | Apple Silicon (aarch64-darwin), Metal GPU acceleration |

### Default Package (`llamacpp`)

The `llamacpp` package auto-detects the platform and builds with sensible defaults:

| Platform | Backend | ISA | CUDA | SM targets |
|----------|---------|-----|------|------------|
| x86_64-linux | CUDA fat binary | AVX2 | 12.9 (driver 560+) | All (SM61–SM120) |
| aarch64-darwin | Metal | — | — | — |
| aarch64-linux | CPU (OpenBLAS) | ARMv8.2 | — | — |

Use `flox install owner/llamacpp` on any platform. For maximum per-hardware optimization, use the explicit variant names below.

**Pinned variants** build the llama-cpp version from the nixpkgs pin (stable, reproducible).
**Latest variants** build from llama.cpp git HEAD (bleeding-edge, inherently fragile — nixpkgs patches are skipped).

### Naming Convention

Default (platform-detecting):
- Pinned: `llamacpp`
- Latest: `llamacpp-latest`

Explicit variants — Pinned (nixpkgs):
- CUDA: `llamacpp-cuda{12_9|12_8|13_0|13_1}-sm{XX}-{isa}`
- CPU: `llamacpp-cpu-{isa}`
- Vulkan: `llamacpp-vulkan-{isa}`
- Metal: `llamacpp-darwin-metal`

Explicit variants — Latest (git HEAD):
- CUDA: `llamacpp-latest-cuda{12_9|12_8|13_0|13_1}-sm{XX}-{isa}`
- CPU: `llamacpp-latest-cpu-{isa}`
- Vulkan: `llamacpp-latest-vulkan-{isa}`
- Metal: `llamacpp-latest-darwin-metal`

### Matrix Constraints

- SM61 (Pascal): restricted to `avx` and `avx2` ISAs only
- SM103 (Blackwell Ultra): CUDA 12.9, 13.0, 13.1 only (no 12.8)
- aarch64 ISAs only available for SM90, SM100, SM103

## Common Commands

```bash
# Build the default (auto-detects platform)
flox build llamacpp
flox build llamacpp-latest

# Build an explicit variant
flox build llamacpp-cpu-avx2
flox build llamacpp-cuda12_9-sm90-avx2
flox build llamacpp-vulkan-avx512
flox build llamacpp-darwin-metal

# Build a latest (git HEAD) explicit variant
flox build llamacpp-latest-cpu-avx2
flox build llamacpp-latest-cuda12_9-sm90-avx2
flox build llamacpp-latest-darwin-metal

# Test built executable
./result-llamacpp-cpu-avx2/bin/llama-cli --version

# Regenerate variant files (after modifying lookup tables or constraints)
bash scripts/generate-variants.sh

# Count variants
ls .flox/pkgs/llamacpp*.nix | wc -l           # 396 total
ls .flox/pkgs/llamacpp-latest*.nix | wc -l    # 198 latest

# Publish a variant
flox publish llamacpp-cpu-avx2
flox publish -o myorg llamacpp-cuda12_9-sm90-avx2
```

## Development Guidelines

### Updating llama.cpp Version

Update the default nixpkgs pin in both `.flox/pkgs/lib/mkLlamaCpp.nix` and `.flox/pkgs/lib/mkLlamaCppDefault.nix` — the `nixpkgsUrl`. All pinned variants using the default pin automatically use the new version. CUDA 13.x variants use a separate nixpkgs pin defined in `cuda-metadata.nix` (via the `nixpkgsPin` field) until the primary pin is updated to include CUDA 13.x packages. Latest variants are unaffected (they always fetch git HEAD).

### Adding a New SM Architecture

1. Add entry to `.flox/pkgs/lib/gpu-metadata.nix`
2. Add capability to `allCapabilities` in `.flox/pkgs/lib/mkLlamaCppDefault.nix`
3. Update `scripts/generate-variants.sh` arrays (`ALL_SMS`, etc.)
4. Run `bash scripts/generate-variants.sh`
5. `git add .flox/pkgs/llamacpp-*.nix`

### Adding a New ISA

1. Add entry to `.flox/pkgs/lib/cpu-isa.nix`
2. Update `scripts/generate-variants.sh` ISA arrays
3. Run `bash scripts/generate-variants.sh`
4. `git add .flox/pkgs/llamacpp-*.nix`

### Adding a New CUDA Version

1. Add entry to `.flox/pkgs/lib/cuda-metadata.nix`
2. Update `scripts/generate-variants.sh` CUDA arrays
3. Run `bash scripts/generate-variants.sh`
4. `git add .flox/pkgs/llamacpp-*.nix`

### Modifying Build Logic

Edit `.flox/pkgs/lib/mkLlamaCpp.nix` — changes apply to all explicit variants (394). The default package uses `.flox/pkgs/lib/mkLlamaCppDefault.nix`.

## Key Design Decisions

1. **Parametric builder**: All build logic in `mkLlamaCpp.nix`. Bug fix or feature = one file edit.
2. **No Python dimension**: llama.cpp is C++. Override is just `llama-cpp.override { cudaSupport = true; }`.
3. **Platform derived from ISA**: `cpu-isa.nix` includes `platform`, so variant files don't specify it.
4. **Matrix constraints at generation time**: `generate-variants.sh` skips invalid combos. Builder trusts generated files.
5. **Same default nixpkgs pin as build-vllm**: `3143103d90a` for consistency. CUDA 13.x uses a second pin (`50f4bb32ac`) via `nixpkgsPin` in `cuda-metadata.nix` until the primary pin is updated.
6. **Latest source via `useLatestSource`**: When true, `builtins.fetchGit` fetches llama.cpp master, overrides `src`/`version`, and clears `patches`. Nix is lazy — `fetchGit` is only evaluated for latest variants; pinned variants are unaffected.
7. **Per-CUDA-version nixpkgs pin**: `cuda-metadata.nix` can specify a `nixpkgsPin` URL. When present, `mkLlamaCpp.nix` uses that pin instead of the default. This allows newer CUDA versions to use a newer nixpkgs without affecting existing builds.
8. **Platform-detecting default**: `mkLlamaCppDefault.nix` is a separate builder from `mkLlamaCpp.nix`. It uses `builtins.currentSystem` to auto-select backend (CUDA/Metal/CPU) and builds a CUDA fat binary (all SM architectures) on x86_64-linux. This avoids polluting the parametric builder with multi-SM logic. Explicit variants remain for users who want per-SM optimization.

## Commit Message Conventions

- Package updates: `llamacpp: update nixpkgs pin to <hash>`
- New variants: `llamacpp: add SM{XX} variants`
- Builder changes: `mkLlamaCpp: <description>`
- Infrastructure: `scripts:`, `manifest:`, etc.
