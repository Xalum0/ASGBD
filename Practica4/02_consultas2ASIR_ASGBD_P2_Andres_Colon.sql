USE videojuegos;


/* =========================================================================
   1-5 · CONSULTAS SOBRE LA BASE DE DATOS
   ========================================================================= */

/*EJ01*/
SELECT j.nombre_juego
FROM juego AS j
INNER JOIN genero AS g ON g.id_genero = j.id_genero
WHERE g.nombre_genero = 'MOBA';
-- Resultado: League of Legends, Brawl Stars


/*EJ02*/
SELECT j.nombre_juego
FROM juego AS j
INNER JOIN desarrollador_juego AS dj ON dj.id_juego = j.id_juego
INNER JOIN desarrollador AS d ON d.id_desarrollador = dj.id_desarrollador
WHERE d.nombre_desarrollador = 'Supercell';
-- Resultado: Clash Royale, Brawl Stars


/*EJ03*/
SELECT j.nombre_juego, g.nombre_genero
FROM juego AS j
INNER JOIN genero AS g ON g.id_genero = j.id_genero
INNER JOIN plataforma_juego AS pj ON pj.id_juego = j.id_juego
INNER JOIN plataforma AS p ON p.id_plataforma = pj.id_plataforma
WHERE p.nombre_plataforma = 'PlayStation';
-- Resultado: Elden Ring (ARPG), Sekiro (ARPG), Horizon Forbidden West (Mundo abierto)


/*EJ04*/
SELECT COUNT(DISTINCT pj.id_juego) AS num_juegos_2022
FROM plataforma_juego AS pj
WHERE pj.anio_lanzamiento = 2022;
-- Resultado: 2  (Elden Ring y Horizon Forbidden West)


/*EJ05*/
SELECT (
    SELECT COUNT(DISTINCT id_juego)
    FROM plataforma_juego
    WHERE anio_lanzamiento = 2022
) * 100.0 / (
    SELECT COUNT(*)
    FROM juego
) AS porcentaje_2022;
-- Resultado: 25.00  (2 de 8 juegos)


/* =========================================================================
   6-11 · CONSULTAS CON EL VALOR ESCRITO EN EL WHERE
   ========================================================================= */

/*EJ06*/
SELECT CONCAT('Elden', ' ', 'Ring') AS resultado;
-- Resultado: Elden Ring


/*EJ07*/
SELECT COUNT(*) AS num_juegos
FROM juego AS j
INNER JOIN genero AS g ON g.id_genero = j.id_genero
WHERE g.nombre_genero = 'Estrategia';
-- Resultado: 2


/*EJ08*/
SELECT CONCAT(j.nombre_juego, ' - ', g.nombre_genero) AS resultado
FROM juego AS j
INNER JOIN genero AS g ON g.id_genero = j.id_genero
WHERE j.nombre_juego = 'Brawl Stars';
-- Resultado: Brawl Stars - MOBA


/*EJ09*/
SELECT COUNT(DISTINCT pj.id_juego) AS num_juegos
FROM plataforma_juego AS pj
INNER JOIN plataforma AS p ON p.id_plataforma = pj.id_plataforma
WHERE p.nombre_plataforma = 'PlayStation' AND pj.anio_lanzamiento BETWEEN 2019 AND 2022;
-- Resultado: 3


/*EJ10*/
SELECT COUNT(*) AS num_juegos
FROM desarrollador_juego AS dj
INNER JOIN desarrollador AS d ON d.id_desarrollador = dj.id_desarrollador
WHERE d.nombre_desarrollador = 'FromSoftware';
-- Resultado: 2


/*EJ11*/
UPDATE desarrollador
SET nombre_desarrollador = 'Monolith Software'
WHERE id_desarrollador = 7;

-- Comprobación:
SELECT *
FROM desarrollador
WHERE id_desarrollador = 7;

-- Para dejarlo como estaba:
UPDATE desarrollador
SET nombre_desarrollador = 'Monolith Soft'
WHERE id_desarrollador = 7;


/* =========================================================================
   12-17 · CONDICIONALES DENTRO DE UNA CONSULTA (función IF)
   ========================================================================= */

/*EJ12*/
SELECT 5 AS mes, IF(5 BETWEEN 1 AND 3, 'Primer trimestre', IF(5 BETWEEN 4 AND 6, 'Segundo trimestre', IF(5 BETWEEN 7 AND 9, 'Tercer trimestre', IF(5 BETWEEN 10 AND 12, 'Cuarto trimestre', 'Número de mes no válido')))) AS trimestre;
-- Resultado: mes 5 -> Segundo trimestre

-- Versión "en tabla": el trimestre de los 12 meses de una vez.
SELECT n AS mes, IF(n BETWEEN 1 AND 3, 'Primer trimestre', IF(n BETWEEN 4 AND 6, 'Segundo trimestre', IF(n BETWEEN 7 AND 9, 'Tercer trimestre', 'Cuarto trimestre'))) AS trimestre
FROM (
    SELECT 1 AS n
    UNION SELECT 2
    UNION SELECT 3
    UNION SELECT 4
    UNION SELECT 5
    UNION SELECT 6
    UNION SELECT 7
    UNION SELECT 8
    UNION SELECT 9
    UNION SELECT 10
    UNION SELECT 11
    UNION SELECT 12
) AS meses;


/*EJ13*/
SELECT IF(COUNT(DISTINCT j.id_juego) = 0, 'No ha desarrollado ninguno', CONCAT('Ha desarrollado ', COUNT(DISTINCT j.id_juego), ' juego(s)')) AS resultado
FROM juego AS j
INNER JOIN desarrollador_juego AS dj ON dj.id_juego = j.id_juego
INNER JOIN desarrollador AS d ON d.id_desarrollador = dj.id_desarrollador
INNER JOIN plataforma_juego AS pj ON pj.id_juego = j.id_juego
INNER JOIN plataforma AS p ON p.id_plataforma = pj.id_plataforma
WHERE d.nombre_desarrollador = 'Supercell' AND p.nombre_plataforma = 'Mobile';
-- Resultado: Ha desarrollado 2 juego(s)
-- (Cambia 'Mobile' por 'PC' y sale: No ha desarrollado ninguno)


/*EJ14*/
SELECT j.nombre_juego, g.nombre_genero, IF(g.nombre_genero = 'Estrategia', 7, IF(g.nombre_genero = 'MOBA', 13, IF(g.nombre_genero = 'ARPG', 16, IF(g.nombre_genero = 'Mundo abierto', 18, NULL)))) AS edad_recomendada
FROM juego AS j
INNER JOIN genero AS g ON g.id_genero = j.id_genero
WHERE j.nombre_juego = 'League of Legends';
-- Resultado: League of Legends, MOBA, 13
-- (El enunciado pedía una segunda versión con CASE; como no lo habéis dado,
--  se queda solo la versión con IF.)


/*EJ15*/
SELECT IF(COUNT(DISTINCT pj.id_juego) = 0, 'No hay juegos para la plataforma Xbox antes del año 2019', CONCAT(COUNT(DISTINCT pj.id_juego), ' juego(s) para Xbox hasta el año 2019')) AS resultado
FROM plataforma_juego AS pj
INNER JOIN plataforma AS p ON p.id_plataforma = pj.id_plataforma
WHERE p.nombre_plataforma = 'Xbox' AND pj.anio_lanzamiento <= 2019;
-- Resultado: 1 juego(s) para Xbox hasta el año 2019 (Sekiro)
-- (Con el año 2015 saldría el mensaje de que no hay ninguno)


/*EJ16*/
SELECT j.nombre_juego, COUNT(pj.id_plataforma) AS num_plataformas, IF(COUNT(pj.id_plataforma) <= 1, 'Pocas', IF(COUNT(pj.id_plataforma) = 2, 'Algunas', 'Muchas')) AS mensaje
FROM juego AS j
INNER JOIN plataforma_juego AS pj ON pj.id_juego = j.id_juego
WHERE j.nombre_juego = 'Elden Ring'
GROUP BY j.nombre_juego;
-- Resultado: Elden Ring, 3, Muchas
-- (El enunciado pedía una segunda versión con CASE; como no lo habéis dado,
--  se queda solo la versión con IF.)


/*EJ17*/
UPDATE juego AS j
INNER JOIN genero AS g ON g.id_genero = j.id_genero
SET j.edad_recomendada = IF(g.nombre_genero = 'Estrategia', 7, IF(g.nombre_genero = 'MOBA', 13, IF(g.nombre_genero = 'ARPG', 16, IF(g.nombre_genero = 'Mundo abierto', 18, j.edad_recomendada))))
WHERE j.nombre_juego IN ('Elden Ring', 'League of Legends', 'Hearthstone', 'The legend of Zelda: Breath of the wild');

-- Comprobación:
SELECT nombre_juego, edad_recomendada
FROM juego
WHERE edad_recomendada IS NOT NULL;


/* =========================================================================
   18-24 · FUNCIONES DE CONTROL DE FLUJO DENTRO DEL SELECT
   ========================================================================= */

/*EJ18*/
SELECT j.nombre_juego, j.edad_recomendada, IF(j.edad_recomendada >= 18, 'Adultos', 'Otros') AS clasificacion
FROM juego AS j
ORDER BY j.nombre_juego;


/*EJ19*/
SELECT j.nombre_juego, d.nombre_desarrollador, p.nombre_plataforma, pj.anio_lanzamiento, IF(pj.anio_lanzamiento <= 2015, 'Antiguo', IF(pj.anio_lanzamiento BETWEEN 2016 AND 2020, 'Moderno', IF(pj.anio_lanzamiento >= 2021, 'Nuevo', 'Sin datos'))) AS clasificacion
FROM juego AS j
INNER JOIN plataforma_juego AS pj ON pj.id_juego = j.id_juego
INNER JOIN plataforma AS p ON p.id_plataforma = pj.id_plataforma
INNER JOIN desarrollador_juego AS dj ON dj.id_juego = j.id_juego
INNER JOIN desarrollador AS d ON d.id_desarrollador = dj.id_desarrollador
ORDER BY pj.anio_lanzamiento, j.nombre_juego;


/*EJ20*/
SELECT IF(COUNT(*) = 0, CONCAT('El desarrollador Supercell no ha desarrollado ningún juego del género MOBA'), CONCAT('El desarrollador Supercell ha creado ', COUNT(*), ' juegos del género MOBA')) AS resultado
FROM juego AS j
INNER JOIN genero AS g ON g.id_genero = j.id_genero
INNER JOIN desarrollador_juego AS dj ON dj.id_juego = j.id_juego
INNER JOIN desarrollador AS d ON d.id_desarrollador = dj.id_desarrollador
WHERE d.nombre_desarrollador = 'Supercell' AND g.nombre_genero = 'MOBA';
-- Resultado: El desarrollador Supercell ha creado 1 juegos del género MOBA


/*EJ21*/
SELECT j.nombre_juego, IFNULL(j.edad_recomendada, 99) AS edad_recomendada
FROM juego AS j
ORDER BY j.nombre_juego;


/*EJ22*/
UPDATE juego AS j
INNER JOIN genero AS g ON g.id_genero = j.id_genero
SET j.edad_recomendada = IF(g.nombre_genero = 'Estrategia', 7, IF(g.nombre_genero = 'MOBA', 13, IF(g.nombre_genero = 'ARPG', 16, IF(g.nombre_genero = 'Mundo abierto', 18, j.edad_recomendada))))
WHERE j.nombre_juego = 'Horizon Forbidden West';

-- Comprobación:
SELECT nombre_juego, edad_recomendada
FROM juego
WHERE nombre_juego = 'Horizon Forbidden West';


/*EJ23*/
UPDATE juego
SET edad_recomendada = 7
WHERE nombre_juego = 'Hearthstone' AND edad_recomendada IS NULL;

-- Comprobación (Hearthstone no tenía edad -> ahora 7;
--                Horizon ya tenía 18 -> sigue con 18):
SELECT nombre_juego, edad_recomendada
FROM juego
WHERE nombre_juego IN ('Hearthstone', 'Horizon Forbidden West');


/*EJ24*/
SELECT j.nombre_juego, NULLIF(g.nombre_genero, 'MOBA') AS genero
FROM juego AS j
INNER JOIN genero AS g ON g.id_genero = j.id_genero
ORDER BY j.nombre_juego;
-- Resultado: League of Legends y Brawl Stars salen con género NULL,
--            el resto con su género.