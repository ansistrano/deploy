ARG PYTHON_VERSION=3.13
FROM python:${PYTHON_VERSION}-slim-bookworm

# For example 2.16 to test ansible-core 2.16.x. Empty means the latest.
ARG ANSIBLE_CORE_VERSION=

ENV DEBIAN_FRONTEND=noninteractive \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PYTHONDONTWRITEBYTECODE=1

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        bash \
        ca-certificates \
        git \
        mercurial \
        openssh-client \
        rsync \
        subversion \
        sudo \
        tar \
        unzip \
    && python -m pip install --upgrade pip \
    && python -m pip install --no-cache-dir "ansible-core${ANSIBLE_CORE_VERSION:+==${ANSIBLE_CORE_VERSION}.*}" \
    && ansible-galaxy collection install ansible.posix community.general \
    && rm -rf /var/lib/apt/lists/*
COPY --chmod=755 docker/run-tests.sh /usr/local/bin/run-ansistrano-tests

WORKDIR /workspace/deploy

ENTRYPOINT ["/usr/local/bin/run-ansistrano-tests"]
CMD ["integration"]
