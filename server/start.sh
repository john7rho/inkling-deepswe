#!/bin/bash
# Inkling 2 Mini (ISTA-DASLab GSQ-RCO IQ3_S + DFlash2 Q8_0 speculative drafter) on RTX 4080 via llama.cpp (master 918fe46, SM 8.9).
# Listens on 127.0.0.1:8080 (host) and 192.168.122.1:8080 and :80 (libvirt VMs and Docker networks; port 80
# is for the DeepSWE sandbox proxy, which only allows 80/443). Bearer key is in ~/inkling/api-key.
# 100% GPU offload (~14.9/16.0 GiB VRAM), 96K context with unquantized F16 KV cache, CUDA Flash Attention
# (indexed bias #33063), fused Inkling 2 CUDA kernels (#33060), and lossless DFlash2 block-diffusion drafting (#33073).
# The previous Q4_K_M config is server/start-q4km.sh.
docker rm -f inkling-server >/dev/null 2>&1
docker run -d --restart unless-stopped --gpus all --ipc=host --name inkling-server \
  -p 127.0.0.1:8080:8080 -p 192.168.122.1:8080:8080 -p 192.168.122.1:80:8080 -v "$HOME/inkling:/work:ro" \
  nvidia/cuda:12.8.1-devel-ubuntu22.04 /work/llama.cpp-opt/build/bin/llama-server \
  -m /work/models/Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf \
  -md /work/models/Inkling-2-Mini-DFlash2-Draft-Q8_0.gguf \
  --spec-type draft-dflash2 --spec-draft-n-max 7 --spec-draft-n-min 0 --spec-draft-n-ubatch 32 \
  -ngl 99 -ngld 99 -c 98304 -np 1 -fa on -ctk f16 -ctv f16 -b 2048 -ub 512 \
  --fit off -t 8 --cache-ram 4096 \
  --host 0.0.0.0 --port 8080 --jinja --alias inkling-2-mini \
  --api-key-file /work/api-key --no-reasoning-preserve
