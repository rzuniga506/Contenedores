-- =====================================================
-- Schema: Contenedores - Fase 1
-- Versión: 1.0.0
-- Descripción: Tablas principales del módulo de contenedores
-- =====================================================

-- Eliminar objetos existentes (solo para desarrollo)
-- PRECAUCIÓN: NO ejecutar en producción con datos
DROP TABLE IF EXISTS contenedor_fotos CASCADE;
DROP TABLE IF EXISTS historial_eventos CASCADE;
DROP TABLE IF EXISTS contenedores CASCADE;
DROP TYPE IF EXISTS tipo_contenedor CASCADE;
DROP TYPE IF EXISTS origen_contenedor CASCADE;
DROP TYPE IF EXISTS estado_contenedor CASCADE;
DROP TYPE IF EXISTS tipo_evento CASCADE;
DROP TYPE IF EXISTS tipo_foto CASCADE;

-- =====================================================
-- TIPOS ENUMERADOS
-- =====================================================

CREATE TYPE tipo_contenedor AS ENUM (
    'roll_off',
    'carreta',
    'compactador'
);

CREATE TYPE origen_contenedor AS ENUM (
    'comprado',
    'fabricado'
);

CREATE TYPE estado_contenedor AS ENUM (
    'disponible',
    'en_uso',
    'en_transito',
    'en_mantenimiento',
    'fuera_de_servicio',
    'dado_de_baja'
);

CREATE TYPE tipo_evento AS ENUM (
    'creacion',
    'actualizacion',
    'cambio_estado',
    'mantenimiento',
    'ubicacion',
    'asignacion',
    'liberacion'
);

CREATE TYPE tipo_foto AS ENUM (
    'estado_inicial',
    'post_reparacion',
    'dano',
    'inspeccion',
    'general'
);

-- =====================================================
-- TABLA PRINCIPAL: contenedores
-- =====================================================

CREATE TABLE contenedores (
    -- Identificación
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    codigo VARCHAR(20) NOT NULL UNIQUE,

    -- Características físicas
    tipo tipo_contenedor NOT NULL,
    capacidad_yardas DECIMAL(5, 2) NOT NULL,
    largo_m DECIMAL(5, 2) NULL,
    ancho_m DECIMAL(5, 2) NULL,
    alto_m DECIMAL(5, 2) NULL,
    peso_tara_kg DECIMAL(8, 2) NULL,

    -- Estado operativo
    estado estado_contenedor NOT NULL DEFAULT 'disponible',

    -- Origen y adquisición
    origen origen_contenedor NOT NULL,
    proveedor VARCHAR(200) NULL,
    costo_adquisicion DECIMAL(10, 2) NULL,
    fecha_adquisicion DATE NULL,
    fecha_puesta_operacion DATE NULL,

    -- Valores calculados (pueden calcularse on-the-fly o almacenarse)
    valor_actual_estimado DECIMAL(10, 2) NULL,
    depreciacion_acumulada DECIMAL(10, 2) NULL,

    -- Información adicional
    notas TEXT NULL,

    -- Auditoría
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NULL,
    deleted_at TIMESTAMP WITH TIME ZONE NULL,

    -- Constraints
    CONSTRAINT chk_codigo_format CHECK (codigo ~ '^[A-Z0-9-]+$'),
    CONSTRAINT chk_capacidad_positiva CHECK (capacidad_yardas > 0 AND capacidad_yardas <= 40),
    CONSTRAINT chk_dimensiones_positivas CHECK (
        (largo_m IS NULL OR largo_m > 0) AND
        (ancho_m IS NULL OR ancho_m > 0) AND
        (alto_m IS NULL OR alto_m > 0)
    ),
    CONSTRAINT chk_peso_positivo CHECK (peso_tara_kg IS NULL OR peso_tara_kg >= 0),
    CONSTRAINT chk_costos_positivos CHECK (
        (costo_adquisicion IS NULL OR costo_adquisicion >= 0) AND
        (valor_actual_estimado IS NULL OR valor_actual_estimado >= 0) AND
        (depreciacion_acumulada IS NULL OR depreciacion_acumulada >= 0)
    ),
    CONSTRAINT chk_fechas_logicas CHECK (
        fecha_puesta_operacion IS NULL OR
        fecha_adquisicion IS NULL OR
        fecha_puesta_operacion >= fecha_adquisicion
    ),
    CONSTRAINT chk_proveedor_requerido CHECK (
        (origen = 'fabricado') OR
        (origen = 'comprado' AND proveedor IS NOT NULL)
    )
);

-- =====================================================
-- ÍNDICES PARA CONTENEDORES
-- =====================================================

-- Índice único en código (ya existe por UNIQUE constraint, pero explícito)
CREATE UNIQUE INDEX idx_contenedores_codigo ON contenedores(codigo);

-- Índices para filtros comunes
CREATE INDEX idx_contenedores_estado ON contenedores(estado) WHERE deleted_at IS NULL;
CREATE INDEX idx_contenedores_tipo ON contenedores(tipo) WHERE deleted_at IS NULL;

-- Índice compuesto para consultas tipo+estado (muy común)
CREATE INDEX idx_contenedores_tipo_estado ON contenedores(tipo, estado)
    WHERE deleted_at IS NULL;

-- Índice para soft deletes (optimizar consultas de activos)
CREATE INDEX idx_contenedores_active ON contenedores(id)
    WHERE deleted_at IS NULL;

-- Índice para ordenamiento por fecha de creación
CREATE INDEX idx_contenedores_created_at ON contenedores(created_at DESC);

-- Índice para búsquedas por origen
CREATE INDEX idx_contenedores_origen ON contenedores(origen) WHERE deleted_at IS NULL;

-- Índice para búsquedas por proveedor
CREATE INDEX idx_contenedores_proveedor ON contenedores(proveedor)
    WHERE deleted_at IS NULL AND proveedor IS NOT NULL;

-- =====================================================
-- TABLA: historial_eventos
-- =====================================================

CREATE TABLE historial_eventos (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    contenedor_id UUID NOT NULL REFERENCES contenedores(id) ON DELETE CASCADE,

    -- Tipo de evento
    tipo_evento tipo_evento NOT NULL,
    descripcion TEXT NOT NULL,

    -- Para cambios de estado
    estado_anterior estado_contenedor NULL,
    estado_nuevo estado_contenedor NULL,

    -- Auditoría
    usuario VARCHAR(100) NULL,  -- Username o ID del usuario que hizo el cambio
    timestamp TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Metadata adicional (JSON flexible)
    metadata JSONB NULL,

    -- Índices en la definición
    CONSTRAINT chk_cambio_estado_completo CHECK (
        (tipo_evento != 'cambio_estado') OR
        (estado_anterior IS NOT NULL AND estado_nuevo IS NOT NULL)
    )
);

-- Índices para historial
CREATE INDEX idx_historial_contenedor ON historial_eventos(contenedor_id);
CREATE INDEX idx_historial_timestamp ON historial_eventos(timestamp DESC);
CREATE INDEX idx_historial_tipo_evento ON historial_eventos(tipo_evento);
CREATE INDEX idx_historial_metadata ON historial_eventos USING gin(metadata);

-- =====================================================
-- TABLA: contenedor_fotos
-- =====================================================

CREATE TABLE contenedor_fotos (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    contenedor_id UUID NOT NULL REFERENCES contenedores(id) ON DELETE CASCADE,

    -- URLs de las imágenes
    url TEXT NOT NULL,
    thumbnail_url TEXT NULL,

    -- Información de la foto
    tipo_foto tipo_foto NOT NULL,
    descripcion TEXT NULL,

    -- Metadata
    tamaño_bytes BIGINT NULL,
    mime_type VARCHAR(100) NULL,
    width INTEGER NULL,
    height INTEGER NULL,

    -- Auditoría
    uploaded_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    uploaded_by VARCHAR(100) NULL,

    CONSTRAINT chk_tamaño_positivo CHECK (tamaño_bytes IS NULL OR tamaño_bytes > 0)
);

-- Índices para fotos
CREATE INDEX idx_fotos_contenedor ON contenedor_fotos(contenedor_id);
CREATE INDEX idx_fotos_tipo ON contenedor_fotos(tipo_foto);
CREATE INDEX idx_fotos_uploaded_at ON contenedor_fotos(uploaded_at DESC);

-- =====================================================
-- FUNCIONES Y TRIGGERS
-- =====================================================

-- Función para actualizar automáticamente updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para contenedores
CREATE TRIGGER trg_contenedores_updated_at
    BEFORE UPDATE ON contenedores
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Función para auditoría automática de cambios
CREATE OR REPLACE FUNCTION audit_contenedor_changes()
RETURNS TRIGGER AS $$
BEGIN
    -- Solo auditar si realmente hubo cambios
    IF NEW IS DISTINCT FROM OLD THEN
        INSERT INTO historial_eventos (
            contenedor_id,
            tipo_evento,
            descripcion,
            estado_anterior,
            estado_nuevo,
            usuario,
            timestamp,
            metadata
        ) VALUES (
            NEW.id,
            CASE
                WHEN NEW.estado != OLD.estado THEN 'cambio_estado'::tipo_evento
                ELSE 'actualizacion'::tipo_evento
            END,
            CASE
                WHEN NEW.estado != OLD.estado THEN
                    'Estado cambiado de ' || OLD.estado || ' a ' || NEW.estado
                ELSE
                    'Contenedor actualizado'
            END,
            CASE WHEN NEW.estado != OLD.estado THEN OLD.estado ELSE NULL END,
            CASE WHEN NEW.estado != OLD.estado THEN NEW.estado ELSE NULL END,
            current_user,
            CURRENT_TIMESTAMP,
            jsonb_build_object(
                'old_values', row_to_json(OLD),
                'new_values', row_to_json(NEW)
            )
        );
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para auditoría de actualizaciones
CREATE TRIGGER trg_audit_contenedor_update
    AFTER UPDATE ON contenedores
    FOR EACH ROW
    EXECUTE FUNCTION audit_contenedor_changes();

-- Trigger para auditoría de creación
CREATE OR REPLACE FUNCTION audit_contenedor_creation()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO historial_eventos (
        contenedor_id,
        tipo_evento,
        descripcion,
        usuario,
        timestamp,
        metadata
    ) VALUES (
        NEW.id,
        'creacion'::tipo_evento,
        'Contenedor creado: ' || NEW.codigo,
        current_user,
        CURRENT_TIMESTAMP,
        row_to_json(NEW)::jsonb
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_audit_contenedor_insert
    AFTER INSERT ON contenedores
    FOR EACH ROW
    EXECUTE FUNCTION audit_contenedor_creation();

-- =====================================================
-- FUNCIONES AUXILIARES
-- =====================================================

-- Función para calcular depreciación
CREATE OR REPLACE FUNCTION calcular_depreciacion(
    p_costo_adquisicion DECIMAL,
    p_fecha_adquisicion DATE,
    p_vida_util_años INTEGER DEFAULT 10
)
RETURNS DECIMAL AS $$
DECLARE
    v_años_uso DECIMAL;
    v_depreciacion_anual DECIMAL;
    v_depreciacion_total DECIMAL;
BEGIN
    -- Si no hay costo o fecha, retornar 0
    IF p_costo_adquisicion IS NULL OR p_fecha_adquisicion IS NULL THEN
        RETURN 0;
    END IF;

    -- Calcular años de uso
    v_años_uso := (CURRENT_DATE - p_fecha_adquisicion) / 365.25;

    -- Si ya pasó la vida útil, depreciación es 100%
    IF v_años_uso >= p_vida_util_años THEN
        RETURN p_costo_adquisicion;
    END IF;

    -- Calcular depreciación lineal
    v_depreciacion_anual := p_costo_adquisicion / p_vida_util_años;
    v_depreciacion_total := v_depreciacion_anual * v_años_uso;

    RETURN ROUND(v_depreciacion_total, 2);
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Función para calcular valor actual
CREATE OR REPLACE FUNCTION calcular_valor_actual(
    p_costo_adquisicion DECIMAL,
    p_fecha_adquisicion DATE
)
RETURNS DECIMAL AS $$
DECLARE
    v_depreciacion DECIMAL;
    v_valor_actual DECIMAL;
BEGIN
    IF p_costo_adquisicion IS NULL THEN
        RETURN 0;
    END IF;

    v_depreciacion := calcular_depreciacion(p_costo_adquisicion, p_fecha_adquisicion);
    v_valor_actual := p_costo_adquisicion - v_depreciacion;

    RETURN GREATEST(0, ROUND(v_valor_actual, 2));
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- =====================================================
-- VISTAS ÚTILES
-- =====================================================

-- Vista de contenedores activos con valores calculados
CREATE OR REPLACE VIEW v_contenedores_activos AS
SELECT
    c.*,
    calcular_depreciacion(c.costo_adquisicion, c.fecha_adquisicion) AS depreciacion_calculada,
    calcular_valor_actual(c.costo_adquisicion, c.fecha_adquisicion) AS valor_calculado,
    CASE
        WHEN c.fecha_adquisicion IS NOT NULL THEN
            ROUND((CURRENT_DATE - c.fecha_adquisicion) / 365.25, 1)
        ELSE NULL
    END AS años_uso
FROM contenedores c
WHERE c.deleted_at IS NULL;

COMMENT ON VIEW v_contenedores_activos IS 'Contenedores activos con cálculos de depreciación y valor';

-- Vista de disponibilidad por tipo
CREATE OR REPLACE VIEW v_disponibilidad_por_tipo AS
SELECT
    tipo,
    COUNT(*) FILTER (WHERE estado = 'disponible') AS disponibles,
    COUNT(*) FILTER (WHERE estado = 'en_uso') AS en_uso,
    COUNT(*) FILTER (WHERE estado = 'en_mantenimiento') AS en_mantenimiento,
    COUNT(*) FILTER (WHERE estado = 'en_transito') AS en_transito,
    COUNT(*) FILTER (WHERE estado = 'fuera_de_servicio') AS fuera_servicio,
    COUNT(*) AS total
FROM contenedores
WHERE deleted_at IS NULL
GROUP BY tipo;

COMMENT ON VIEW v_disponibilidad_por_tipo IS 'Resumen de disponibilidad de contenedores por tipo';

-- =====================================================
-- COMENTARIOS EN TABLAS Y COLUMNAS
-- =====================================================

COMMENT ON TABLE contenedores IS 'Tabla principal de contenedores del inventario';
COMMENT ON COLUMN contenedores.id IS 'Identificador único UUID';
COMMENT ON COLUMN contenedores.codigo IS 'Código de identificación visual único (ej: CONT-001)';
COMMENT ON COLUMN contenedores.tipo IS 'Tipo de contenedor (roll_off, carreta, compactador)';
COMMENT ON COLUMN contenedores.capacidad_yardas IS 'Capacidad en yardas cúbicas (1-40)';
COMMENT ON COLUMN contenedores.estado IS 'Estado operativo actual del contenedor';
COMMENT ON COLUMN contenedores.origen IS 'Forma de adquisición (comprado o fabricado)';
COMMENT ON COLUMN contenedores.deleted_at IS 'Fecha de eliminación lógica (soft delete)';

COMMENT ON TABLE historial_eventos IS 'Auditoría completa de eventos del contenedor';
COMMENT ON COLUMN historial_eventos.metadata IS 'Datos adicionales del evento en formato JSONB';

COMMENT ON TABLE contenedor_fotos IS 'Galería de fotos de contenedores';

-- =====================================================
-- DATOS INICIALES (OPCIONAL - Solo para desarrollo)
-- =====================================================

-- Seeds de ejemplo (comentar en producción)
/*
INSERT INTO contenedores (
    codigo, tipo, capacidad_yardas, origen, proveedor,
    costo_adquisicion, fecha_adquisicion, fecha_puesta_operacion,
    largo_m, ancho_m, alto_m, peso_tara_kg, notas
) VALUES
    ('CONT-001', 'roll_off', 20.0, 'comprado', 'Fabricantes Unidos S.A.',
     15000.00, '2023-01-15', '2023-01-20',
     6.0, 2.5, 2.0, 2500.0, 'Contenedor estándar de 20 yardas'),

    ('CONT-002', 'roll_off', 30.0, 'comprado', 'Fabricantes Unidos S.A.',
     20000.00, '2023-02-10', '2023-02-15',
     7.0, 2.5, 2.5, 3200.0, 'Contenedor de alta capacidad'),

    ('CAR-001', 'carreta', 15.0, 'fabricado', NULL,
     8000.00, '2023-03-01', '2023-03-05',
     5.0, 2.0, 1.8, 1800.0, 'Fabricada en taller con material reciclado'),

    ('COMP-001', 'compactador', 25.0, 'comprado', 'Equipos Industriales XYZ',
     35000.00, '2023-04-20', '2023-04-25',
     6.5, 2.5, 2.2, 4500.0, 'Compactador automático para residuos comerciales');
*/

-- =====================================================
-- VERIFICACIÓN DEL SCHEMA
-- =====================================================

-- Query para verificar tablas creadas
SELECT
    table_name,
    table_type
FROM information_schema.tables
WHERE table_schema = 'public'
    AND table_name IN ('contenedores', 'historial_eventos', 'contenedor_fotos')
ORDER BY table_name;

-- Query para verificar constraints
SELECT
    conname AS constraint_name,
    contype AS constraint_type,
    conrelid::regclass AS table_name
FROM pg_constraint
WHERE conrelid IN ('contenedores'::regclass, 'historial_eventos'::regclass)
ORDER BY table_name, constraint_name;

-- Query para verificar índices
SELECT
    schemaname,
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE tablename IN ('contenedores', 'historial_eventos', 'contenedor_fotos')
ORDER BY tablename, indexname;
