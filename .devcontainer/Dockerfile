# Pinned Microsoft Python dev container plus uv and GIS system libraries.
# Digest is the multi-arch index for mcr.microsoft.com/devcontainers/python:3.13-trixie
# as published on 2026-12-21.
FROM mcr.microsoft.com/devcontainers/python:3.13-trixie@sha256:5bbf05ac5b550e812a3f7fb3c35c5e99131567f24fdb3e2d29525e5e1c6972a2

COPY --from=ghcr.io/astral-sh/uv:0.14.0@sha256:63f073253f2826c7776cfd6072c08003422c4ada0ed87c7edc734ad2358f2c7f /uv /uvx /usr/local/bin/

USER root
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        gdal-bin \
        libgdal-dev \
        libgeos-dev \
        libproj-dev \
        libspatialindex-dev \
        proj-bin \
        proj-data \
    && rm -rf /var/lib/apt/lists/*

ENV UV_PYTHON_PREFERENCE=system
ENV UV_LINK_MODE=copy

USER vscode
