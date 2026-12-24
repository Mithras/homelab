#!/bin/bash

# podman build \
docker buildx build \
    https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks.git#1035d447827b390a0c5e188dbb744d1b74265940:zig \
    -t tensorfold-dsv41:dsv41-mul1-tp2-84df67098562 \
    --build-arg TF_REF=83b5b7f186570f74066f31454b43f499d54a8628 \
    --build-arg IMAGE_HASH=84df67098562
docker save tensorfold-dsv41:dsv41-mul1-tp2-84df67098562 | podman load
podman tag docker.io/library/tensorfold-dsv41:dsv41-mul1-tp2-84df67098562 tensorfold-dsv41:dsv41-mul1-tp2-84df67098562

podman build -f dsv41-1214.Dockerfile \
    -t tensorfold-dsv41:dsv41-mul1-tp2-84df67098562-vision \
    .

podman save tensorfold-dsv41:dsv41-mul1-tp2-84df67098562-vision | ssh mithras@192.168.100.2 podman load
