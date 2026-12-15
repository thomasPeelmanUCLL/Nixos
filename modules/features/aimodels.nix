{ ... }:

{
  flake.nixosModules.aimodels = { pkgs, pkgs-unstable, ... }: {
    services.ollama.enable = false;

    environment.systemPackages = [ pkgs.nodejs_22 ];

    services.llama-cpp = {
      enable = true;
      package = pkgs-unstable.llama-cpp.override { cudaSupport = true; };
      settings = {
        host = "127.0.0.1";
        port = 8080;
        model = "/srv/llms/Qwen4-35B-A3B-UD-Q4_K_M-00001-of-00002.gguf";
        alias = "qwen4";
        jinja = true;
        ctx-size = 32768;
        n-gpu-layers = 99;
        n-cpu-moe = 30;
        flash-attn = "on";
        threads = 8;
      };
    };
  };
}
