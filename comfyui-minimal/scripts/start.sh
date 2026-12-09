#!/bin/bash
set -euo pipefail

SSH_USER=${SSH_USER:-root}

# Check if SSH_USER exists, if not create it
if ! id "$SSH_USER" &>/dev/null; then
    useradd -m $SSH_USER
fi

# Enable or disable password authentication based on SSH_PASSWORD_AUTH environment variable
if [ -n "${SSH_PASSWORD:-}" ]; then
    sed -i 's/^PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
    echo "$SSH_USER:$SSH_PASSWORD" | chpasswd
fi

# If a PUBLIC_KEY environment variable is provided, add the key to the SSH_USER
if [ -n "${PUBLIC_KEY:-}" ]; then
    # Determine correct home directory
    HOME_DIR=$(getent passwd "$SSH_USER" | cut -d: -f6)
    mkdir -p $HOME_DIR/.ssh
    echo $PUBLIC_KEY > $HOME_DIR/.ssh/authorized_keys
    chown -R $SSH_USER:$SSH_USER $HOME_DIR/.ssh
    chmod 700 $HOME_DIR/.ssh
    chmod 600 $HOME_DIR/.ssh/authorized_keys
fi

cd /workspace/ComfyUI

PYTHON_BIN="/workspace/ComfyUI/venv/bin/python"
JUPYTER_BIN="/workspace/ComfyUI/venv/bin/jupyter-lab"

if [ ! -x "$PYTHON_BIN" ]; then
    echo "ERROR: ComfyUI virtualenv is missing at /workspace/ComfyUI/venv" >&2
    exit 1
fi

# Generate self-signed TLS certificate
SSL_DIR=/etc/comfyui/ssl
mkdir -p "$SSL_DIR"
if [ ! -f "$SSL_DIR/cert.crt" ]; then
    openssl req -x509 -nodes -days 3650 \
        -newkey rsa:2048 \
        -keyout "$SSL_DIR/cert.key" \
        -out "$SSL_DIR/cert.crt" \
        -subj '/C=US/ST=State/L=City/O=QuickPod/CN=localhost'
fi

/usr/sbin/sshd -D &

# JupyterLab runs as root: never without a token. QuickPod passes JUPYTER_PASSWORD (the pod's id);
# without it a random token is generated and written to /workspace/CREDENTIALS.txt.
if [ -z "${JUPYTER_PASSWORD:-}" ]; then
    JUPYTER_PASSWORD="$(head -c 32 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 32)"
    echo "Generated JupyterLab token: $JUPYTER_PASSWORD"
fi
( umask 077; echo "JUPYTER_TOKEN=$JUPYTER_PASSWORD" > /workspace/CREDENTIALS.txt )
nohup "$JUPYTER_BIN" --allow-root --ip 0.0.0.0 --ServerApp.token="$JUPYTER_PASSWORD" --notebook-dir /workspace/ComfyUI --NotebookApp.allow_origin=* --NotebookApp.allow_remote_access=1 --ServerApp.certfile="$SSL_DIR/cert.crt" --ServerApp.keyfile="$SSL_DIR/cert.key" &

exec "$PYTHON_BIN" /workspace/ComfyUI/main.py --listen --tls-keyfile "$SSL_DIR/cert.key" --tls-certfile "$SSL_DIR/cert.crt"
