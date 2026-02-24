# Base de datos inicial (MariaDB)

Esta carpeta contiene la base de datos inicial para el sistema de cotizacion de arrendamiento en MariaDB.

## Estructura

- `migrations/001_init.sql`: esquema inicial en MariaDB (tablas, claves e indices).
- `seed.sql`: datos base para desarrollo local.
- `docker-compose.yml`: MariaDB listo para levantar en local.

## Tablas principales (en espanol)

- `organizaciones`: arrendadores y arrendatarios.
- `cotizaciones`: datos de entrada y resultados financieros de cada cotizacion.
- `tabla_pagos_cotizacion`: desglose de pagos por periodo.
- `archivos_cotizacion`: metadatos de PDF, Excel e imagenes.

## Levantar en local

### Opcion A: con MariaDB instalado localmente

```bash
mariadb -u root -p -e "CREATE DATABASE IF NOT EXISTS agrolagos_arrendamiento CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mariadb -u root -p agrolagos_arrendamiento < database/migrations/001_init.sql
mariadb -u root -p agrolagos_arrendamiento < database/seed.sql
```

### Opcion B: con Docker (recomendado)

```bash
docker compose -f database/docker-compose.yml up -d

docker exec -i agrolagos_mariadb mariadb \
  -uagrolagos \
  -pagrolagos_dev \
  agrolagos_arrendamiento < database/migrations/001_init.sql

docker exec -i agrolagos_mariadb mariadb \
  -uagrolagos \
  -pagrolagos_dev \
  agrolagos_arrendamiento < database/seed.sql
```

## Consultas rapidas

```sql
-- Cotizaciones con arrendador y arrendatario
SELECT
  c.folio,
  c.fecha_emision,
  c.estado,
  ar.razon_social AS arrendador,
  at.razon_social AS arrendatario,
  c.renta_mensual,
  c.tir_anual
FROM cotizaciones c
JOIN organizaciones ar ON ar.id = c.arrendador_id
JOIN organizaciones at ON at.id = c.arrendatario_id
ORDER BY c.fecha_emision DESC;

-- Tabla de pagos de una cotizacion
SELECT
  t.periodo,
  t.saldo_inicial,
  t.interes,
  t.capital,
  t.renta,
  t.saldo_final,
  t.residual
FROM tabla_pagos_cotizacion t
JOIN cotizaciones c ON c.id = t.cotizacion_id
WHERE c.folio = 'COT-0001'
ORDER BY t.periodo;
```
