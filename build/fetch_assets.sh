#!/bin/bash
# Fetches every CC0 asset used by V27.1 into /home/ubuntu/work/lib.
# Idempotent: existing files are skipped. This script lives in the project
# directory, so the asset set is reproducible after a VM reset.
set -u
LIB=/home/ubuntu/work/lib
mkdir -p "$LIB/polyhaven" "$LIB/kenney" /home/ubuntu/work/acg

export OUT="$LIB/polyhaven"
cd /home/ubuntu/project
for a in modular_urban_apartments_facade street_lamp_01 fire_hydrant \
         planter_box_01 concrete_road_barrier utility_box_01 quiver_tree_01; do
  if [ -d "$LIB/polyhaven/$a" ] && [ -n "$(ls -A "$LIB/polyhaven/$a" 2>/dev/null)" ]; then
    echo "have $a"; continue
  fi
  echo "fetching $a"
  timeout 180 python3 tools/fetch_polyhaven.py "$a" >> "$LIB/fetch.log" 2>&1 || echo "FAILED $a"
done

if [ ! -f "$LIB/kenney/nature/Models/GLTF format/tree_default.glb" ]; then
  export OUT="$LIB/kenney"
  cd /home/ubuntu/project
  timeout 180 python3 tools/fetch_kenney.py nature-kit >> "$LIB/fetch.log" 2>&1 || echo "FAILED kenney"
  cd "$LIB/kenney" && unzip -oq kenney_nature-kit.zip -d nature 2>/dev/null
fi

cd /home/ubuntu/work/acg
for a in Asphalt012 PavingStones138 Concrete034 Grass004; do
  if [ -f "$a/${a}_1K-JPG_Color.jpg" ]; then echo "have $a"; continue; fi
  curl -sSL --retry 3 -o "$a.zip" "https://ambientcg.com/get?file=${a}_1K-JPG.zip" \
    && unzip -oq "$a.zip" -d "$a" && rm -f "$a.zip" || echo "FAILED $a"
done

echo "ASSETS_READY"
du -sh "$LIB"
