START TRANSACTION;

INSERT INTO organizaciones (rol, razon_social, rfc, correo, telefono)
VALUES (
  'ARRENDADOR',
  'Agrolagos Arrendamiento',
  'AGL010203AB1',
  'ventas@agrolagos.mx',
  '+52-449-000-0000'
)
ON DUPLICATE KEY UPDATE
  razon_social = VALUES(razon_social),
  correo = VALUES(correo),
  telefono = VALUES(telefono);

INSERT INTO organizaciones (rol, razon_social, rfc, correo, telefono)
VALUES (
  'ARRENDATARIO',
  'Cliente Demo SA de CV',
  'CLD010203CD2',
  'compras@clientedemo.mx',
  '+52-449-111-1111'
)
ON DUPLICATE KEY UPDATE
  razon_social = VALUES(razon_social),
  correo = VALUES(correo),
  telefono = VALUES(telefono);

SELECT id INTO @arrendador_id
FROM organizaciones
WHERE rol = 'ARRENDADOR' AND rfc = 'AGL010203AB1'
LIMIT 1;

SELECT id INTO @arrendatario_id
FROM organizaciones
WHERE rol = 'ARRENDATARIO' AND rfc = 'CLD010203CD2'
LIMIT 1;

INSERT INTO cotizaciones (
  folio,
  fecha_emision,
  arrendador_id,
  arrendatario_id,
  estado,
  moneda,
  tipo_equipo,
  modelo_equipo,
  version_equipo,
  valor_equipo,
  seguro_y_gastos,
  precio_nuestro,
  plazo_meses,
  tasa_anual,
  tasa_mensual,
  porcentaje_residual,
  monto_residual,
  costo_inicial,
  renta_mensual,
  tir_mensual,
  tir_anual,
  observaciones
)
VALUES (
  'COT-0001',
  CURRENT_DATE(),
  @arrendador_id,
  @arrendatario_id,
  'BORRADOR',
  'MXN',
  'Sedan',
  'Virtus',
  'Comfort',
  460900.00,
  60000.00,
  440928.86,
  18,
  0.120000,
  0.009489,
  0.00,
  0.00,
  520900.00,
  31633.02,
  0.01865000,
  0.24824500,
  'Cotizacion base generada como semilla inicial.'
)
ON DUPLICATE KEY UPDATE
  fecha_emision = VALUES(fecha_emision),
  arrendador_id = VALUES(arrendador_id),
  arrendatario_id = VALUES(arrendatario_id),
  estado = VALUES(estado),
  moneda = VALUES(moneda),
  tipo_equipo = VALUES(tipo_equipo),
  modelo_equipo = VALUES(modelo_equipo),
  version_equipo = VALUES(version_equipo),
  valor_equipo = VALUES(valor_equipo),
  seguro_y_gastos = VALUES(seguro_y_gastos),
  precio_nuestro = VALUES(precio_nuestro),
  plazo_meses = VALUES(plazo_meses),
  tasa_anual = VALUES(tasa_anual),
  tasa_mensual = VALUES(tasa_mensual),
  porcentaje_residual = VALUES(porcentaje_residual),
  monto_residual = VALUES(monto_residual),
  costo_inicial = VALUES(costo_inicial),
  renta_mensual = VALUES(renta_mensual),
  tir_mensual = VALUES(tir_mensual),
  tir_anual = VALUES(tir_anual),
  observaciones = VALUES(observaciones);

SELECT id INTO @cotizacion_id
FROM cotizaciones
WHERE folio = 'COT-0001'
LIMIT 1;

DELETE FROM tabla_pagos_cotizacion
WHERE cotizacion_id = @cotizacion_id;

INSERT INTO tabla_pagos_cotizacion (
  cotizacion_id,
  periodo,
  saldo_inicial,
  interes,
  capital,
  renta,
  saldo_final,
  residual
)
SELECT
  @cotizacion_id AS cotizacion_id,
  serie.periodo,
  ROUND(
    c.costo_inicial
    - ((serie.periodo - 1) * (c.costo_inicial - c.monto_residual) / c.plazo_meses),
    2
  ) AS saldo_inicial,
  ROUND(
    (
      c.costo_inicial
      - ((serie.periodo - 1) * (c.costo_inicial - c.monto_residual) / c.plazo_meses)
    ) * c.tasa_mensual,
    2
  ) AS interes,
  ROUND(
    c.renta_mensual - ROUND(
      (
        c.costo_inicial
        - ((serie.periodo - 1) * (c.costo_inicial - c.monto_residual) / c.plazo_meses)
      ) * c.tasa_mensual,
      2
    ),
    2
  ) AS capital,
  c.renta_mensual AS renta,
  ROUND(
    ROUND(
      c.costo_inicial
      - ((serie.periodo - 1) * (c.costo_inicial - c.monto_residual) / c.plazo_meses),
      2
    ) - ROUND(
      c.renta_mensual - ROUND(
        (
          c.costo_inicial
          - ((serie.periodo - 1) * (c.costo_inicial - c.monto_residual) / c.plazo_meses)
        ) * c.tasa_mensual,
        2
      ),
      2
    ),
    2
  ) AS saldo_final,
  CASE
    WHEN serie.periodo = c.plazo_meses THEN c.monto_residual
    ELSE 0.00
  END AS residual
FROM (
  SELECT (u.n + d.n * 10 + 1) AS periodo
  FROM (
    SELECT 0 AS n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
    UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9
  ) AS u
  CROSS JOIN (
    SELECT 0 AS n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
    UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9
    UNION ALL SELECT 10 UNION ALL SELECT 11
  ) AS d
) AS serie
JOIN cotizaciones c ON c.id = @cotizacion_id
WHERE serie.periodo BETWEEN 1 AND c.plazo_meses
ORDER BY serie.periodo;

COMMIT;
