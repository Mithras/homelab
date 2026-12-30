#!/bin/bash

podman build https://github.com/jesdga95/basalt.git \
    --build-arg BASALT_MODELS="qwen4exp;museglimmer;mistral5" \
    --tag basalt
