ARG CUDA_TAG=13.5.0

FROM nvidia/cuda:${CUDA_TAG}-devel-ubuntu24.04 AS builder

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
    ca-certificates cmake git python3 python3-venv

WORKDIR /opt/basalt

ARG CACHEBUST=1
RUN git clone --depth 1 --branch MAIN https://github.com/jesdga95/basalt.git /opt/basalt

RUN cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DBASALT_MODELS=qwen4exp \
    && cmake --build build -j"$(nproc)" \
    && python3 -m venv .venv \
    && .venv/bin/pip install --no-cache-dir -r requirements.txt

FROM nvidia/cuda:${CUDA_TAG}-runtime-ubuntu24.04

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates python3 curl

WORKDIR /opt/basalt

COPY --from=builder /opt/basalt/.venv                                       /opt/basalt/.venv
COPY --from=builder /opt/basalt/bin                                         /opt/basalt/bin
COPY --from=builder /opt/basalt/serve                                       /opt/basalt/serve
COPY --from=builder /opt/basalt/tools                                       /opt/basalt/tools
COPY --from=builder /opt/basalt/data                                        /opt/basalt/data
COPY --from=builder /opt/basalt/requirements.txt                            /opt/basalt/requirements.txt
COPY --from=builder /opt/basalt/LICENSE /opt/basalt/THIRD_PARTY_LICENSES    /opt/basalt/

ENV HOME=/data PYTHONUNBUFFERED=1 PATH=/opt/basalt/bin:$PATH

ENTRYPOINT ["basalt", "serve", "--config", "/data/basalt_config.json"]
