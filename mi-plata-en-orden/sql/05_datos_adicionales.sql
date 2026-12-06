-- ============================================================
-- Mi plata en orden · Datos adicionales para las consultas
-- Se ejecuta después de 01_creacion_tablas.sql y 02_poblado.sql.
-- Agrega movimientos de octubre y noviembre para que las
-- consultas por persona, por categoría y por mes tengan datos.
-- ============================================================

USE mi_plata_en_orden;
SET NAMES utf8mb4;

INSERT INTO movimiento (id_cuenta, id_categoria, id_tercero, id_pago_fijo, fecha_ocurrencia,
                        fecha_registro, valor, descripcion, numero_cuotas, tasa_interes) VALUES
  -- Sofía
  (1, 1, 2, NULL, '2026-10-30', '2026-10-30 18:00:00', 4800000, 'Salario de octubre', NULL, NULL),
  (1, 3, 3, 1, '2026-11-05', '2026-11-05 09:10:00', 1200000, 'Arriendo de noviembre', NULL, NULL),
  (2, 7, NULL, NULL, '2026-11-07', '2026-11-09 20:00:00', 4500, 'Tinto', NULL, NULL),
  (3, 6, NULL, NULL, '2026-11-08', '2026-11-08 22:30:00', 120000, 'Almuerzo con la familia', NULL, NULL),
  (1, 9, NULL, 2, '2026-11-15', '2026-11-15 07:50:00', 95000, 'Internet de noviembre', NULL, NULL),
  (2, 10, NULL, NULL, '2026-11-18', '2026-11-18 21:00:00', 46000, 'Cine', NULL, NULL),
  (2, 7, NULL, NULL, '2026-11-20', '2026-11-22 08:15:00', 6000, 'Galletas', NULL, NULL),
  -- Andrés Felipe
  (6, 2, NULL, NULL, '2026-11-02', '2026-11-02 11:00:00', 2600000, 'Honorarios de octubre', NULL, NULL),
  (6, 13, 7, NULL, '2026-11-12', '2026-11-12 16:00:00', 380000, 'Venta de mochilas', NULL, NULL),
  (6, 5, NULL, NULL, '2026-11-14', '2026-11-14 18:30:00', 210000, 'Mercado', NULL, NULL),
  (6, 8, NULL, NULL, '2026-11-22', '2026-11-23 07:00:00', 64000, 'Recarga de transporte', NULL, NULL);
