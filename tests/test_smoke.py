"""Minimal checks that the locked GIS environment imports and can project data."""

from __future__ import annotations

import sys

import geopandas as gpd
import pandas as pd
from dotenv import load_dotenv


def test_python_version_is_313() -> None:
    assert sys.version_info[:2] == (3, 13)


def test_pandas_and_dotenv_are_available() -> None:
    frame = pd.DataFrame({"county": ["Davidson"], "value": [1]})
    assert list(frame["county"]) == ["Davidson"]
    assert callable(load_dotenv)


def test_geodataframe_projects_to_tennessee_state_plane() -> None:
    gdf = gpd.GeoDataFrame(
        {"name": ["Nashville"]},
        geometry=gpd.points_from_xy([-86.7816], [36.1627]),
        crs="EPSG:4326",
    )
    projected = gdf.to_crs(epsg=2274)
    assert projected.crs is not None
    assert projected.crs.to_epsg() == 2274
    assert projected.geometry.iloc[0].x > 0
