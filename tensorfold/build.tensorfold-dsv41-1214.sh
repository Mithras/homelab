#!/bin/bash

podman build https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks.git#e3571c7a4017cc47455e8a69ea9649f9c5df6448:zig \
    -t tensorfold-dsv41:dsv41-mul1-tp2-b8fada8cbca9 \
    --build-arg TF_REF=83b5b7f186570f74066f31454b43f499d54a8628 \
    --build-arg IMAGE_HASH=b8fada8cbca9

podman build -f dsv41-1214.Dockerfile \
    -t tensorfold-dsv41:dsv41-mul1-tp2-b8fada8cbca9-vision \
    .

# podman save tensorfold-dsv41:dsv41-mul1-tp2-b8fada8cbca9-vision | ssh mithras@192.168.100.2 podman load
