# Platform-detecting default llama.cpp builder
# Produces a single "llamacpp" package with sensible defaults per platform:
#   x86_64-linux:   CUDA fat binary (all SM architectures), AVX2, CUDA 12.9
#   aarch64-darwin: Metal (Apple Silicon)
#   aarch64-linux:  CPU-only with OpenBLAS, ARMv8.2
#
# Arguments:
#   useLatestSource: if true, build from latest llama.cpp git HEAD instead of nixpkgs pin
{ useLatestSource ? false }:

let
  system = builtins.currentSystem;

  isCuda  = system == "x86_64-linux";
  isMetal = system == "aarch64-darwin";
  # aarch64-linux falls through to CPU-only

  # ── Nixpkgs pin (same as mkLlamaCpp.nix) ────────────────────────────
  nixpkgsUrl = "https://github.com/NixOS/nixpkgs/archive/3143103d90a4715738aa7974377dce268617574d.tar.gz";

  # ── All SM capabilities for fat CUDA binary ─────────────────────────
  allCapabilities = [
    "6.1"   # SM61 — Pascal (P40, GTX 1080 Ti)
    "7.5"   # SM75 — Turing (T4, RTX 2080 Ti)
    "8.0"   # SM80 — Ampere (A100, A30)
    "8.6"   # SM86 — Ampere (A40, RTX 3090)
    "8.9"   # SM89 — Ada Lovelace (L40, RTX 4090)
    "9.0"   # SM90 — Hopper (H100, H200, L40S)
    "10.0"  # SM100 — Blackwell (B200, GB200)
    "10.3"  # SM103 — Blackwell Ultra (B300, GB300)
    "12.0"  # SM120 — Vera Rubin (R100)
  ];

  nixpkgs_pinned = import (builtins.fetchTarball {
    url = nixpkgsUrl;
  }) ({
    config = {
      allowUnfree = true;
    } // (if isCuda then {
      cudaSupport = true;
      cudaCapabilities = allCapabilities;
    } else {});
  } // (if isCuda then {
    overlays = [ (final: prev: { cudaPackages = final.cudaPackages_12_9; }) ];
  } else {}));

  inherit (nixpkgs_pinned) lib;

  # ── Latest source (only fetched when useLatestSource = true) ────────
  latestSrc = builtins.fetchGit {
    url = "https://github.com/ggml-org/llama.cpp";
    ref = "master";
  };

  # ── ISA flags ───────────────────────────────────────────────────────
  isaFlags =
    if isCuda then [ "-mavx2" "-mfma" "-mf16c" ]                   # AVX2
    else if isMetal then []                                          # Metal — no ISA flags
    else [ "-march=armv8.2-a+fp16+dotprod" ];                        # aarch64-linux — ARMv8.2

  # ── Description ─────────────────────────────────────────────────────
  sourceTag = if useLatestSource then " (git HEAD)" else "";
  description =
    if isCuda then
      "llama.cpp${sourceTag} with CUDA (all SM architectures) — AVX2 — CUDA 12.9 (driver 560+)"
    else if isMetal then
      "llama.cpp${sourceTag} with Metal GPU acceleration — Apple Silicon"
    else
      "llama.cpp${sourceTag} CPU-only with OpenBLAS — ARMv8.2";

  isaFlagsStr = lib.concatStringsSep " " isaFlags;

in
  (nixpkgs_pinned.llama-cpp.override ({
    cudaSupport   = isCuda;
    vulkanSupport = false;
    metalSupport  = isMetal;
  })).overrideAttrs (oldAttrs: {
    pname = "llamacpp";

    preConfigure = (oldAttrs.preConfigure or "") + (if isaFlags != [] then ''
      export CXXFLAGS="${isaFlagsStr} $CXXFLAGS"
      export CFLAGS="${isaFlagsStr} $CFLAGS"
    '' else "");

    meta = oldAttrs.meta // {
      inherit description;
      platforms = [ system ];
    };
  } // (if useLatestSource then {
    version = "latest-${builtins.substring 0 7 latestSrc.rev}";
    src = latestSrc;
    patches = [];
    cmakeFlags = (lib.filter (f: !(lib.hasPrefix "-DLLAMA_BUILD_NUMBER" f)
                                && !(lib.hasPrefix "-DLLAMA_BUILD_COMMIT" f))
                   (oldAttrs.cmakeFlags or []))
      ++ [
        (lib.cmakeFeature "LLAMA_BUILD_NUMBER" "0")
        (lib.cmakeFeature "LLAMA_BUILD_COMMIT" (builtins.substring 0 7 latestSrc.rev))
      ];
    postPatch = "";
    preConfigure = if isaFlags != [] then ''
      export CXXFLAGS="${isaFlagsStr} $CXXFLAGS"
      export CFLAGS="${isaFlagsStr} $CFLAGS"
    '' else "";
  } else {}) // (if isCuda then {
    requiredSystemFeatures = [ "big-parallel" ];
    NIX_BUILD_CORES = 16;
  } else {}))
