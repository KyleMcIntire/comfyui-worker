# A machine image for ComfyUI with its packages already installed. Nothing in it is private: ComfyUI, two public node packs and public
# Python packages. No models, no keys, no pictures. Built by build.yml, once for each PyTorch build.
FROM runpod/base:1.0.2-ubuntu2404
ARG BUILD
COPY packages.sh constraints.txt /opt/kit/
RUN bash /opt/kit/packages.sh sources /root/trial
RUN bash /opt/kit/packages.sh packages /root/trial "$BUILD" && rm -rf /var/lib/apt/lists/* /root/.cache /tmp/*
