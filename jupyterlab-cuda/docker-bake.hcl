variable "REGISTRY" {
  default = "quickpod/jupyterlab:"
}

target "common" {
  context = "."
  dockerfile = "Dockerfile"
}

target "cuda-12-6" {
  inherits = ["common"]
  tags = ["${REGISTRY}4.6.7-py3.10.12-cuda12.6-cudnn-ubuntu22.04"]
  args = {
    CUDA_VERSION = "12.6.3"
    CUDNN_VERSION = ""
    UBUNTU_VERSION = "22.04"
  }
}

target "cuda-12-4" {
  inherits = ["common"]
  tags = ["${REGISTRY}4.6.7-py3.10.12-cuda12.4-cudnn-ubuntu22.04"]
  args = {
    CUDA_VERSION = "12.4.1"
    CUDNN_VERSION = ""
    UBUNTU_VERSION = "22.04"
  }
}

target "cuda-11-8" {
  inherits = ["common"]
  tags = ["${REGISTRY}4.6.7-py3.10.12-cuda11.8-cudnn-ubuntu22.04"]
  args = {
    CUDA_VERSION = "11.8.0"
    CUDNN_VERSION = "8"
    UBUNTU_VERSION = "22.04"
  }
}

target "cuda-12-9" {
  inherits = ["common"]
  tags = ["${REGISTRY}4.6.7-py3.10.12-cuda12.9-cudnn-ubuntu22.04"]
  args = {
    CUDA_VERSION = "12.9.1"
    CUDNN_VERSION = ""
    UBUNTU_VERSION = "22.04"
  }
}

target "cuda-13-0" {
  inherits = ["common"]
  tags = ["${REGISTRY}4.6.7-py3.10.12-cuda13.0-cudnn-ubuntu22.04"]
  args = {
    CUDA_VERSION = "13.0.2"
    CUDNN_VERSION = ""
    UBUNTU_VERSION = "22.04"
  }
}

group "default" {
  targets = ["cuda-12-6", "cuda-12-4", "cuda-11-8", "cuda-12-9", "cuda-13-0"]
}
