#!/usr/bin/env bash

docker run --rm -it -v "$PWD/bin:/builder/bin" openwrt/sdk:mediatek-filogic-25.12.5

