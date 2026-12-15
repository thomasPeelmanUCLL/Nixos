# Local LLM server (llama.cpp + CUDA) serving Qwen4-35B-A3B as an
# OpenAI-compatible API.
#
# Enable: `self.nixosModules.aimodels` in modules/hosts/nixos/configuration.nix
# Apply : git add -A && nh os switch /etc/nixos
#
# ---------------------------------------------------------------------------
# HOW TO USE
# ---------------------------------------------------------------------------
#   systemctl status llama-cpp
#   journalctl -u llama-cpp -f                  # load progress, GPU offload, errors
#   curl http://127.0.0.1:8080/health
#   curl http://127.0.0.1:8080/v1/models        # should list "qwen4"
#
#   curl http://127.0.0.1:8080/v1/chat/completions \
#     -H "Content-Type: application/json" \
#     -d '{"model": "qwen4",
#          "messages": [{"role": "user", "content": "Hello"}],
#          "max_tokens": 2000}'
#
#   Web UI: open http://127.0.0.1:8080 in a browser.
#   Other tools: use base URL http://127.0.0.1:8080/v1, model name "qwen4".
#
# Qwen4 is a THINKING model: it writes its reasoning to `reasoning_content`
# first. If `content` is empty and finish_reason is "length", max_tokens was
# too small. Use 2000+ or disable thinking per request:
#   "chat_template_kwargs": {"enable_thinking": false}
#
# ---------------------------------------------------------------------------
# HOW TO TWEAK (GPU: RTX 3070, 8 GiB VRAM; the desktop already uses ~3 GiB)
# ---------------------------------------------------------------------------
#   n-cpu-moe   Number of layers whose MoE expert weights stay in system RAM.
#               The model has 40 layers; experts are most of the file (~22 GB).
#               Higher = less VRAM, slower. Lower = more VRAM, faster.
#               If the service crashes with "cudaMalloc failed: out of memory",
#               raise it (try 40). If nvidia-smi shows spare VRAM, lower it in
#               steps of 5. Needs enough free RAM for the experts.
#   n-gpu-layers  Layers offloaded to the GPU. Setting it by hand disables
#               llama.cpp's automatic fitting. Alternative: remove both
#               n-gpu-layers and n-cpu-moe and let the server fit the model
#               to free VRAM by itself.
#   ctx-size    Context length in tokens. The KV cache grows with it and uses
#               VRAM. Use 16384 if memory is tight, up to 32768 or more if
#               there is room.
#   threads     CPU threads for the layers that run on the CPU.
#   flash-attn  Reduces attention memory use; keep "on".
#   host/port   127.0.0.1 = local only. For other machines use "0.0.0.0" and
#               set services.llama-cpp.openFirewall = true, but add an API key
#               first (no authentication by default).
#
# Check VRAM:  nvidia-smi --query-gpu=name,memory.total,memory.used --format=csv
# Stop it while gaming:  sudo systemctl stop llama-cpp
#
# BUILD NOTES
#   - CUDA llama.cpp is compiled from source; the first rebuild is slow.
#   - Adding cudaCapabilities = [ "8.6" ] (RTX 3070) to the pkgs-unstable
#     import in modules/hosts/nixos/configuration.nix shortens future builds.
#   - To run it manually instead of as a service:
#       NIXPKGS_ALLOW_UNFREE=1 nix shell --impure --expr \
#         '(import (builtins.getFlake "github:NixOS/nixpkgs/nixos-unstable") {}).llama-cpp.override { cudaSupport = true; }' \
#         -c llama-server -m /srv/llms/<model>.gguf -ngl 99 --n-cpu-moe 40 -c 16384 --jinja --alias qwen4
# ---------------------------------------------------------------------------
{ ... }:

{
  flake.nixosModules.aimodels = { pkgs, pkgs-unstable, ... }: {
    # Ollama is off so it does not compete with llama-server for VRAM.
    services.ollama.enable = false;

    environment.systemPackages = [ pkgs.nodejs_22 ];

    services.llama-cpp = {
      enable = true;
      # Unstable llama.cpp (newer model architectures), built with CUDA.
      package = pkgs-unstable.llama-cpp.override { cudaSupport = true; };
      # Each key maps to a llama-server flag (ctx-size -> --ctx-size).
      settings = {
        host = "127.0.0.1";
        port = 8080;
        # Point at the FIRST shard; the second is found automatically if it
        # is in the same directory and readable by the service.
        model = "/srv/llms/Qwen4-35B-A3B-UD-Q4_K_M-00001-of-00002.gguf";
        alias = "qwen4";            # model name used in API requests
        jinja = true;               # use the chat template from the GGUF
        ctx-size = 32768;
        n-gpu-layers = 99;
        n-cpu-moe = 30;             # see tweak notes above; 40 is safer on 8 GiB
        flash-attn = "on";
        threads = 8;
      };
    };
  };
}
