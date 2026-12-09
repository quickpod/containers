ARG BASE_IMAGE
FROM ${BASE_IMAGE:?}

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    NVIDIA_VISIBLE_DEVICES=all \
    NVIDIA_DRIVER_CAPABILITIES=all

RUN apt update -y && apt install git wget ffmpeg -y

ARG COMFYUI_VERSION
WORKDIR /workspace/ComfyUI
RUN git clone --depth 1 --branch v${COMFYUI_VERSION} https://github.com/Comfy-Org/ComfyUI .

# comfyui requirements
# (no BuildKit cache mounts: the build box runs the classic builder)
ARG JUPYTERLAB_VERSION=4.6.7
RUN python -m venv ./venv && \
    . ./venv/bin/activate && \
    pip install --no-cache-dir -r requirements.txt && \
    pip install --no-cache-dir "jupyterlab==${JUPYTERLAB_VERSION}" && \
    python -c "import torch; print('torch', torch.__version__, 'cuda', torch.version.cuda)"

# comfyui manager
RUN . ./venv/bin/activate && \
    git -C ./custom_nodes clone --depth 1 https://github.com/Comfy-Org/ComfyUI-Manager.git && \
    cd custom_nodes/ComfyUI-Manager && pip install --no-cache-dir -r requirements.txt

COPY ./scripts/* ./

RUN sed -i "s/\r$//" /workspace/ComfyUI/*.sh && chmod +x /workspace/ComfyUI/*.sh && \
    bash -e ./setup-ssh.sh

CMD ["/workspace/ComfyUI/start.sh"]
