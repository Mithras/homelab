#!/bin/bash

podman build https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks.git#0e04751f7cb69b62b1b5397820b3b281bea642be:zig \
    -t tensorfold-dsv41:dsv41-mul1-tp2-d8a2bd6625aa \
    --build-arg TF_REF=83b5b7f186570f74066f31454b43f499d54a8628 \
    --build-arg IMAGE_HASH=d8a2bd6625aa

podman build -f dsv41-1214.Dockerfile \
    -t tensorfold-dsv41:dsv41-mul1-tp2-d8a2bd6625aa-vision \
    .

# podman save tensorfold-dsv41:dsv41-mul1-tp2-d8a2bd6625aa-vision | ssh mithras@192.168.100.2 podman load
