-- MariaDB 10.6+ (InnoDB / utf8mb4)
SET NAMES utf8mb4;
SET time_zone = '+00:00';

CREATE TABLE IF NOT EXISTS organizaciones (
  id CHAR(36) NOT NULL DEFAULT (UUID()),
  rol ENUM('ARRENDADOR', 'ARRENDATARIO') NOT NULL,
  razon_social VARCHAR(180) NOT NULL,
  rfc VARCHAR(13) NOT NULL,
  correo VARCHAR(180) NULL,
  telefono VARCHAR(30) NULL,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_organizaciones_rol_rfc (rol, rfc),
  CONSTRAINT chk_organizaciones_rfc_len CHECK (CHAR_LENGTH(rfc) BETWEEN 4 AND 13)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cotizaciones (
  id CHAR(36) NOT NULL DEFAULT (UUID()),
  folio VARCHAR(40) NOT NULL,
  fecha_emision DATE NOT NULL DEFAULT (CURRENT_DATE),
  arrendador_id CHAR(36) NOT NULL,
  arrendatario_id CHAR(36) NOT NULL,
  estado ENUM('BORRADOR', 'ENVIADA', 'APROBADA', 'RECHAZADA', 'VENCIDA') NOT NULL DEFAULT 'BORRADOR',
  moneda CHAR(3) NOT NULL DEFAULT 'MXN',
  tipo_equipo VARCHAR(80) NOT NULL,
  modelo_equipo VARCHAR(80) NOT NULL,
  version_equipo VARCHAR(80) NOT NULL,
  url_imagen_equipo TEXT NULL,
  valor_equipo DECIMAL(14,2) NOT NULL,
  seguro_y_gastos DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  precio_nuestro DECIMAL(14,2) NOT NULL,
  plazo_meses INT UNSIGNED NOT NULL,
  tasa_anual DECIMAL(9,6) NOT NULL,
  tasa_mensual DECIMAL(9,6) NOT NULL,
  porcentaje_residual DECIMAL(5,2) NOT NULL DEFAULT 0.00,
  monto_residual DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  costo_inicial DECIMAL(14,2) NOT NULL,
  renta_mensual DECIMAL(14,2) NOT NULL,
  tir_mensual DECIMAL(12,8) NULL,
  tir_anual DECIMAL(12,8) NULL,
  observaciones TEXT NULL,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_cotizaciones_folio (folio),
  KEY idx_cotizaciones_arrendador_id (arrendador_id),
  KEY idx_cotizaciones_arrendatario_id (arrendatario_id),
  KEY idx_cotizaciones_estado_fecha (estado, fecha_emision),
  CONSTRAINT fk_cotizaciones_arrendador
    FOREIGN KEY (arrendador_id) REFERENCES organizaciones (id),
  CONSTRAINT fk_cotizaciones_arrendatario
    FOREIGN KEY (arrendatario_id) REFERENCES organizaciones (id),
  CONSTRAINT chk_cotizaciones_montos_positivos CHECK (
    valor_equipo >= 0
    AND seguro_y_gastos >= 0
    AND precio_nuestro >= 0
    AND monto_residual >= 0
    AND costo_inicial >= 0
    AND renta_mensual >= 0
  ),
  CONSTRAINT chk_cotizaciones_tasas CHECK (
    tasa_anual >= 0
    AND tasa_mensual >= 0
    AND porcentaje_residual BETWEEN 0 AND 100
  ),
  CONSTRAINT chk_cotizaciones_plazo CHECK (plazo_meses BETWEEN 1 AND 120),
  CONSTRAINT chk_cotizaciones_partes_distintas CHECK (arrendador_id <> arrendatario_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS tabla_pagos_cotizacion (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  cotizacion_id CHAR(36) NOT NULL,
  periodo INT UNSIGNED NOT NULL,
  saldo_inicial DECIMAL(14,2) NOT NULL,
  interes DECIMAL(14,2) NOT NULL,
  capital DECIMAL(14,2) NOT NULL,
  renta DECIMAL(14,2) NOT NULL,
  saldo_final DECIMAL(14,2) NOT NULL,
  residual DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_tabla_pagos_cotizacion (cotizacion_id, periodo),
  KEY idx_tabla_pagos_cotizacion (cotizacion_id, periodo),
  CONSTRAINT fk_tabla_pagos_cotizacion
    FOREIGN KEY (cotizacion_id) REFERENCES cotizaciones (id) ON DELETE CASCADE,
  CONSTRAINT chk_tabla_pagos_periodo CHECK (periodo > 0),
  CONSTRAINT chk_tabla_pagos_montos CHECK (
    saldo_inicial >= 0
    AND interes >= 0
    AND renta >= 0
    AND residual >= 0
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS archivos_cotizacion (
  id CHAR(36) NOT NULL DEFAULT (UUID()),
  cotizacion_id CHAR(36) NOT NULL,
  tipo_archivo ENUM('PDF', 'XLSX', 'IMAGEN') NOT NULL,
  nombre_archivo TEXT NOT NULL,
  ruta_almacenamiento TEXT NOT NULL,
  tipo_mime VARCHAR(100) NULL,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_archivos_cotizacion (cotizacion_id),
  CONSTRAINT fk_archivos_cotizacion
    FOREIGN KEY (cotizacion_id) REFERENCES cotizaciones (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
