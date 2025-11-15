# Modelo de Datos: Contenedor

## Descripción General

El modelo `Contenedor` representa un contenedor físico (roll-off, carreta o compactador) que forma parte del inventario de la empresa. Es la entidad central del sistema y sirve como expediente digital de cada unidad.

## Propósito

- Mantener inventario completo de contenedores
- Tracking de origen (comprado vs fabricado)
- Gestión del ciclo de vida completo
- Cálculo de depreciación y valor actual
- Historial de estados y movimientos
- Base para asignaciones comerciales y mantenimiento

## Diagrama de Entidad

```
┌─────────────────────────────────────┐
│         CONTENEDOR                  │
├─────────────────────────────────────┤
│ PK  id (UUID)                       │
│     codigo (VARCHAR)         UNIQUE │
│     tipo (ENUM)                     │
│     capacidad_yardas (DECIMAL)      │
│     estado (ENUM)                   │
│     origen (ENUM)                   │
│     proveedor (VARCHAR)             │
│     costo_adquisicion (DECIMAL)     │
│     fecha_adquisicion (DATE)        │
│     fecha_puesta_operacion (DATE)   │
│     largo_m (DECIMAL)               │
│     ancho_m (DECIMAL)               │
│     alto_m (DECIMAL)                │
│     peso_tara_kg (DECIMAL)          │
│     valor_actual_estimado (DECIMAL) │
│     depreciacion_acumulada (DECIMAL)│
│     notas (TEXT)                    │
│     created_at (TIMESTAMP)          │
│     updated_at (TIMESTAMP)          │
│     deleted_at (TIMESTAMP)          │
└─────────────────────────────────────┘
```

## Campos Detallados

| Campo | Tipo | Nulo | Descripción | Validaciones | Ejemplo |
|-------|------|------|-------------|--------------|---------|
| `id` | UUID | NO | Identificador único del contenedor | PK, auto-generado | `550e8400-e29b-41d4-a716-446655440000` |
| `codigo` | VARCHAR(20) | NO | Código de identificación visual | UNIQUE, 2-20 chars, solo [A-Z0-9-] | `CONT-001` |
| `tipo` | ENUM | NO | Tipo de contenedor | Ver TipoContenedor | `roll_off` |
| `capacidad_yardas` | DECIMAL(5,2) | NO | Capacidad en yardas cúbicas | > 0, <= 40 | `20.00` |
| `estado` | ENUM | NO | Estado operativo actual | Ver EstadoContenedor | `disponible` |
| `origen` | ENUM | NO | Forma de adquisición | `comprado` o `fabricado` | `fabricado` |
| `proveedor` | VARCHAR(200) | SÍ | Nombre del proveedor | Requerido si origen=comprado | `Fabricantes Unidos S.A.` |
| `costo_adquisicion` | DECIMAL(10,2) | SÍ | Costo inicial en USD | >= 0 | `15000.00` |
| `fecha_adquisicion` | DATE | SÍ | Fecha de compra/fabricación | No futuro | `2023-01-15` |
| `fecha_puesta_operacion` | DATE | SÍ | Fecha de inicio de operaciones | >= fecha_adquisicion | `2023-01-20` |
| `largo_m` | DECIMAL(5,2) | SÍ | Largo en metros | > 0 | `6.00` |
| `ancho_m` | DECIMAL(5,2) | SÍ | Ancho en metros | > 0 | `2.50` |
| `alto_m` | DECIMAL(5,2) | SÍ | Alto en metros | > 0 | `2.00` |
| `peso_tara_kg` | DECIMAL(8,2) | SÍ | Peso vacío en kilogramos | >= 0 | `2500.00` |
| `valor_actual_estimado` | DECIMAL(10,2) | SÍ | Valor con depreciación (calculado) | >= 0 | `12000.00` |
| `depreciacion_acumulada` | DECIMAL(10,2) | SÍ | Depreciación total (calculado) | >= 0 | `3000.00` |
| `notas` | TEXT | SÍ | Observaciones generales | Max 1000 chars | `Fabricado con material...` |
| `created_at` | TIMESTAMP | NO | Fecha de creación del registro | Auto | `2023-01-15T10:30:00Z` |
| `updated_at` | TIMESTAMP | SÍ | Fecha de última modificación | Auto (trigger) | `2023-06-20T14:15:00Z` |
| `deleted_at` | TIMESTAMP | SÍ | Fecha de eliminación lógica | NULL si activo | NULL |

## Enumeraciones

### TipoContenedor
```python
class TipoContenedor(str, Enum):
    ROLL_OFF = "roll_off"        # Contenedor roll-off estándar
    CARRETA = "carreta"           # Carreta de transporte
    COMPACTADOR = "compactador"   # Contenedor con compactador integrado
```

### OrigenContenedor
```python
class OrigenContenedor(str, Enum):
    COMPRADO = "comprado"    # Adquirido de proveedor externo
    FABRICADO = "fabricado"  # Fabricado en taller propio
```

### EstadoContenedor
```python
class EstadoContenedor(str, Enum):
    DISPONIBLE = "disponible"              # Listo para asignación
    EN_USO = "en_uso"                      # Alquilado/En servicio activo
    EN_TRANSITO = "en_transito"            # En camino (pickup/delivery)
    EN_MANTENIMIENTO = "en_mantenimiento"  # En taller
    FUERA_DE_SERVICIO = "fuera_de_servicio" # No operativo temporal
    DADO_DE_BAJA = "dado_de_baja"          # Eliminado del inventario activo
```

## Relaciones

### Relaciones Salientes (Este modelo tiene muchos...)
- `historial_estados` → **HistorialEstado** (1:N)
  - Un contenedor tiene múltiples registros de cambios de estado

- `fotos` → **Foto** (1:N)
  - Un contenedor puede tener múltiples fotos

- `planes_mantenimiento` → **PlanMantenimiento** (1:N)
  - Un contenedor tiene planes de mantenimiento configurados

- `ordenes_trabajo` → **OrdenTrabajo** (1:N)
  - Un contenedor puede tener múltiples órdenes de mantenimiento

- `viajes` → **Viaje** (1:N)
  - Un contenedor participa en múltiples viajes

- `ubicaciones` → **HistorialUbicacion** (1:N)
  - Un contenedor tiene historial de ubicaciones

- `contratos` → **ContratoDetalle** (1:N)
  - Un contenedor puede estar en múltiples contratos (no simultáneos)

- `carreras` → **Carrera** (1:N)
  - Un contenedor puede realizar múltiples carreras

### Relaciones Entrantes (Este modelo pertenece a...)
- Ninguna (es entidad raíz)

## Índices

```sql
-- Índice único en código (búsqueda rápida)
CREATE UNIQUE INDEX idx_contenedores_codigo ON contenedores(codigo);

-- Índice en estado (filtros comunes)
CREATE INDEX idx_contenedores_estado ON contenedores(estado);

-- Índice en tipo (filtros comunes)
CREATE INDEX idx_contenedores_tipo ON contenedores(tipo);

-- Índice parcial para soft deletes (mejorar performance)
CREATE INDEX idx_contenedores_active ON contenedores(deleted_at)
WHERE deleted_at IS NULL;

-- Índice compuesto para búsquedas comunes
CREATE INDEX idx_contenedores_tipo_estado ON contenedores(tipo, estado)
WHERE deleted_at IS NULL;

-- Índice para ordenamiento por fecha
CREATE INDEX idx_contenedores_created_at ON contenedores(created_at DESC);
```

## Reglas de Negocio

### Validaciones de Creación
1. **Código único**: No pueden existir dos contenedores con el mismo código
2. **Proveedor obligatorio**: Si `origen = 'comprado'`, el campo `proveedor` es requerido
3. **Fechas lógicas**: `fecha_puesta_operacion >= fecha_adquisicion`
4. **Capacidad válida**: `capacidad_yardas` debe estar entre 1 y 40 yardas cúbicas
5. **Código formato**: Solo letras mayúsculas, números y guiones
6. **Estado inicial**: Nuevos contenedores se crean con estado `disponible` por defecto

### Validaciones de Actualización
1. **Código inmutable**: El código NO se puede cambiar una vez creado (consideración de negocio)
2. **Tipo consistente**: Cambiar el tipo requiere validación especial (puede afectar contratos)
3. **Costos positivos**: `costo_adquisicion` siempre debe ser >= 0

### Cálculos Automáticos

#### Depreciación
```python
def calcular_depreciacion(contenedor):
    """
    Depreciación lineal a 10 años
    """
    if not contenedor.costo_adquisicion or not contenedor.fecha_adquisicion:
        return 0

    años_uso = (date.today() - contenedor.fecha_adquisicion).days / 365.25
    vida_util_años = 10

    if años_uso >= vida_util_años:
        return contenedor.costo_adquisicion  # 100% depreciado

    depreciacion_anual = contenedor.costo_adquisicion / vida_util_años
    return depreciacion_anual * años_uso
```

#### Valor Actual
```python
def calcular_valor_actual(contenedor):
    """
    Valor actual = Costo adquisición - Depreciación acumulada
    """
    if not contenedor.costo_adquisicion:
        return 0

    depreciacion = calcular_depreciacion(contenedor)
    return max(0, contenedor.costo_adquisicion - depreciacion)
```

### Restricciones de Estado
1. **No eliminar si en uso**: No se puede hacer soft delete si `estado != 'disponible'`
2. **Validar transiciones**: Solo ciertas transiciones de estado son válidas (ver Fase 2)

## Triggers de Base de Datos

### Actualización Automática de `updated_at`
```sql
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_contenedores_updated_at
    BEFORE UPDATE ON contenedores
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();
```

### Auditoría de Cambios
```sql
CREATE OR REPLACE FUNCTION audit_contenedor_changes()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO historial_eventos (
        contenedor_id,
        tipo_evento,
        estado_anterior,
        estado_nuevo,
        usuario,
        timestamp,
        metadata
    ) VALUES (
        NEW.id,
        'actualizacion',
        row_to_json(OLD),
        row_to_json(NEW),
        current_user,
        CURRENT_TIMESTAMP,
        jsonb_build_object('changes', hstore(NEW) - hstore(OLD))
    );
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER audit_contenedor_update
    AFTER UPDATE ON contenedores
    FOR EACH ROW
    EXECUTE FUNCTION audit_contenedor_changes();
```

## Casos de Uso

### UC-1: Registrar Contenedor Comprado
```
Actor: Administrador
Flujo:
1. Usuario completa formulario con datos del contenedor
2. Sistema valida código único
3. Sistema valida que proveedor esté presente (origen=comprado)
4. Sistema crea contenedor con estado "disponible"
5. Sistema genera evento de auditoría
```

### UC-2: Registrar Contenedor Fabricado en Taller
```
Actor: Jefe de Taller
Flujo:
1. Usuario completa formulario con datos del contenedor
2. Usuario especifica origen="fabricado"
3. Sistema NO requiere proveedor
4. Sistema puede vincular con orden de fabricación (futuro)
5. Sistema puede listar materiales usados desde ERP (futuro)
6. Sistema crea contenedor con estado "disponible"
```

### UC-3: Consultar Valor Actual del Inventario
```
Actor: Gerente Financiero
Flujo:
1. Sistema calcula depreciación de cada contenedor activo
2. Sistema suma valores actuales
3. Sistema genera reporte con:
   - Valor total de inventario
   - Depreciación acumulada total
   - Desglose por tipo de contenedor
```

### UC-4: Marcar Contenedor como Dado de Baja
```
Actor: Administrador
Flujo:
1. Usuario selecciona contenedor
2. Sistema valida que estado sea "fuera_de_servicio"
3. Usuario confirma baja definitiva
4. Sistema cambia estado a "dado_de_baja"
5. Sistema hace soft delete (deleted_at = now())
6. Sistema genera evento de auditoría
```

## Queries Comunes

### Contenedores Disponibles por Tipo
```sql
SELECT tipo, COUNT(*) as cantidad
FROM contenedores
WHERE estado = 'disponible'
  AND deleted_at IS NULL
GROUP BY tipo
ORDER BY tipo;
```

### Top 10 Contenedores Más Costosos
```sql
SELECT codigo, tipo, costo_adquisicion, valor_actual_estimado
FROM contenedores
WHERE deleted_at IS NULL
ORDER BY costo_adquisicion DESC
LIMIT 10;
```

### Contenedores que Requieren Pronto Mantenimiento
```sql
-- (Requiere join con próxima fase)
SELECT c.codigo, c.tipo, pm.proxima_fecha
FROM contenedores c
JOIN planes_mantenimiento pm ON c.id = pm.contenedor_id
WHERE pm.proxima_fecha <= CURRENT_DATE + INTERVAL '7 days'
  AND c.estado != 'en_mantenimiento'
  AND c.deleted_at IS NULL
ORDER BY pm.proxima_fecha;
```

### Valor Total del Inventario
```sql
SELECT
    SUM(costo_adquisicion) as costo_total_adquisicion,
    SUM(valor_actual_estimado) as valor_actual_total,
    SUM(depreciacion_acumulada) as depreciacion_total
FROM contenedores
WHERE deleted_at IS NULL;
```

## Consideraciones de Performance

1. **Paginación obligatoria**: Siempre usar LIMIT/OFFSET en listados
2. **Índices**: Aprovechar índices en filtros comunes (tipo, estado)
3. **Soft deletes**: Siempre incluir `WHERE deleted_at IS NULL` en queries
4. **Cálculos**: Valor actual y depreciación pueden calcularse on-the-fly o almacenarse (trade-off)
5. **Cache**: Listas de contenedores disponibles son buenos candidatos para cache (Redis)

## Extensiones Futuras (Fases Posteriores)

- [ ] **Tags/Etiquetas**: Clasificación flexible con tags personalizados
- [ ] **Grupo/Flota**: Agrupar contenedores por flota o ubicación
- [ ] **Gemelos**: Relación entre contenedores idénticos
- [ ] **Tracking GPS**: Integración con dispositivos GPS
- [ ] **Sensores IoT**: Nivel de llenado, temperatura, etc.
- [ ] **Documentos adjuntos**: PDFs de certificaciones, manuales, etc.
- [ ] **Scheduling predictivo**: ML para predecir necesidad de mantenimiento

## Migraciones

### Versión 1.0 (Fase 1)
- Crear tabla `contenedores`
- Crear enums
- Crear índices básicos
- Crear triggers de auditoría

### Versión 1.1 (Fase 2)
- Agregar campos relacionados a estados avanzados

### Versión 1.2 (Fase 3)
- Agregar campos de ubicación/GPS (si aplica)

## Testing

### Datos de Prueba (Seeds)
```python
contenedores_test = [
    {
        "codigo": "TEST-R20-001",
        "tipo": "roll_off",
        "capacidad_yardas": 20.0,
        "origen": "comprado",
        "proveedor": "Proveedor Test",
        "costo_adquisicion": 15000.00,
        "fecha_adquisicion": "2023-01-15",
        "fecha_puesta_operacion": "2023-01-20",
    },
    {
        "codigo": "TEST-CAR-001",
        "tipo": "carreta",
        "capacidad_yardas": 15.0,
        "origen": "fabricado",
        "costo_adquisicion": 8000.00,
        "fecha_adquisicion": "2023-02-10",
        "fecha_puesta_operacion": "2023-02-15",
    }
]
```

### Escenarios de Test
1. Crear contenedor válido
2. Rechazar código duplicado
3. Validar proveedor requerido cuando origen=comprado
4. Validar fechas lógicas
5. Soft delete exitoso
6. Calcular depreciación correctamente
7. Filtrar por tipo y estado
8. Paginación funciona correctamente
