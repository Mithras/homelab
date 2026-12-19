#!/bin/bash

podman build https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks.git#dc2ebf9a7098d9b75e9ce380820dc77b073b4588:zig \
    -t tensorfold-dsv41:dsv41-mul1-tp2-4994cd42cdeb \
    --build-arg TF_REF=83b5b7f186570f74066f31454b43f499d54a8628 \
    --build-arg IMAGE_HASH=4994cd42cdeb

podman build -f dsv41-1214.Dockerfile \
    -t tensorfold-dsv41:dsv41-mul1-tp2-4994cd42cdeb-vision \
    .

# podman save tensorfold-dsv41:dsv41-mul1-tp2-4994cd42cdeb-vision | ssh mithras@192.168.100.2 podman load
