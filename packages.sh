#!/bin/bash
# The part of the set-up that is the same for every rental: ComfyUI, the node packs and the Python packages. Safe to run again.
# all.sh runs it on a rented machine, and the ready-made image (image/Dockerfile) while it is built, so both have the same versions.
#     packages.sh sources FOLDER           ComfyUI and the public node packs
#     packages.sh packages FOLDER BUILD    the packages, with PyTorch's BUILD (cu130 or cu128); nothing to do when they are there
# FOLDER/packages-ok says which build and which version of this recipe is in. A ready-made image from before a change here is brought
# up to date on the machine.
set -euo pipefail
KIT="$(cd "$(dirname "$0")" && pwd)"
T="$2"; C="$T/ComfyUI"; PY="$T/venv/bin/python"; N="$C/custom_nodes"

checkout() { # folder url commit
  if [ "$(git -C "$1" rev-parse HEAD 2>/dev/null || true)" != "$3" ]; then
    mkdir -p "$1"; git -C "$1" init -q; git -C "$1" fetch -q --depth 1 "$2" "$3"
    git -C "$1" -c advice.detachedHead=false checkout -qf FETCH_HEAD
  fi
}

case "$1" in
sources)
  checkout "$C" https://github.com/comfyanonymous/ComfyUI 086099f5d8886163ef77dc354f8382cb7431582a # v0.43.1
  checkout "$N/ComfyUI-Impact-Pack" https://github.com/ltdrdata/ComfyUI-Impact-Pack 0982e36024351d3c17d104e3034ce140f2bb5aa3
  checkout "$N/ComfyUI-Impact-Subpack" https://github.com/ltdrdata/ComfyUI-Impact-Subpack 31b729aaa8d5e5c183e2d5b942064a204eec2d34
  ;;
packages)
  recipe="$3 $(cat "$KIT/packages.sh" "$KIT/constraints.txt" | sha256sum | cut -c1-16)"
  if [ "$(cat "$T/packages-ok" 2>/dev/null || true)" = "$recipe" ]; then exit 0; fi
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -q >/dev/null
  apt-get install -qy python3-venv libgl1 libglib2.0-0 >/dev/null
  [ -x "$PY" ] || python3 -m venv "$T/venv"
  pip=("$PY" -m pip install -q --no-cache-dir --disable-pip-version-check -c "$KIT/constraints.txt")
  "${pip[@]}" --index-url "https://download.pytorch.org/whl/$3" torch torchvision torchaudio
  "${pip[@]}" -r "$C/requirements.txt" -r "$N/ComfyUI-Impact-Pack/requirements.txt" -r "$N/ComfyUI-Impact-Subpack/requirements.txt"
  echo "$recipe" >"$T/packages-ok"
  ;;
*) echo "packages.sh: sources or packages" >&2; exit 2 ;;
esac
