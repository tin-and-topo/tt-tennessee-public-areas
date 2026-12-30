#!/usr/bin/env bash
# Shared environment setup for the dev container, Cursor cloud agents, CI, and WSL.
# Any failed command exits immediately so install problems are visible.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

UV_VERSION="0.14.0"
PYTHON_VERSION="$(tr -d '[:space:]' < .python-version)"

export PATH="${HOME}/.local/bin:/usr/local/bin:${PATH}"
# Prefer a matching system interpreter, such as the 3.13 in the dev container image.
export UV_PYTHON_PREFERENCE="${UV_PYTHON_PREFERENCE:-system}"

log() {
  printf '%s\n' "$*"
}

fail() {
  printf 'setup.sh: %s\n' "$*" >&2
  exit 1
}

link_into_usr_local_bin() {
  local source_bin="$1"
  local dest_bin="$2"

  if [ -e "$dest_bin" ] && [ "$(readlink -f "$dest_bin")" = "$(readlink -f "$source_bin")" ]; then
    return
  fi
  # GNU ln refuses to replace a file with a link to itself.
  if [ "$source_bin" = "$dest_bin" ]; then
    return
  fi
  sudo ln -sfn "$source_bin" "$dest_bin"
}

persist_uv_on_path() {
  local uv_bin uvx_bin
  uv_bin="$(command -v uv)"
  uvx_bin="$(command -v uvx || true)"

  # A child shell cannot change the caller's PATH. Put uv on the default PATH
  # when possible so later `uv run` commands work in the same WSL session.
  if sudo -n true >/dev/null 2>&1; then
    link_into_usr_local_bin "$uv_bin" /usr/local/bin/uv
    if [ -n "$uvx_bin" ]; then
      link_into_usr_local_bin "$uvx_bin" /usr/local/bin/uvx
    fi
    if [ -x /usr/local/bin/uv ]; then
      log "uv is available at /usr/local/bin/uv"
    fi
    return
  fi

  log "uv is installed at ${uv_bin}"
  log "If this shell cannot find uv, run: export PATH=\"\$HOME/.local/bin:\$PATH\""
}

install_uv() {
  log "Installing uv ${UV_VERSION}"
  command -v curl >/dev/null 2>&1 || fail "curl is required to install uv"
  curl --proto '=https' --tlsv1.2 -LsSf "https://astral.sh/uv/${UV_VERSION}/install.sh" | sh
  export PATH="${HOME}/.local/bin:/usr/local/bin:${PATH}"
  command -v uv >/dev/null 2>&1 || fail "uv installation finished but uv is not on PATH"
}

install_system_gis() {
  if command -v ogrinfo >/dev/null 2>&1 && command -v proj >/dev/null 2>&1; then
    log "GIS system libraries already present"
    return
  fi

  command -v apt-get >/dev/null 2>&1 || fail "GIS system libraries are missing and apt-get is unavailable"
  sudo -n true >/dev/null 2>&1 || fail "GIS system libraries are missing and passwordless sudo is unavailable"

  log "Installing GIS system libraries"
  sudo apt-get update
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    gdal-bin \
    libgdal-dev \
    libgeos-dev \
    libproj-dev \
    libspatialindex-dev \
    proj-bin \
    proj-data
  command -v ogrinfo >/dev/null 2>&1 || fail "gdal-bin installation did not provide ogrinfo"
  command -v proj >/dev/null 2>&1 || fail "proj-bin installation did not provide proj"
}

install_system_gis

if ! command -v uv >/dev/null 2>&1; then
  install_uv
fi
persist_uv_on_path

log "Using $(uv --version)"
if uv python find "${PYTHON_VERSION}" >/dev/null 2>&1; then
  log "Python ${PYTHON_VERSION} is already available"
else
  log "Installing Python ${PYTHON_VERSION}"
  uv python install "${PYTHON_VERSION}"
fi

log "Syncing locked dependencies"
uv sync --locked --python "${PYTHON_VERSION}"

log "Verifying the GIS stack imports"
uv run --locked --python "${PYTHON_VERSION}" python - <<'PY'
import sys

import arcgis
import folium
import geopandas
import matplotlib
import pandas
import pyogrio
import seaborn

print(f"Python {sys.version.split()[0]}")
print(f"pandas {pandas.__version__}")
print(f"geopandas {geopandas.__version__}")
print(f"pyogrio {pyogrio.__version__} (GDAL {pyogrio.__gdal_version_string__})")
print(f"arcgis {arcgis.__version__}")
print(f"matplotlib {matplotlib.__version__}")
print(f"seaborn {seaborn.__version__}")
print(f"folium {folium.__version__}")

gdf = geopandas.GeoDataFrame(
    {"id": [1]},
    geometry=geopandas.points_from_xy([-86.7816], [36.1627]),
    crs="EPSG:4326",
)
projected = gdf.to_crs(epsg=2274)
if projected.crs is None or projected.crs.to_epsg() != 2274:
    raise SystemExit("CRS transform to EPSG:2274 failed")
print("GIS smoke check passed")
PY

log "Setup complete."
if [ ! -x /usr/local/bin/uv ]; then
  log "If this shell cannot find uv, run: export PATH=\"\$HOME/.local/bin:\$PATH\""
fi
log "Then run: uv run ruff check . && uv run pytest"
