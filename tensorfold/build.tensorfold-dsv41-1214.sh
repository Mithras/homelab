#!/bin/bash

podman build https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks.git#e3eaf5b8cb457a5b75f7026ab5e35ddb33951dc6:zig \
    -t tensorfold-dsv41:dsv41-mul1-tp2-61b951c4bf15 \
    --build-arg TF_REF=83b5b7f186570f74066f31454b43f499d54a8628 \
    --build-arg IMAGE_HASH=61b951c4bf15

podman build -f dsv41-1214.Dockerfile \
    -t tensorfold-dsv41:dsv41-mul1-tp2-61b951c4bf15-vision \
    .

# podman save tensorfold-dsv41:dsv41-mul1-tp2-61b951c4bf15-vision | ssh mithras@192.168.100.2 podman load
