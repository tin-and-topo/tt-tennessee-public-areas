# Tennessee Recreational Public Areas

**tin+topo**

[![Python](https://img.shields.io/badge/Python-3.13-blue.svg)](https://www.python.org/)
[![Geopandas](https://img.shields.io/badge/Geopandas-Active-success.svg)](https://geopandas.org/)
[![AGOL](https://img.shields.io/badge/ArcGIS_Online-Ready-orange.svg)](https://www.arcgis.com/)

> **Briefly describe the purpose of this project here.** What spatial problem does this solve? Who is the end user? What data does it produce?

---

## Repository Structure

This project follows the standard `tin+topo` template structure to keep data, exploration, and production code completely separated:

```text
├── data/
│   ├── processed/         # Cleaned, derived, or finalized spatial data
│   └── raw/               # Original, unaltered spatial downloads (DO NOT COMMIT to Git)
├── notebooks/             # Jupyter Notebooks for spatial exploration and prototyping
├── scripts/               # Shared setup script and production-ready scripts
├── src/                   # Reusable production Python code
├── tests/                 # Smoke tests for the locked Python environment
├── .cursor/environment.json  # Cursor cloud agent environment
├── .devcontainer/         # Codespaces and local dev container
├── .env.example           # Template for local environment variables and secrets
├── .python-version        # Python version used by uv
├── pyproject.toml         # Direct Python dependencies
├── uv.lock                # Locked dependency versions
├── AGENTS.md and CLAUDE.md
└── README.md
```

## Development Environments

Use one of the supported environments below. Each one runs `scripts/setup.sh`, which installs uv, Python 3.13, and the locked dependencies from `uv.lock`. Setup stops on the first error.

Python 3.13 is the project version. GeoPandas, PyOgrio, and the ArcGIS API for Python all support 3.13, and the direct dependencies are current releases locked in `uv.lock`.

### GitHub Codespaces from a phone

1. On the Android phone, open Chrome and go to `https://github.com/codespaces`.
2. Sign in to GitHub if prompted. After signing in, type `https://github.com/codespaces` again if the browser does not return to the Codespaces list.
3. Tap **New codespace**, choose this repository, and create the codespace.
4. Open the codespace in the browser. If GitHub offers a desktop app, stay in the browser.
5. Wait for the container to build and for `scripts/setup.sh` to finish. The terminal shows `Setup complete` when the environment is ready.
6. Rotate the phone to landscape for more room. Use the terminal for `uv run pytest`, `uv run ruff check .`, and `uv run jupyter lab`.

You can also open the repository page, tap **Code**, open the **Codespaces** tab, and create a codespace from there.

### Cursor cloud agents

1. Open this repository in Cursor and start a cloud agent.
2. Cursor reads `.cursor/environment.json`. The environment installs GIS system libraries and uv, then runs `scripts/setup.sh`.
3. After the agent starts, confirm the environment with `uv run pytest`.

If a saved Cursor environment already exists for the repository, point that environment at the committed `.cursor/environment.json` so later agents use the same setup.

### Windows PC with WSL2 and Reopen in Container

Use this path on the Windows PC. Keep the clone inside the WSL filesystem.

1. Install WSL2 with Ubuntu, Docker Desktop with the WSL2 backend, and Cursor or VS Code with the Dev Containers extension.
2. In Ubuntu on WSL, clone the repository under the Linux home directory, for example `~/github/[project-name]`. Keep the clone out of OneDrive and out of `/mnt/c`.
3. From that Ubuntu shell, run `cursor .` or `code .`.
4. When the editor opens, run **Dev Containers: Reopen in Container**.
5. Wait for the image build and `scripts/setup.sh`. The integrated terminal then uses the container environment.

To work in WSL without the container, install the GIS packages listed in `.devcontainer/Dockerfile`, then run `bash scripts/setup.sh` from the repository root. If that shell cannot find `uv` afterward, run `export PATH="$HOME/.local/bin:$PATH"`.

## Secrets

Never commit `.env`, tokens, passwords, or certificates.

1. Copy `.env.example` to `.env` for local work, and fill in only the values the project needs.
2. For Codespaces, add each secret in the repository under **Settings → Secrets and variables → Codespaces**. Restart the codespace after adding a secret.
3. For GitHub Actions, add each secret under **Settings → Secrets and variables → Actions**.
4. Prefer ArcGIS named-user or OAuth authentication. Keep `ARCGIS_PORTAL_URL` and any API keys out of source control.

`.env` is gitignored. Codespaces and Actions inject configured secrets as environment variables with the same names.

## Local Checks

After setup, confirm `uv` is available. In a fresh WSL shell, add the installer directory when needed:

```sh
command -v uv >/dev/null || export PATH="$HOME/.local/bin:$PATH"
uv run ruff check .
uv run ruff format --check .
uv run pytest
```

Optional pre-commit install:

```sh
uv run pre-commit install
uv run pre-commit run --all-files
```

Add or upgrade a dependency with uv so `pyproject.toml` and `uv.lock` stay in sync:

```sh
uv add package-name
uv add --group dev package-name
```

---

## Data Handling Rules

1. **Large Spatial Files:** Do not commit `.shp`, `.gdb`, `.tif`, or any large spatial binaries to this repository.
2. **Raw Data:** Store all raw downloads in `data/raw/`. Treat this folder as read-only.
3. **Outputs:** Write all cleaned, intermediate, and final spatial outputs to `data/processed/`.

---

## AI Agent Compatibility

This repository is pre-configured to work with `tin+topo` AI coding assistants and enterprise models.
Please refer to [AGENTS.md](AGENTS.md) and [CLAUDE.md](CLAUDE.md) for specific instructions on how agents should interact with this codebase.

---

## Point of Contact

* **Project Owner:** Colin T. Stiles | cts@tinandtopo.com
* **Last Updated:** 2026-12-30
