#!/bin/bash

podman run -it --rm --env-file .env -v ./download:/download hf-cli /bin/bash

# hf download 'istupakov/parakeet-tdt-0.6b-v3-onnx' --local-dir /download/parakeet-tdt-0.6b-v3-onnx --include '*'

# hf download 'nvidia/Qwen3.6-35B-A3B-NVFP4' --local-dir ./download/nvidia/Qwen3.6-35B-A3B-NVFP4

# hf download 'z-lab/Qwen3.6-35B-A3B-DFlash' --local-dir ./download/z-lab/Qwen3.6-35B-A3B-DFlash

# hf download 'unsloth/Qwen3.8-27B-NVFP4' --local-dir ./download/unsloth/Qwen3.8-27B-NVFP4

# hf download 'audio-cpp/audio.cpp-gguf' `Higgs-Audio-v3-TTS-4B-GGUF/higgs-audio-v3-tts-4b-q8_0.gguf` --local-dir /download/audio-cpp/audio.cpp-gguf

# hf download unsloth/Qwen4-35B-A3B-GGUF "UD-Q4_K_M/Qwen4-35B-A3B-UD-Q4_K_M-00001-of-00002.gguf" "engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file" --local-dir /download/unsloth/Qwen4-35B-A3B-GGUF

# hf download jesdga/Qwen4-35B-A3B-Basalt Qwen4-35B-A3B-NVFP4.basalt --local-dir /download/jesdga/Qwen4-35B-A3B-Basalt
# hf download jesdga/Muse-Glimmer-1.5-Basalt Muse-Glimmer-1.5-30B-NVFP4.basalt --local-dir /download/jesdga/Muse-Glimmer-1.5-Basalt
# hf download jesdga/Mistral-5-Nano-Basalt Mistral-5-Nano-Preview-MXFP4.basalt --local-dir /download/jesdga/Mistral-5-Nano-Basalt

# ---

# curl -sL -o download/glm_chat_template.jinja https://raw.githubusercontent.com/MiaAI-Lab/GLM-5.3-Flash-EXL3-2x-DGX-Sparks/refs/heads/main/files/chat_template.jinja

# rsync -a --delete --append-verify --info=progress2 /home/mithras/homelab/ai/download/download/ mithras@192.168.100.2:/home/mithras/homelab/ai/download/download/

# podman run -it --rm -v ./download/download:/download --entrypoint /bin/bash ghcr.io/ggml-org/llama.cpp:full
#   ./llama-gguf-split --merge /download/gpt-oss-120b/Q4_K_M/gpt-oss-120b-Q4_K_M-00001-of-00002.gguf /download/gpt-oss-120b-Q4_K_M.gguf
#   ./llama-gguf-split --merge /download/minimax-m2.5/UD-Q4_K_XL/MiniMax-M2.5-UD-Q4_K_XL-00001-of-00004.gguf /download/UD-Q4_K_XL/MiniMax-M2.5-UD-Q4_K_XL.gguf


# ---


# rsync -a --delete --info=progress2 \
#     /home/mithras/homelab/download/download/Mia-AiLab/DeepSeek-V4.1-Flash-1017-EXL3-EAQ-v1-2.9-bpw \
#     /home/mithras/homelab/tensorfold/cache/kit-abe07c7d \
#     /home/mithras/homelab/tensorfold/cache/45ee5d0f/rank-cache \
#     /mnt/sda1/
