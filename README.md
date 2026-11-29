# inkling-deepswe

Running the [DeepSWE](https://github.com/datacurve-ai/deep-swe) v1.1 benchmark (113 long-horizon
software engineering tasks) entirely locally, with Thinking Machines' Inkling 2 Mini on a single
16GB RTX 4080.

Work in progress. Results will be added here when the run finishes.

- `server/start.sh`: llama.cpp server: GSQ-RCO IQ3_S GGUF fully on GPU, DFlash2 speculative decoding, 96K context
- `server/start-q4km.sh`: the earlier Q4_K_M config (64K context, model split between GPU and RAM), used for runs through full-v3
- `harness/inkling_model.py`: mini-swe-agent model class that compacts history so a 64K-context model can work through long tasks
- `harness/inkling.yaml`: mini-swe-agent config
- `scripts/run.sh`: runs the benchmark through [Pier](https://github.com/datacurve-ai/pier)

## Server setup

The current server (`server/start.sh`) fits the whole model on the 4080, which the original Q4_K_M setup couldn't:

- **Model:** ISTA-DASLab's GSQ-RCO IQ3_S quant of Inkling 2 Mini, about 14.9 of 16 GiB VRAM with everything offloaded (`-ngl 99`)
- **llama.cpp:** master 918fe46, built for SM 8.9, with CUDA Flash Attention (indexed bias, #33063) and fused Inkling 2 CUDA kernels (#33060)
- **Speculative decoding:** DFlash2 block-diffusion drafter (Q8_0), up to 7 draft tokens per step (#33073). Lossless: output matches decoding without it
- **Context and batching:** 96K context with an F16 KV cache, batch 2048 / ubatch 512 (up from 64K and 32/32, which the GPU/RAM split forced), plus a 4 GB prompt cache in RAM

Measured against the Q4_K_M setup: about 13x faster prompt processing and 3.5x faster generation.

The harness still compacts history at 44K tokens (`harness/inkling.yaml`), so the agent doesn't yet use the larger context. Note that IQ3_S is a lower-bit quant than Q4_K_M, so scores from full-v4 onward aren't strictly comparable with earlier runs.

## Changelog

Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

### 2026-11-28
#### Changed
- Server moved to the GSQ-RCO IQ3_S GGUF, fully on GPU, with a newer llama.cpp (Flash Attention, fused Inkling 2 kernels), DFlash2 speculative decoding, 96K context, and larger batches (~13x prompt, ~3.5x generation speedup)
#### Added
- `server/start-q4km.sh` keeps the previous Q4_K_M config
- Run full-v4 started on the new server

### 2026-11-27
#### Added
- Full run full-v3 finished: 21/113 solved (results in PR #1)

### 2026-11-22
#### Added
- The agent's work is checkpoint-committed as its budget runs out

### 2026-11-21
#### Added
- Initial harness: Q4_K_M server, history-compacting mini-swe-agent model class, Pier run script
- `scripts/supervise.sh` and `scripts/summarize.py`
- The agent is told its step budget and reminded to commit
#### Changed
- Sandbox proxy reaches the server on port 80; server context raised from 32K to 64K
