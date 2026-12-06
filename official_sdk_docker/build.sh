#!/usr/bin/env bash

ROOT_DIR="$PWD"

docker run --rm -it \
    -v "$ROOT_DIR/bin:/builder/bin" \
    -v "$ROOT_DIR/package/hello-world:/tmp/hello-world:ro" \
    openwrt/sdk:mediatek-filogic-25.12.5 \
    sh -c '
        echo "=== SDK structure ==="
        ls -l package/Makefile

        echo "=== Copy custom package ==="
        mkdir -p package/hello-world
        cp -a /tmp/hello-world/. package/hello-world/

        echo "=== Build ==="
        make defconfig
        make package/hello-world/compile V=s -j$(nproc)
    '