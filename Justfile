default:
    @just --list

build-base-image:
    #!/usr/bin/env bash
    set -euxo pipefail
    sudo podman build \
    --tag localhost/system-configuration:latest \
    --file Containerfile.base \
    .

build-installer-image:
    #!/usr/bin/env bash
    set -euxo pipefail
    sudo podman build \
    --tag localhost/system-configuration-installer:latest \
    --file installer/Containerfile.installer \
    --build-arg CONTAINER_NAME=localhost/system-configuration:latest \
    .

build-installer-iso:
    #!/usr/bin/env bash
    set -euxo pipefail
    sudo podman run --rm \
    --interactive \
    --tty \
    --privileged \
    --pull=newer \
    --security-opt label=type:unconfined_t \
    --volume ./output:/output \
    --volume /var/lib/containers/storage:/var/lib/containers/storage \
    ghcr.io/osbuild/image-builder-cli:latest \
    build \
    --output-dir /output \
    --bootc-ref localhost/system-configuration-installer:latest \
    --bootc-default-fs ext4 \
    --bootc-installer-payload-ref localhost/system-configuration:latest \
    bootc-generic-iso
