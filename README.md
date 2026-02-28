# build-llamacpp

Flox-based parametric build system for llama.cpp with 102 architecture-optimized variants across CUDA, CPU (OpenBLAS), and Vulkan backends.

## Quick Start

```bash
# Build CPU-optimized variant
flox build llamacpp-cpu-avx2
./result-llamacpp-cpu-avx2/bin/llama-cli --version

# Build CUDA variant (requires NVIDIA GPU + driver)
flox build llamacpp-cuda12_9-sm90-avx2
./result-llamacpp-cuda12_9-sm90-avx2/bin/llama-cli --version

# Build Vulkan variant
flox build llamacpp-vulkan-avx2
./result-llamacpp-vulkan-avx2/bin/llama-cli --version
```

## Variant Selection Guide

### Which variant do I need?

1. **Know your GPU**: Check your NVIDIA GPU's SM architecture (see table below)
2. **Know your CPU**: Check which ISA your CPU supports (`lscpu | grep Flags`)
3. **Pick your backend**: CUDA (best for NVIDIA GPUs), Vulkan (cross-vendor GPU), CPU (no GPU)

### Naming Convention

```
llamacpp-cuda{12_9|12_8}-sm{XX}-{isa}   # CUDA variants
llamacpp-cpu-{isa}                        # CPU-only variants
llamacpp-vulkan-{isa}                     # Vulkan variants
```

## Build Matrix

### CUDA Variants (88)

| SM | Architecture | GPUs | CUDA Versions | x86_64 ISAs | aarch64 ISAs |
|----|-------------|------|---------------|-------------|--------------|
| 61 | Pascal | P40, GTX 1080 Ti | 12.9, 12.8 | avx, avx2 | — |
| 75 | Turing | T4, RTX 2080 Ti | 12.9, 12.8 | avx, avx2, avx512, avx512bf16, avx512vnni | — |
| 80 | Ampere | A100, A30 | 12.9, 12.8 | avx, avx2, avx512, avx512bf16, avx512vnni | — |
| 86 | Ampere | A40, RTX 3090 | 12.9, 12.8 | avx, avx2, avx512, avx512bf16, avx512vnni | — |
| 89 | Ada Lovelace | L40, RTX 4090 | 12.9, 12.8 | avx, avx2, avx512, avx512bf16, avx512vnni | — |
| 90 | Hopper | H100, H200, L40S | 12.9, 12.8 | avx, avx2, avx512, avx512bf16, avx512vnni | armv8_2, armv9 (GH200) |
| 100 | Blackwell | B200, GB200 | 12.9, 12.8 | avx, avx2, avx512, avx512bf16, avx512vnni | armv8_2, armv9 (GB200) |
| 103 | Blackwell Ultra | B300, GB300 | 12.9 only | avx, avx2, avx512, avx512bf16, avx512vnni | armv9 (GB300) |
| 120 | Vera Rubin | R100 | 12.9, 12.8 | avx, avx2, avx512, avx512bf16, avx512vnni | — |

### CPU Variants (7)

| ISA | Platform | Flags |
|-----|----------|-------|
| avx | x86_64 | `-mavx` |
| avx2 | x86_64 | `-mavx2 -mfma -mf16c` |
| avx512 | x86_64 | `-mavx512f -mavx512dq -mavx512vl -mavx512bw -mfma` |
| avx512bf16 | x86_64 | AVX-512 + BF16 |
| avx512vnni | x86_64 | AVX-512 + VNNI |
| armv8_2 | aarch64 | `-march=armv8.2-a+fp16+dotprod` |
| armv9 | aarch64 | `-march=armv9-a+sve2+bf16+i8mm` |

### Vulkan Variants (7)

Same ISA matrix as CPU variants, with Vulkan GPU acceleration enabled.

## CUDA Driver Requirements

| CUDA Version | Minimum Driver |
|-------------|---------------|
| 12.9 | 560+ |
| 12.8 | 550+ |

## ISA Detection

```bash
# Check x86_64 CPU capabilities
lscpu | grep -oP '(avx512[a-z]*|avx2|avx|fma)' | sort -u

# Check aarch64 CPU capabilities
lscpu | grep -oP '(sve2|bf16|i8mm|asimd)' | sort -u

# Check NVIDIA GPU SM architecture
nvidia-smi --query-gpu=compute_cap --format=csv,noheader
```

## Architecture

This repository uses a **parametric builder** pattern. All build logic lives in a single `mkLlamaCpp.nix` function with three lookup tables. Each of the 102 variant files is a 3-line wrapper that passes parameters to the builder.

```
.flox/pkgs/lib/mkLlamaCpp.nix    # Parametric builder (single source of truth)
.flox/pkgs/lib/cpu-isa.nix       # ISA → flags + platform
.flox/pkgs/lib/gpu-metadata.nix  # SM → capability, GPU names, constraints
.flox/pkgs/lib/cuda-metadata.nix # CUDA version → overlay, min driver
scripts/generate-variants.sh     # Generates all 102 wrapper files
```

## Publishing

```bash
# Publish to personal catalog
flox publish llamacpp-cpu-avx2

# Publish to organization
flox publish -o myorg llamacpp-cuda12_9-sm90-avx2
```
