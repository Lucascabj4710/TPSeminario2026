/* ============================================================================
   TRABAJO PRÁCTICO 1 - Seminario de Actualización
   ============================================================================ */

USE sakila;
GO

-- ============================================================================
-- 1. RANKING DE CLIENTES
-- ============================================================================
SELECT TOP 10
    c.id_cliente,
    CONCAT(c.nombre, ' ', c.apellido)  AS nombre_completo,
    COUNT(DISTINCT a.id_alquiler)      AS cantidad_alquileres,
    SUM(p.monto)                       AS total_pagado
FROM cliente AS c
INNER JOIN alquiler AS a ON a.id_cliente = c.id_cliente
INNER JOIN pago AS p     ON p.id_alquiler = a.id_alquiler
GROUP BY c.id_cliente, c.nombre, c.apellido
ORDER BY total_pagado DESC;
GO

-- ============================================================================
-- 2. RENDIMIENTO DE CATEGORÍAS POR TIENDA
-- ============================================================================
SELECT
    t.id_tienda,
    cat.nombre           AS categoria,
    SUM(p.monto)         AS ingresos_totales
FROM pago AS p
INNER JOIN alquiler   AS a   ON a.id_alquiler = p.id_alquiler
INNER JOIN inventario AS inv ON inv.id_inventario = a.id_inventario
INNER JOIN tienda     AS t   ON t.id_tienda = inv.id_tienda
INNER JOIN pelicula_categoria AS pc ON pc.id_pelicula = inv.id_pelicula
INNER JOIN categoria  AS cat ON cat.id_categoria = pc.id_categoria
GROUP BY t.id_tienda, cat.nombre
ORDER BY t.id_tienda ASC, ingresos_totales DESC;
GO

-- ============================================================================
-- 3. ANÁLISIS DE INVENTARIO NO RETORNADO
-- ============================================================================
SELECT
    pel.titulo,
    a.id_alquiler,
    t.id_tienda,
    dir.direccion                          AS ubicacion_tienda,
    CONCAT(c.nombre, ' ', c.apellido)      AS cliente,
    c.email,
    a.fecha_alquiler,
    DATEDIFF(DAY, a.fecha_alquiler, GETDATE()) AS dias_en_poder_del_cliente
FROM alquiler AS a
INNER JOIN inventario AS inv ON inv.id_inventario = a.id_inventario
INNER JOIN pelicula   AS pel ON pel.id_pelicula = inv.id_pelicula
INNER JOIN tienda     AS t   ON t.id_tienda = inv.id_tienda
INNER JOIN direccion  AS dir ON dir.id_direccion = t.id_direccion
INNER JOIN cliente    AS c   ON c.id_cliente = a.id_cliente
WHERE a.fecha_devolucion IS NULL
  AND a.fecha_alquiler < DATEADD(DAY, -15, GETDATE())
ORDER BY dias_en_poder_del_cliente DESC;
GO

-- ============================================================================
-- 4. ACTORES VERSÁTILES
-- ============================================================================
SELECT
    a.id_actor,
    CONCAT(a.nombre, ' ', a.apellido)      AS actor,
    COUNT(DISTINCT pc.id_categoria)        AS cantidad_categorias
FROM actor AS a
INNER JOIN pelicula_actor    AS pa ON pa.id_actor = a.id_actor
INNER JOIN pelicula_categoria AS pc ON pc.id_pelicula = pa.id_pelicula
GROUP BY a.id_actor, a.nombre, a.apellido
HAVING COUNT(DISTINCT pc.id_categoria) >= 5
ORDER BY cantidad_categorias DESC;
GO

-- ============================================================================
-- 5. PELÍCULAS POPULARES VS. NO ALQUILADAS
WITH alquileres_por_pelicula AS (
    SELECT
        pel.id_pelicula,
        pel.titulo,
        COUNT(a.id_alquiler) AS cantidad_alquileres
    FROM pelicula AS pel
    LEFT JOIN inventario AS inv ON inv.id_pelicula = pel.id_pelicula
    LEFT JOIN alquiler   AS a   ON a.id_inventario = inv.id_inventario
    GROUP BY pel.id_pelicula, pel.titulo
)
SELECT
    titulo,
    cantidad_alquileres,
    CASE
        WHEN cantidad_alquileres > 30                        THEN 'Alta Demanda'
        WHEN cantidad_alquileres BETWEEN 10 AND 30            THEN 'Demanda Media'
        ELSE 'Baja Demanda / Sin Alquileres'
    END AS categoria_popularidad
FROM alquileres_por_pelicula
ORDER BY cantidad_alquileres DESC;
GO
