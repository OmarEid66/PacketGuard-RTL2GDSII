#!/bin/bash
set -e

ROOT="$(pwd)"

echo "========== PROJECT STRUCTURE =========="
find "$ROOT" -maxdepth 3 \
  -not -path '*/.git/*' \
  -not -path '*/standard_cell_libraries/*' \
  -print | sort

echo
echo "========== PHYSICAL DESIGN =========="
find "$ROOT/physical_design" -maxdepth 3 \
  -not -path '*/.git/*' \
  -print | sort

echo
echo "========== FILE COUNTS =========="
find "$ROOT" -type f -not -path '*/.git/*' | wc -l
EOF

chmod +x organize_project.sh
./organize_project.sh > directory_inventory.txt

echo "Inventory saved: directory_inventory.txt"
cat directory_inventory.txt
