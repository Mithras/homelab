#!/bin/bash

podman build https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks.git#67f7fe4b014efc6c3b8cde50aacdd0ced9df83c7:zig \
    -t tensorfold-dsv41:dsv41-mul1-tp2-9138fe74f19f \
    --build-arg TF_REF=83b5b7f186570f74066f31454b43f499d54a8628 \
    --build-arg IMAGE_HASH=9138fe74f19f

podman build -f dsv41-1214.Dockerfile \
    -t tensorfold-dsv41:dsv41-mul1-tp2-9138fe74f19f-vision \
    .

# podman save tensorfold-dsv41:dsv41-mul1-tp2-9138fe74f19f-vision | ssh mithras@192.168.100.2 podman load
