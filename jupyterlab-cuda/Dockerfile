# Tags (2026-12-08): quickpod/jupyterlab:4.6.7-py3.10.12-cuda<X.Y>-cudnn-ubuntu22.04, one per CUDA minor line,
# each on that line's latest patch: 11.8.0 (cuDNN 8), 12.4.1, 12.6.3, 12.9.1, 13.0.2 (cuDNN 9).
# Stay on the template's own minor line: the base image declares NVIDIA_REQUIRE_CUDA, so a newer
# minor (13.5) would be refused by hosts whose driver does not support it.
ARG CUDA_VERSION="12.6.3"
ARG CUDNN_VERSION=""
ARG UBUNTU_VERSION="22.04"
ARG DOCKER_FROM=nvidia/cuda:${CUDA_VERSION}-cudnn${CUDNN_VERSION}-devel-ubuntu${UBUNTU_VERSION}

# Base NVidia CUDA Ubuntu image
FROM $DOCKER_FROM AS base

# Set non-interactive frontend for apt-get
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=America/New_York
ENV DISPLAY=:0
ENV PIP_ROOT_USER_ACTION=ignore

# Add environment variables to .bashrc
RUN echo "export DEBIAN_FRONTEND=noninteractive" >> /root/.bashrc && \
    echo "export TZ=America/New_York" >> /root/.bashrc && \
    echo "export DISPLAY=:0" >> /root/.bashrc && \
    echo "export PIP_ROOT_USER_ACTION=ignore" >> /root/.bashrc

# Install Python, openssh, and FFmpeg development libraries
RUN apt-get update -y && \
    ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && \
    echo $TZ > /etc/timezone && \
    apt-get install -y python3 python3-pip python3-venv && \
    apt-get install -y --no-install-recommends openssh-server openssh-client openssl git git-lfs wget vim dos2unix curl zip unzip rsync p7zip-full && \
    apt-get install -y software-properties-common && \
    apt-get install -y \
        apt-utils \
        python3-tk \
        psmisc \
        build-essential \
        gcc \
        g++ \
        gdb \
        cmake \
        ffmpeg \
        libx264-dev \
        libx265-dev \
        libnuma-dev \
        libvpx-dev \
        libfdk-aac-dev \
        libmp3lame-dev \
        libopus-dev \
        libass-dev \
        libfreetype6-dev \
        libfontconfig1-dev \
        google-perftools \
        libgoogle-perftools-dev \
        xdg-utils && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Create a dummy x-www-browser to suppress xdg-open warnings
RUN ln -s /usr/bin/true /usr/bin/x-www-browser

# Add tcmalloc as default memory allocator
ENV LD_PRELOAD="/usr/lib/x86_64-linux-gnu/libtcmalloc.so.4"

# Create symbolic links for python3 and pip3
RUN ln -s /usr/bin/python3 /usr/local/bin/python
    
ENV PATH="/usr/local/cuda/bin:${PATH}"

# Create symbolic link for nvcc
RUN echo "PATH=/usr/local/cuda/bin:${PATH}" >> /etc/environment && \
    ln -s /usr/local/cuda/bin/nvcc /usr/bin/nvcc

# Copy and convert start-ssh-only.sh
COPY start-ssh-only.sh /start.sh
RUN dos2unix /start.sh && chmod 755 /start.sh

# Set up workspace and run initialization script
WORKDIR /workspace
# No root password (key-only SSH); passwordless sudo
RUN usermod -p "*" root && printf "PasswordAuthentication no\nPermitRootLogin prohibit-password\n" > /etc/ssh/sshd_config.d/10-quickpod.conf && \
    echo "ALL ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Add Jupyter Notebook with root privileges
ARG JUPYTERLAB_VERSION=4.6.7
RUN pip3 install --no-cache-dir "jupyterlab==${JUPYTERLAB_VERSION}" ipywidgets && jupyter lab --version
    
EXPOSE 8888

# Ensure we run everything as root
USER root

CMD [ "/start.sh" ]

