FROM localhost/tensorfold-dsv41:dsv41-mul1-tp2-84df67098562

ARG RECIPE_REPO=https://github.com/MiaAI-Lab/DeepSeek-V4.1-Flash-1214-2x-DGX-Sparks.git
ARG RECIPE_REF=1035d447827b390a0c5e188dbb744d1b74265940
ARG REF_TF_REPO=https://github.com/ashhart/TensorFold.git
ARG REF_TF_REF=c4646171139ee8a3c38103eaa1699dad226ec12b
ARG REF_TOOLS_REPO=https://github.com/jayleaton/deepseek-v41-tensorfold-spark.git
ARG REF_TOOLS_REF=c2ff5c723979b258dd40dbbc8177d19b2911ee45
ARG REF_PATCHES_REF=391d677b300d9b53e64f4265a261c0b329ea58e0

# Vision sidecar: vision_encoder.py, video_frames.py, inference/{vision,image_processor}.py
RUN git init -q /src/recipe && cd /src/recipe && \
    git remote add origin "$RECIPE_REPO" && git fetch -q --depth 1 origin "$RECIPE_REF" && \
    git checkout -q --detach FETCH_HEAD && test "$(git rev-parse HEAD)" = "$RECIPE_REF" && \
    mkdir -p /opt/tensorfold/vision && cp -a tools/vision/. /opt/tensorfold/vision/ && \
    rm -rf /src/recipe

# Reference tree the Triton AOT / RoPE generators import: TensorFold at REF_TF_REF + 3 reference patches
RUN git init -q /opt/tensorfold/ref && cd /opt/tensorfold/ref && \
    git remote add origin "$REF_TF_REPO" && git fetch -q --depth 1 origin "$REF_TF_REF" && \
    git checkout -q --detach FETCH_HEAD && test "$(git rev-parse HEAD)" = "$REF_TF_REF"

RUN git init -q /src/patches && cd /src/patches && \
    git remote add origin "$REF_TOOLS_REPO" && git fetch -q --no-tags --depth 1 origin "$REF_PATCHES_REF" && \
    git archive "$REF_PATCHES_REF" patches | tar -x -C /src && \
    for p in 0001-spark-stack-060.patch 0002-deepseek-v41-family.patch 0003-dsv41-literal-added-tokens.patch; do \
      git -C /opt/tensorfold/ref apply --whitespace=nowarn "/src/patches/$p" || exit 1; done && \
    rm -rf /src/patches

# Asset generators: triton_fill.py, dsv41_rope_tables.py, dsv41_triton_options.json, dsv41_triton/
RUN git init -q /src/tools && cd /src/tools && \
    git remote add origin "$REF_TOOLS_REPO" && git fetch -q --no-tags --depth 1 origin "$REF_TOOLS_REF" && \
    mkdir -p /opt/tensorfold/tools && \
    git archive "$REF_TOOLS_REF" engine/zig/tools/zig | tar -x --strip-components=4 -C /opt/tensorfold/tools && \
    rm -rf /src/tools

ENV PYTHONPATH=/opt/tensorfold/ref/src
LABEL tf.recipe=${RECIPE_REF} tf.reftree=${REF_TF_REF}
