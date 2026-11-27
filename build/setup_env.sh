#!/bin/bash
# Rebuilds the V27.1 toolchain and working copy. Idempotent.
set -e
sudo -n apt-get update -qq >/dev/null 2>&1 || true
sudo -n apt-get install -y --no-install-recommends xvfb xauth libgl1-mesa-dri imagemagick unzip >/dev/null 2>&1 || true
mkdir -p /home/ubuntu/tools
if [ ! -x /home/ubuntu/tools/Godot_v4.7-stable_linux.x86_64 ]; then
  cd /home/ubuntu/tools
  curl -sSL --retry 3 -o g.zip https://github.com/godotengine/godot/releases/download/4.7-stable/Godot_v4.7-stable_linux.x86_64.zip
  unzip -oq g.zip && chmod +x Godot_v4.7-stable_linux.x86_64
fi
mkdir -p /home/ubuntu/work
if [ ! -d /home/ubuntu/work/v271 ]; then
  rm -rf /home/ubuntu/work/v271
  cp -a /home/ubuntu/project/extracted/WISE-CITY-RP /home/ubuntu/work/v271
fi
mkdir -p /home/ubuntu/work/shots
/home/ubuntu/tools/Godot_v4.7-stable_linux.x86_64 --version
