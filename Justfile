default:
    @just --list

build-base-image:
    #!/usr/bin/env bash
    set -euxo pipefail
    podman build \
    --tag ghcr.io/sham1/system-configuration:latest \
    --file Containerfile.base \
    .

build-variant-image variant: build-base-image
    #!/usr/bin/env bash
    set -euxo pipefail
    podman build \
    --tag ghcr.io/sham1/system-configuration-{{variant}}:latest \
    --file Containerfile.{{variant}} \
    .

build-installer-image variant:
    #!/usr/bin/env bash
    set -euxo pipefail
    podman build \
    --tag ghcr.io/sham1/system-configuration-installer-{{variant}}:latest \
    --file installer/Containerfile.installer \
    --build-arg CONTAINER_NAME=ghcr.io/sham1/system-configuration-{{variant}}:latest \
    .

_transfer-image image:
    #!/usr/bin/env bash
    set -euxo pipefail
    IMAGE_NAME="{{image}}"
    podman save "${IMAGE_NAME}" | sudo podman load

build-installer-iso variant: (build-installer-image variant) \
    (_transfer-image "ghcr.io/sham1/system-configuration-" + variant) \
    (_transfer-image "ghcr.io/sham1/system-configuration-installer-" + variant)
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
    --bootc-ref ghcr.io/sham1/system-configuration-installer-{{variant}}:latest \
    --bootc-default-fs ext4 \
    --bootc-installer-payload-ref ghcr.io/sham1/system-configuration-{{variant}}:latest \
    bootc-generic-iso
