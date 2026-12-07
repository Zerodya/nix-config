{ config, lib, pkgs, ... }:

let
  # Your pin, factored out so the ROCm and Vulkan builds differ by one word (see `package`).
  withPinnedSrc = pkg: pkg.overrideAttrs (old: rec {
    version = "1579b02";
    src = pkgs.fetchFromGitHub {
      owner = "ggml-org";
      repo = "llama.cpp";
      tag = "b${version}";
      hash = "sha256-TbaztJwADE4M3BsdAQ/tz44UuzHWDRU6uWZWInzjgLw=";
    };
    npmDepsHash = "sha256-ogXf1Ay3TnCLbkMcXVHdZhxL3PzJdlMT+RyXpcy/Qrw=";
  });

  rocmBuild = withPinnedSrc (pkgs.llama-cpp.override {
    rocmSupport = true;
    # gfx1031 has no ROCm kernels: build for gfx1030, HSA_OVERRIDE below makes the card report it.
    rocmGpuTargets = [ "gfx1030" ];
  });

  vulkanBuild = withPinnedSrc (pkgs.llama-cpp.override { 
    vulkanSupport = true; 
  });
in
{
  services.llama-cpp = {
    enable = true;
    package = rocmBuild;

    settings = {
    hf-repo = "unsloth/Qwen4-35B-A3B-GGUF:UD-IQ3_XXS";
    no-mmproj = true;

    # ---- memory placement ----
    load-mode = "none";
    override-tensor = "per_layer_token_embd=CPU";

    fit = "off";
    n-gpu-layers = 99;
    n-cpu-moe = 32;            # run 18: 32 (was 30)
    moe-cache-mib = 2048;      # run 18 used 4096 — see note below

    # ---- context ----
    ctx-size = 131072;
    cache-type-k = "q8_0";
    cache-type-v = "q8_0";
    flash-attn = "on";
    parallel = 1;
    cache-ram = 2048;

    # ---- CPU (run 18: t=6, ub=2048, b=4096) ----
    threads = 6;               # was 4
    threads-batch = 4;
    batch-size = 4096;         # was 2048
    ubatch-size = 2048;        # was 1024

    repack = true;             # all sweep runs had repack on
    # poll = 50;               # sweep value; only matters for server polling, optional

    # ---- sampling (unchanged; client's own values win anyway) ----
    temp = 1;
    top-k = 20;
    top-p = 0.95;
    min-p = 0;
    presence-penalty = 0;
    repeat-penalty = 1.0;
  };
  };

  systemd.services.llama-cpp = {
    wantedBy = lib.mkForce [ ];
    environment.HSA_OVERRIDE_GFX_VERSION = "10.3.0";
    serviceConfig = {
      SupplementaryGroups = [ "render" ];
      TimeoutStopSec = 10;
      OOMScoreAdjust = 500;
    };
  };

  services.open-webui = {
    enable = true;
    port = 11111;
    environment = {
      ENABLE_OLLAMA_API = "False";
      OPENAI_API_BASE_URL = "http://127.0.0.1:8080/v1";
      OPENAI_API_KEY = "sk-local";
      ENABLE_TITLE_GENERATION = "False";
      ENABLE_TAGS_GENERATION = "False";
      ENABLE_FOLLOW_UP_GENERATION = "False";
      ENABLE_AUTOCOMPLETE_GENERATION = "False";
    };
  };

  environment.systemPackages = with pkgs; [
    config.services.llama-cpp.package
    rocmPackages.rocm-smi
    rocmPackages.rocminfo
    nvtop
    uv
  ];
}