import os
from pathlib import Path
from sqlalchemy import create_engine
import geopandas as gpd

# 1. Database connection (uses environment variable or local fallback)
DB_URL = os.getenv(
    "DATABASE_URL",
    "postgresql+psycopg://postgres:YOUR_PASSWORD@localhost:5432/buenos_aires_spatial_db",
)
engine = create_engine(DB_URL)

DATA_DIR = Path(__file__).resolve().parent.parent / "data"


def load_layer_to_postgis(file_path: Path, table_name: str) -> None:
    """Read a geospatial file, normalize column names, and load into PostGIS."""
    gdf = gpd.read_file(file_path)
    gdf.columns = [c.lower() for c in gdf.columns]

    gdf.to_postgis(
        name=table_name,
        con=engine,
        if_exists="replace",
        index=False,
    )
    print(f"[OK] Loaded '{table_name}' ({len(gdf)} features) into PostGIS.")


if __name__ == "__main__":
    load_layer_to_postgis(DATA_DIR / "barrios.geojson", "barrios")
    load_layer_to_postgis(
        DATA_DIR / "estaciones_subte.geojson", "estaciones_subte")
    print("Spatial ETL completed successfully.")







