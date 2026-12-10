-- ============================================================================
-- Análise Espacial de Acessibilidade ao Transporte Metroviário (Subte)
-- Cidade Autônoma de Buenos Aires (CABA) | SRC Métrico: EPSG:32721 (UTM 21S)
-- ============================================================================

-- 1. Contagem e densidade de estações por km² em cada bairro
SELECT 
    b.nombre AS barrio,
    b.comuna,
    COUNT(s.geometry) AS total_estacoes,
    ROUND((ST_Area(ST_Transform(b.geometry, 32721)) / 1000000)::numeric, 2) AS area_km2,
    ROUND((COUNT(s.geometry) / (ST_Area(ST_Transform(b.geometry, 32721)) / 1000000))::numeric, 2) AS estacoes_por_km2
FROM barrios b
LEFT JOIN estaciones_subte s 
    ON ST_Intersects(b.geometry, s.geometry)
GROUP BY b.nombre, b.comuna, b.geometry
ORDER BY total_estacoes DESC, estacoes_por_km2 DESC;

-- 2. Identificação de bairros sem cobertura direta de estações de Subte
SELECT 
    b.nombre AS barrio_sem_subte,
    b.comuna,
    ROUND((ST_Area(ST_Transform(b.geometry, 32721)) / 1000000)::numeric, 2) AS area_km2
FROM barrios b
LEFT JOIN estaciones_subte s 
    ON ST_Intersects(b.geometry, s.geometry)
WHERE s.geometry IS NULL
ORDER BY area_km2 DESC;

-- 3. View consolidada com percentual de área atendida em raio de caminhabilidade (500 m)
CREATE OR REPLACE VIEW vw_analise_subte_barrios AS
WITH area_cobertura AS (
    SELECT ST_Union(ST_Buffer(ST_Transform(geometry, 32721), 500)) AS geom_buffer
    FROM estaciones_subte
)
SELECT 
    b.id,
    b.nombre AS barrio,
    b.comuna,
    COUNT(s.geometry) AS total_estacoes,
    ROUND((ST_Area(ST_Transform(b.geometry, 32721)) / 1000000)::numeric, 2) AS area_km2,
    ROUND((COUNT(s.geometry) / (ST_Area(ST_Transform(b.geometry, 32721)) / 1000000))::numeric, 2) AS estacoes_por_km2,
    ROUND(
        (COALESCE(ST_Area(ST_Intersection(ST_Transform(b.geometry, 32721), c.geom_buffer)), 0) 
        / ST_Area(ST_Transform(b.geometry, 32721)) * 100)::numeric, 
    1) AS pct_area_coberta_500m,
    ST_Transform(b.geometry, 32721) AS geom_utm
FROM barrios b
LEFT JOIN estaciones_subte s 
    ON ST_Intersects(b.geometry, s.geometry)
CROSS JOIN area_cobertura c
GROUP BY b.id, b.nombre, b.comuna, b.geometry, c.geom_buffer;

-- 4. View espacial dos raios de influência de 500 m ao redor das estações
CREATE OR REPLACE VIEW vw_buffers_500m_subte AS
SELECT 
    1 AS id,
    ST_Union(ST_Buffer(ST_Transform(geometry, 32721), 500)) AS geom_utm
FROM estaciones_subte;