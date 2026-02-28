# Parametric llama.cpp builder
# Creates optimized llama.cpp variants for CUDA, CPU-only (OpenBLAS), and Vulkan backends.
#
# Arguments:
#   backend:         "cuda" | "cpu" | "vulkan"
#   sm:              SM architecture number (e.g., "90") — required for CUDA
#   isa:             CPU ISA key from cpu-isa.nix (e.g., "avx2", "armv9")
#   cudaVersion:     "12_9" | "12_8" — required for CUDA
#   useLatestSource: if true, build from latest llama.cpp git HEAD instead of nixpkgs pin
{ backend, sm ? null, isa, cudaVersion ? null, useLatestSource ? false }:

let
  # ── Lookup tables ─────────────────────────────────────────────────────
  cpuISAs  = import ./cpu-isa.nix;
  gpuMeta  = import ./gpu-metadata.nix;
  cudaMeta = import ./cuda-metadata.nix;

  # ── ISA configuration ────────────────────────────────────────────────
  isaConfig = cpuISAs.${isa};
  platform  = isaConfig.platform;

  # ── Backend flags ────────────────────────────────────────────────────
  isCuda   = backend == "cuda";
  isVulkan = backend == "vulkan";

  # ── CUDA-specific lookups ────────────────────────────────────────────
  smMeta   = if isCuda then gpuMeta.${sm}    else null;
  cudaInfo = if isCuda then cudaMeta.${cudaVersion} else null;

  # ── Latest source (only fetched when useLatestSource = true) ────────
  latestSrc = builtins.fetchGit {
    url = "https://github.com/ggml-org/llama.cpp";
    ref = "master";
  };

  # ── Variant naming ───────────────────────────────────────────────────
  prefix = if useLatestSource then "llamacpp-latest" else "llamacpp";
  variantName =
    if isCuda   then "${prefix}-cuda${cudaVersion}-sm${sm}-${isa}"
    else if isVulkan then "${prefix}-vulkan-${isa}"
    else "${prefix}-cpu-${isa}";

  # ── Description ──────────────────────────────────────────────────────
  gpuDisplayName =
    if isCuda then
      (if platform == "aarch64-linux" then smMeta.aarch64GpuNames else smMeta.gpuNames)
    else null;

  cudaDisplayVersion = builtins.replaceStrings [ "_" ] [ "." ] cudaVersion;

  sourceTag = if useLatestSource then " (git HEAD)" else "";
  description =
    if isCuda then
      "llama.cpp${sourceTag} for NVIDIA ${gpuDisplayName} (SM${sm}) — ${isaConfig.name} — CUDA ${cudaDisplayVersion} (driver ${cudaInfo.minDriver}+)"
    else if isVulkan then
      "llama.cpp${sourceTag} with Vulkan GPU acceleration — ${isaConfig.name}"
    else
      "llama.cpp${sourceTag} CPU-only with OpenBLAS — ${isaConfig.name}";

  # ── Nixpkgs pin selection ───────────────────────────────────────────
  defaultNixpkgsUrl = "https://github.com/NixOS/nixpkgs/archive/3143103d90a4715738aa7974377dce268617574d.tar.gz";
  nixpkgsUrl = if isCuda && cudaInfo ? nixpkgsPin
               then cudaInfo.nixpkgsPin
               else defaultNixpkgsUrl;

  nixpkgs_pinned = import (builtins.fetchTarball {
    url = nixpkgsUrl;
  }) ({
    config = {
      allowUnfree = true;
    } // (if isCuda then {
      cudaSupport = true;
      cudaCapabilities = [ smMeta.capability ];
    } else {});
  } // (if isCuda then {
    overlays = [ (final: prev: { cudaPackages = final.${cudaInfo.overlay}; }) ];
  } else {}));

  inherit (nixpkgs_pinned) lib;

in
  (nixpkgs_pinned.llama-cpp.override ({
    cudaSupport   = isCuda;
    vulkanSupport = isVulkan;
  })).overrideAttrs (oldAttrs: {
    pname = variantName;

    preConfigure = (oldAttrs.preConfigure or "") + ''
      export CXXFLAGS="${lib.concatStringsSep " " isaConfig.flags} $CXXFLAGS"
      export CFLAGS="${lib.concatStringsSep " " isaConfig.flags} $CFLAGS"
    '';

    meta = oldAttrs.meta // {
      inherit description;
      platforms = [ platform ];
    };
  } // (if useLatestSource then {
    version = "latest-${builtins.substring 0 7 latestSrc.rev}";
    src = latestSrc;
    patches = [];
    # nixpkgs passes -DLLAMA_BUILD_NUMBER:STRING=<version> to CMake, which ends up
    # as `int LLAMA_BUILD_NUMBER = <version>;` in build-info.cpp. A non-numeric
    # version like "latest-05728db" causes a compile error. Override to 0 and inject
    # the commit hash via LLAMA_BUILD_COMMIT instead.
    cmakeFlags = (lib.filter (f: !(lib.hasPrefix "-DLLAMA_BUILD_NUMBER" f)
                                && !(lib.hasPrefix "-DLLAMA_BUILD_COMMIT" f))
                   (oldAttrs.cmakeFlags or []))
      ++ [
        (lib.cmakeFeature "LLAMA_BUILD_NUMBER" "0")
        (lib.cmakeFeature "LLAMA_BUILD_COMMIT" (builtins.substring 0 7 latestSrc.rev))
      ];
    # nixpkgs postPatch deletes tools/server/public/index.html.gz (pre-built web UI)
    # and preConfigure rebuilds it via npm. For latest-source variants we skip the
    # npm rebuild (deps hash would be wrong) and use the pre-built assets from git.
    postPatch = "";
    # nixpkgs preConfigure reads a COMMIT file (from postFetch) and runs npm build.
    # Neither exists in a fetchGit checkout. Replace entirely — keep ISA flags only.
    # Commit is already injected via cmakeFlags above.
    preConfigure = ''
      export CXXFLAGS="${lib.concatStringsSep " " isaConfig.flags} $CXXFLAGS"
      export CFLAGS="${lib.concatStringsSep " " isaConfig.flags} $CFLAGS"
    '';
  } else {}) // (if isCuda then {
    requiredSystemFeatures = [ "big-parallel" ];
    NIX_BUILD_CORES = 16;
  } else {}))
