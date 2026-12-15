FROM mcr.microsoft.com/devcontainers/base:ubuntu24.04

USER root

RUN apt-get update && apt-get install -y \
  curl \
  tar \
  unzip \
  ca-certificates \
  software-properties-common \
  gnupg \
  git-lfs \
  wget \
  yq

RUN KUBECTL_VER=$(curl -fsSL https://dl.k8s.io/release/stable.txt) \
  && curl -fsSLo /usr/local/bin/kubectl "https://dl.k8s.io/release/${KUBECTL_VER}/bin/linux/amd64/kubectl" \
  && chmod +x /usr/local/bin/kubectl

RUN curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-4 | bash

RUN helm plugin install https://github.com/helm-unittest/helm-unittest.git --verify=false

RUN curl -fsSL https://github.com/yannh/kubeconform/releases/latest/download/kubeconform-linux-amd64.tar.gz \
  | tar -xz -C /usr/local/bin kubeconform

RUN apt-get clean && rm -rf /var/lib/apt/lists/*