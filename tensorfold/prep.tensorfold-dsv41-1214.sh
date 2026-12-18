# Download (container)
cd download
./run.sh

# +198 GiB (weights)
hf download 'Mia-AiLab/DeepSeek-V4.1-Flash-1214-EXL3-v3-2.9bpw' \
  --revision deadcf390b3057d7d4b359ba26dc42fb9a071635 \
  --local-dir /download/Mia-AiLab/DeepSeek-V4.1-Flash-1214-EXL3-v3-2.9bpw
# +189 GiB (engrams)
hf download 'deepseek-ai/DeepSeek-V4.1-Flash-1214' \
  --revision 1589ebaad349c28fa53ee02584ff0b48c1728522 \
  --local-dir /download/deepseek-ai/DeepSeek-V4.1-Flash-1214 \
  --include config.json \
  --include model.safetensors.index.json \
  --include model-00047-of-00048.safetensors \
  --include model-00048-of-00048.safetensors


# Generate (container)
mkdir -p ~/homelab/tensorfold/cache/1214/{engram-r0,engram-r1,assets-ctx524288/aot,prepared,sessions,calib}
podman run -it --rm --device nvidia.com/gpu=all \
  --userns=keep-id:uid=10000,gid=10000 --user 10000:10000 \
  -v ~/homelab/download/download:/download:ro \
  -v ~/homelab/tensorfold/cache:/cache \
  -v ~/homelab/tensorfold/cache/1214/assets-ctx524288:/assets \
  --env-file /home/mithras/homelab/systemd/lib/tensorfold-dsv41-1214.env \
  -e HF_HUB_OFFLINE=0 \
  --entrypoint /bin/bash \
  tensorfold-dsv41:dsv41-mul1-tp2-61b951c4bf15-vision

tf-dsv41-token-map \
  --tokenizer /download/Mia-AiLab/DeepSeek-V4.1-Flash-1214-EXL3-v3-2.9bpw/tokenizer.json \
  --config /download/Mia-AiLab/DeepSeek-V4.1-Flash-1214-EXL3-v3-2.9bpw/config.json \
  --output /assets/engram-token-map.bin

# +94 GiB (engrams rank 0)
tf-dsv41-engram-pack pack /download/deepseek-ai/DeepSeek-V4.1-Flash-1214 \
  /cache/1214/engram-r0 --rank 0 --world 2
# +94 GiB (engrams rank 1)
tf-dsv41-engram-pack pack /download/deepseek-ai/DeepSeek-V4.1-Flash-1214 \
  /cache/1214/engram-r1 --rank 1 --world 2

# + a few hundreds MiB (rope)
python3 /opt/tensorfold/tools/dsv41_rope_tables.py \
  --config /download/Mia-AiLab/DeepSeek-V4.1-Flash-1214-EXL3-v3-2.9bpw/config.json \
  --rows 526336 --out /assets/rope.bin

# + a few MiB (aot)
python3 /opt/tensorfold/tools/triton_fill.py sigs \
  --py /opt/tensorfold/ref/src --out /assets/sigs.json
TF_TP_RANK=0 tf-dsv41-assets aot-needs /assets/sigs.json /assets/needs-r0.json
TF_TP_RANK=1 tf-dsv41-assets aot-needs /assets/sigs.json /assets/needs-r1.json
python3 /opt/tensorfold/tools/triton_fill.py compile --py /opt/tensorfold/ref/src \
  --needs /assets/needs-r0.json --options /opt/tensorfold/tools/dsv41_triton_options.json \
  --arch 121 --have /assets/aot --out /assets/aot
python3 /opt/tensorfold/tools/triton_fill.py compile --py /opt/tensorfold/ref/src \
  --needs /assets/needs-r1.json --options /opt/tensorfold/tools/dsv41_triton_options.json \
  --arch 121 --have /assets/aot --out /assets/aot


# Host (secrets)
mkdir -p ~/homelab/tensorfold/secrets
umask 077; head -c 32 /dev/urandom | base64 > ~/homelab/tensorfold/secrets/rank-secret
chmod 600 ~/homelab/tensorfold/secrets/rank-secret
ssh mithras@192.168.100.2 'mkdir -p ~/homelab/tensorfold/secrets'
scp ~/homelab/tensorfold/secrets/rank-secret mithras@192.168.100.2:~/homelab/tensorfold/secrets/

# Host (sync)
ssh mithras@192.168.100.2 'mkdir -p ~/homelab/tensorfold/cache/1214/{engram-r0,engram-r1,assets-ctx524288/aot,prepared,sessions,calib}'
ssh mithras@192.168.100.2 'mkdir -p ~/homelab/download/download/Mia-AiLab/DeepSeek-V4.1-Flash-1214-EXL3-v3-2.9bpw'
rsync -a --info=progress2 ~/homelab/tensorfold/cache/1214/engram-r1/ \
  mithras@192.168.100.2:~/homelab/tensorfold/cache/1214/engram-r1/
rsync -a --delete --info=progress2 ~/homelab/tensorfold/cache/1214/assets-ctx524288/ \
  mithras@192.168.100.2:~/homelab/tensorfold/cache/1214/assets-ctx524288/
rsync -a --delete --info=progress2 \
  ~/homelab/download/download/Mia-AiLab/DeepSeek-V4.1-Flash-1214-EXL3-v3-2.9bpw/ \
  mithras@192.168.100.2:~/homelab/download/download/Mia-AiLab/DeepSeek-V4.1-Flash-1214-EXL3-v3-2.9bpw/

# Host (cleanup)

# -94 GiB
rm -rf ~/homelab/tensorfold/cache/1214/engram-r1

# -189 GiB
rm -rf ~/homelab/download/download/deepseek-ai/DeepSeek-V4.1-Flash-1214
