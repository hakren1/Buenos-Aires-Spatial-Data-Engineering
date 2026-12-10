# Buenos Aires Subte Spatial Accessibility Analysis

End-to-end spatial data engineering and urban mobility accessibility analysis for the Autonomous City of Buenos Aires (CABA), integrating **Python**, **PostgreSQL/PostGIS**, and **QGIS**.

![Buenos Aires Subte Accessibility Map](outputs/mapa_subte_buenos_aires.jpg)

## Architecture & Workflow
1. **Spatial ETL (`src/etl_postgis.py`):** Automated ingestion and schema standardization of official open geospatial datasets (`barrios` and `estaciones_subte` from *Buenos Aires Data*) into a PostgreSQL/PostGIS database using `GeoPandas`, `SQLAlchemy`, and `psycopg`.
2. **Spatial SQL Modeling (`sql/spatial_analysis.sql`):** Geoprocessing performed directly inside PostGIS in metric projection (`EPSG:32721` - WGS 84 / UTM Zone 21S) using `ST_Transform`, `ST_Intersects`, `ST_Area`, `ST_Buffer`, and `ST_Intersection` to compute station density per km² and 500 m walkability catchment areas.
3. **Cartographic Visualization (QGIS):** Direct live connection to PostGIS spatial views (`vw_analise_subte_barrios` and `vw_buffers_500m_subte`) to produce thematic choropleth and catchment mapping.

## Key Spatial Findings

| Neighborhood (Barrio) | Comuna | Stations | Area (km²) | Density (Stations/km²) | 500m Catchment Coverage (%) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **San Nicolás** | 1 | 10 | 2.29 | **4.37** | **100.0%** |
| **San Cristóbal** | 3 | 5 | 2.04 | 2.45 | **94.4%** |
| **Balvanera** | 3 | **12** | 4.34 | 2.76 | 84.9% |
| **Constitución** | 1 | 5 | 2.10 | 2.38 | 81.3% |
| **Monserrat** | 1 | 9 | 2.20 | 4.10 | 81.3% |

* **Volume vs. Spatial Coverage:** While **Balvanera** leads in absolute station count (12 stations), **San Nicolás** achieves **100% walkability coverage** within a 500 m buffer and the highest station density (4.37 stations/km²).
* **Core-Periphery Disparity:** Subway infrastructure is heavily concentrated in central/northern comunas (Comunas 1, 2, 3, and 14), leaving peripheral neighborhoods in the south and west without direct Subte coverage.

## Tech Stack
* **Database:** PostgreSQL + PostGIS (`EPSG:4326` $\rightarrow$ `EPSG:32721`)
* **Data Engineering:** Python 3.13 (`GeoPandas`, `SQLAlchemy`, `psycopg`)
* **GIS & Cartography:** QGIS
