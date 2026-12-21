#!/bin/sh
# Installs GNU make if it is missing.
set -eu
command -v make >/dev/null 2>&1 && exit 0
apt-get update
apt-get install -y --no-install-recommends make
rm -rf /var/lib/apt/lists/*
