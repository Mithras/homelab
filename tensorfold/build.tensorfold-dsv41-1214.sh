#!/bin/bash

# podman build \
docker buildx build \
    https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks.git#308cad0fea33d3fddb29c8f4a483b84fa8ae1882:zig \
    -t tensorfold-dsv41:dsv41-mul1-tp2-1f5d50cd95b3 \
    --build-arg TF_REF=83b5b7f186570f74066f31454b43f499d54a8628 \
    --build-arg IMAGE_HASH=1f5d50cd95b3
docker save tensorfold-dsv41:dsv41-mul1-tp2-1f5d50cd95b3 | podman load
podman tag docker.io/library/tensorfold-dsv41:dsv41-mul1-tp2-1f5d50cd95b3 tensorfold-dsv41:dsv41-mul1-tp2-1f5d50cd95b3

podman build -f dsv41-1214.Dockerfile \
    -t tensorfold-dsv41:dsv41-mul1-tp2-1f5d50cd95b3-vision \
    .

podman save tensorfold-dsv41:dsv41-mul1-tp2-1f5d50cd95b3-vision | ssh mithras@192.168.100.2 podman load
