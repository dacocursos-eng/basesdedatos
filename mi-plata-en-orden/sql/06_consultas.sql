-- ============================================================
-- Mi plata en orden · Consultas (solución de Julián)
-- Se ejecuta después de 01_creacion_tablas.sql, 02_poblado.sql
-- y 05_datos_adicionales.sql.
-- ============================================================

USE mi_plata_en_orden;
SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- Unir tablas
-- ------------------------------------------------------------

-- Catalina: Quiero ver todos los movimientos con su fecha, su descripción, su valor, el nombre de la categoría y si es un ingreso o un gasto, del más reciente al más antiguo.
SELECT m.fecha_ocurrencia, m.descripcion, m.valor,
       c.nombre AS categoria, c.naturaleza
FROM movimiento AS m
INNER JOIN categoria AS c ON m.id_categoria = c.id_categoria
ORDER BY m.fecha_ocurrencia DESC;

-- Catalina: Para cada movimiento quiero ver también el nombre de la cuenta y el nombre completo de la persona dueña de la cuenta.
SELECT m.fecha_ocurrencia, m.descripcion, m.valor,
       cu.nombre AS cuenta,
       CONCAT(p.nombres, ' ', p.apellidos) AS persona
FROM movimiento AS m
INNER JOIN cuenta AS cu ON m.id_cuenta = cu.id_cuenta
INNER JOIN persona AS p ON cu.id_persona = p.id_persona
ORDER BY persona, m.fecha_ocurrencia;

-- Catalina: Quiero ver las compras a más de una cuota hechas con tarjeta de crédito: la persona, la tarjeta, la descripción, el valor, el número de cuotas y la tasa de interés.
SELECT p.nombres AS persona, cu.nombre AS tarjeta,
       m.descripcion, m.valor, m.numero_cuotas, m.tasa_interes
FROM movimiento AS m
INNER JOIN cuenta AS cu ON m.id_cuenta = cu.id_cuenta
INNER JOIN tipo_cuenta AS tc ON cu.id_tipo_cuenta = tc.id_tipo_cuenta
INNER JOIN persona AS p ON cu.id_persona = p.id_persona
WHERE tc.nombre = 'tarjeta de crédito'
  AND m.numero_cuotas > 1;

-- ------------------------------------------------------------
-- Lo que falta
-- ------------------------------------------------------------

-- Catalina: Quiero ver todas las cuentas con sus movimientos, incluidas las cuentas que todavía no tienen movimientos.
SELECT cu.nombre AS cuenta, m.fecha_ocurrencia, m.descripcion, m.valor
FROM cuenta AS cu
LEFT JOIN movimiento AS m ON m.id_cuenta = cu.id_cuenta
ORDER BY cu.id_cuenta, m.fecha_ocurrencia;

-- Catalina: ¿Qué cuentas no tienen ningún movimiento registrado? Quiero ver también de quién es cada una.
SELECT p.nombres AS persona, cu.nombre AS cuenta
FROM cuenta AS cu
INNER JOIN persona AS p ON cu.id_persona = p.id_persona
LEFT JOIN movimiento AS m ON m.id_cuenta = cu.id_cuenta
WHERE m.id_movimiento IS NULL;

-- Catalina: ¿En qué ciudades no tenemos todavía personas registradas?
SELECT ci.nombre AS ciudad
FROM persona AS p
RIGHT JOIN ciudad AS ci ON p.id_ciudad = ci.id_ciudad
WHERE p.id_persona IS NULL;

-- Catalina: Quiero ver todas las personas con sus movimientos. Las personas que todavía no tienen movimientos también deben aparecer.
SELECT p.nombres AS persona, cu.nombre AS cuenta, m.descripcion, m.valor
FROM persona AS p
LEFT JOIN cuenta AS cu ON cu.id_persona = p.id_persona
LEFT JOIN movimiento AS m ON m.id_cuenta = cu.id_cuenta
ORDER BY p.id_persona, m.fecha_ocurrencia;

-- ------------------------------------------------------------
-- Resumir
-- ------------------------------------------------------------

-- Catalina: Separando ingresos y gastos: ¿cuántos movimientos hay, cuánto suman, cuál es el valor promedio, el más bajo y el más alto?
SELECT c.naturaleza,
       COUNT(*) AS cantidad,
       SUM(m.valor) AS total,
       ROUND(AVG(m.valor), 0) AS promedio,
       MIN(m.valor) AS minimo,
       MAX(m.valor) AS maximo
FROM movimiento AS m
INNER JOIN categoria AS c ON m.id_categoria = c.id_categoria
GROUP BY c.naturaleza;

-- Catalina: ¿Cuánto se ha gastado en cada categoría? Quiero verlas de la que tiene más gasto a la que tiene menos.
SELECT c.nombre AS categoria, SUM(m.valor) AS total_gastado
FROM movimiento AS m
INNER JOIN categoria AS c ON m.id_categoria = c.id_categoria
WHERE c.naturaleza = 'gasto'
GROUP BY c.id_categoria, c.nombre
ORDER BY total_gastado DESC;

-- Catalina: ¿Cuánto ha recibido y cuánto ha gastado cada persona?
SELECT p.nombres AS persona, c.naturaleza, SUM(m.valor) AS total
FROM movimiento AS m
INNER JOIN cuenta AS cu ON m.id_cuenta = cu.id_cuenta
INNER JOIN persona AS p ON cu.id_persona = p.id_persona
INNER JOIN categoria AS c ON m.id_categoria = c.id_categoria
GROUP BY p.id_persona, p.nombres, c.naturaleza
ORDER BY p.id_persona, c.naturaleza;

-- Catalina: ¿Cuántos movimientos tiene cada cuenta? Las cuentas sin movimientos deben aparecer con cero.
SELECT cu.nombre AS cuenta, COUNT(m.id_movimiento) AS movimientos
FROM cuenta AS cu
LEFT JOIN movimiento AS m ON m.id_cuenta = cu.id_cuenta
GROUP BY cu.id_cuenta, cu.nombre
ORDER BY movimientos DESC;

-- Catalina: ¿En qué categorías el gasto total supera los 300.000 pesos? Pueden cambiar el valor de acuerdo con sus datos.
SELECT c.nombre AS categoria, SUM(m.valor) AS total_gastado
FROM movimiento AS m
INNER JOIN categoria AS c ON m.id_categoria = c.id_categoria
WHERE c.naturaleza = 'gasto'
GROUP BY c.id_categoria, c.nombre
HAVING SUM(m.valor) > 300000
ORDER BY total_gastado DESC;

-- ------------------------------------------------------------
-- Por mes
-- ------------------------------------------------------------

-- Catalina: ¿Cuánto se gastó en cada mes?
SELECT DATE_FORMAT(m.fecha_ocurrencia, '%Y-%m') AS mes,
       SUM(m.valor) AS total_gastado
FROM movimiento AS m
INNER JOIN categoria AS c ON m.id_categoria = c.id_categoria
WHERE c.naturaleza = 'gasto'
GROUP BY DATE_FORMAT(m.fecha_ocurrencia, '%Y-%m')
ORDER BY mes;

-- Catalina: Para cada persona quiero ver cuánto gastó en cada mes, en orden cronológico.
SELECT p.nombres AS persona,
       DATE_FORMAT(m.fecha_ocurrencia, '%Y-%m') AS mes,
       COUNT(*) AS gastos,
       SUM(m.valor) AS total_gastado
FROM movimiento AS m
INNER JOIN cuenta AS cu ON m.id_cuenta = cu.id_cuenta
INNER JOIN persona AS p ON cu.id_persona = p.id_persona
INNER JOIN categoria AS c ON m.id_categoria = c.id_categoria
WHERE c.naturaleza = 'gasto'
GROUP BY p.id_persona, p.nombres, DATE_FORMAT(m.fecha_ocurrencia, '%Y-%m')
ORDER BY p.id_persona, mes;

-- Catalina: ¿Qué movimientos se registraron uno o más días después de la fecha en que ocurrieron, y cuántos días después?
SELECT descripcion, fecha_ocurrencia, fecha_registro,
       DATEDIFF(fecha_registro, fecha_ocurrencia) AS dias_despues
FROM movimiento
WHERE DATEDIFF(fecha_registro, fecha_ocurrencia) >= 1
ORDER BY dias_despues DESC;

-- ------------------------------------------------------------
-- Comparar
-- ------------------------------------------------------------

-- Catalina: ¿Qué gastos tienen un valor mayor que el promedio de todos los gastos?
SELECT m.descripcion, m.valor
FROM movimiento AS m
INNER JOIN categoria AS c ON m.id_categoria = c.id_categoria
WHERE c.naturaleza = 'gasto'
  AND m.valor > (SELECT AVG(m2.valor)
                 FROM movimiento AS m2
                 INNER JOIN categoria AS c2 ON m2.id_categoria = c2.id_categoria
                 WHERE c2.naturaleza = 'gasto')
ORDER BY m.valor DESC;

-- Catalina: ¿Qué personas tienen al menos una tarjeta de crédito?
SELECT nombres, apellidos
FROM persona
WHERE id_persona IN (SELECT cu.id_persona
                     FROM cuenta AS cu
                     INNER JOIN tipo_cuenta AS tc ON cu.id_tipo_cuenta = tc.id_tipo_cuenta
                     WHERE tc.nombre = 'tarjeta de crédito');

-- Catalina: ¿Qué categorías de gasto no se han usado nunca en un movimiento?
SELECT nombre
FROM categoria
WHERE naturaleza = 'gasto'
  AND id_categoria NOT IN (SELECT id_categoria FROM movimiento);

-- Catalina: ¿Cuál es el gasto mensual promedio de cada persona?
SELECT t.persona, ROUND(AVG(t.total_mes), 0) AS gasto_mensual_promedio
FROM (SELECT p.nombres AS persona,
             DATE_FORMAT(m.fecha_ocurrencia, '%Y-%m') AS mes,
             SUM(m.valor) AS total_mes
      FROM movimiento AS m
      INNER JOIN cuenta AS cu ON m.id_cuenta = cu.id_cuenta
      INNER JOIN persona AS p ON cu.id_persona = p.id_persona
      INNER JOIN categoria AS c ON m.id_categoria = c.id_categoria
      WHERE c.naturaleza = 'gasto'
      GROUP BY p.id_persona, p.nombres, mes) AS t
GROUP BY t.persona;

-- ------------------------------------------------------------
-- Guardar consultas
-- ------------------------------------------------------------

-- Catalina: Quiero tener a la mano el detalle de los movimientos, con la persona, la cuenta, la categoría y su naturaleza, sin escribir cada vez todas las uniones. Con esa vista quiero saber cuánto gastó cada persona en octubre de 2026.
CREATE OR REPLACE VIEW v_detalle_movimiento AS
SELECT m.id_movimiento, m.fecha_ocurrencia, m.descripcion, m.valor,
       p.id_persona, p.nombres AS persona,
       cu.nombre AS cuenta, cu.codigo_moneda AS moneda,
       c.nombre AS categoria, c.naturaleza
FROM movimiento AS m
INNER JOIN cuenta AS cu ON m.id_cuenta = cu.id_cuenta
INNER JOIN persona AS p ON cu.id_persona = p.id_persona
INNER JOIN categoria AS c ON m.id_categoria = c.id_categoria;

SELECT persona, SUM(valor) AS gasto_octubre
FROM v_detalle_movimiento
WHERE naturaleza = 'gasto'
  AND fecha_ocurrencia BETWEEN '2026-10-01' AND '2026-10-31'
GROUP BY id_persona, persona;

-- Catalina: Quiero otra vista con el resumen mensual de cada persona: el mes, el total de ingresos y el total de gastos. Con ella quiero ver los meses en que una persona gastó más de lo que recibió.
CREATE OR REPLACE VIEW v_resumen_mensual AS
SELECT id_persona, persona,
       DATE_FORMAT(fecha_ocurrencia, '%Y-%m') AS mes,
       naturaleza, SUM(valor) AS total
FROM v_detalle_movimiento
GROUP BY id_persona, persona, DATE_FORMAT(fecha_ocurrencia, '%Y-%m'), naturaleza;

SELECT g.persona, g.mes, g.total AS gastos, i.total AS ingresos
FROM v_resumen_mensual AS g
LEFT JOIN v_resumen_mensual AS i
  ON i.id_persona = g.id_persona AND i.mes = g.mes AND i.naturaleza = 'ingreso'
WHERE g.naturaleza = 'gasto'
  AND (i.total IS NULL OR g.total > i.total)
ORDER BY g.persona, g.mes;

-- Catalina: Quiero comparar octubre y noviembre de 2026: una sola lista con las categorías que tuvieron movimientos en alguno de los dos meses y el total de cada mes, incluidas las que solo tuvieron movimientos en uno de ellos.
SELECT o.categoria, o.total AS octubre, n.total AS noviembre
FROM (SELECT categoria, SUM(valor) AS total FROM v_detalle_movimiento
      WHERE fecha_ocurrencia BETWEEN '2026-10-01' AND '2026-10-31'
      GROUP BY categoria) AS o
LEFT JOIN (SELECT categoria, SUM(valor) AS total FROM v_detalle_movimiento
           WHERE fecha_ocurrencia BETWEEN '2026-11-01' AND '2026-11-30'
           GROUP BY categoria) AS n ON o.categoria = n.categoria
UNION
SELECT n.categoria, o.total, n.total
FROM (SELECT categoria, SUM(valor) AS total FROM v_detalle_movimiento
      WHERE fecha_ocurrencia BETWEEN '2026-10-01' AND '2026-10-31'
      GROUP BY categoria) AS o
RIGHT JOIN (SELECT categoria, SUM(valor) AS total FROM v_detalle_movimiento
            WHERE fecha_ocurrencia BETWEEN '2026-11-01' AND '2026-11-30'
            GROUP BY categoria) AS n ON o.categoria = n.categoria;

-- ------------------------------------------------------------
-- El reto
-- ------------------------------------------------------------

-- Catalina: Un gasto hormiga es un gasto con un valor menor o igual al tope que definió la persona. ¿Cuántos gastos hormiga tuvo cada persona en cada mes, y cuánto sumaron?
SELECT p.nombres AS persona, p.tope_gasto_hormiga AS tope,
       DATE_FORMAT(m.fecha_ocurrencia, '%Y-%m') AS mes,
       COUNT(*) AS gastos_hormiga, SUM(m.valor) AS total
FROM movimiento AS m
INNER JOIN cuenta AS cu ON m.id_cuenta = cu.id_cuenta
INNER JOIN persona AS p ON cu.id_persona = p.id_persona
INNER JOIN categoria AS c ON m.id_categoria = c.id_categoria
WHERE c.naturaleza = 'gasto'
  AND m.valor <= p.tope_gasto_hormiga
GROUP BY p.id_persona, p.nombres, p.tope_gasto_hormiga, DATE_FORMAT(m.fecha_ocurrencia, '%Y-%m')
ORDER BY p.id_persona, mes;

-- Catalina: ¿Cuánto se gastó en cada categoría principal, sumando lo que se gastó en sus subcategorías?
SELECT COALESCE(padre.nombre, c.nombre) AS categoria_principal,
       SUM(m.valor) AS total_gastado
FROM movimiento AS m
INNER JOIN categoria AS c ON m.id_categoria = c.id_categoria
LEFT JOIN categoria AS padre ON c.id_categoria_padre = padre.id_categoria
WHERE c.naturaleza = 'gasto'
GROUP BY COALESCE(padre.nombre, c.nombre)
ORDER BY total_gastado DESC;

-- Catalina: ¿Qué personas gastaron en octubre de 2026 más que el promedio de gasto de octubre de todas las personas?
SELECT persona, SUM(valor) AS gasto_octubre
FROM v_detalle_movimiento
WHERE naturaleza = 'gasto'
  AND fecha_ocurrencia BETWEEN '2026-10-01' AND '2026-10-31'
GROUP BY id_persona, persona
HAVING SUM(valor) > (SELECT AVG(t.total)
                     FROM (SELECT SUM(valor) AS total
                           FROM v_detalle_movimiento
                           WHERE naturaleza = 'gasto'
                             AND fecha_ocurrencia BETWEEN '2026-10-01' AND '2026-10-31'
                           GROUP BY id_persona) AS t);
