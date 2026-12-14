default:
    @just --list

build-base-image slug="latest":
    #!/usr/bin/env bash
    set -euxo pipefail
    podman build \
    --tag ghcr.io/sham1/system-configuration:{{slug}} \
    --file Containerfile.base \
    .

build-variant-image variant slug="latest": build-base-image
    #!/usr/bin/env bash
    set -euxo pipefail
    podman build \
    --tag ghcr.io/sham1/system-configuration-{{variant}}:{{slug}} \
    --file Containerfile.{{variant}} \
    --build-arg BASE_IMAGE=ghcr.io/sham1/system-configuration:{{slug}} \
    .

build-installer-image variant slug="latest":
    #!/usr/bin/env bash
    set -euxo pipefail
    podman build \
    --tag ghcr.io/sham1/system-configuration-installer-{{variant}}:{{slug}} \
    --file installer/Containerfile.installer \
    --build-arg CONTAINER_NAME=ghcr.io/sham1/system-configuration-{{variant}}:{{slug}} \
    .

_transfer-image image:
    #!/usr/bin/env bash
    set -euxo pipefail
    IMAGE_NAME="{{image}}"
    podman save "${IMAGE_NAME}" | sudo podman load

build-installer-iso variant slug="latest": (build-installer-image variant slug) \
    (_transfer-image "ghcr.io/sham1/system-configuration-" + variant + ":" + slug) \
    (_transfer-image "ghcr.io/sham1/system-configuration-installer-" + variant + variant + ":" + slug)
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
    --bootc-ref ghcr.io/sham1/system-configuration-installer-{{variant}}:{{slug}} \
    --bootc-default-fs ext4 \
    --bootc-installer-payload-ref ghcr.io/sham1/system-configuration-{{variant}}:{{slug}} \
    bootc-generic-iso
