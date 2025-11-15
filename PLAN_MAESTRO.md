# Plan Maestro - Sistema de Administración de Contenedores Roll-Off

## 🎯 Metodología: API-First + Contract-Driven Development

### Principios de Desarrollo
1. **SIEMPRE se define primero el contrato API (OpenAPI/Swagger)**
2. **SIEMPRE se validan los schemas antes de codificar**
3. **Backend implementa según contrato → Frontend consume según contrato**
4. **Cada fase termina con testing end-to-end completo**
5. **NO se avanza a siguiente fase hasta validar 100% la anterior**

---

## 📐 Arquitectura General

### Stack Tecnológico
- **Backend**: Python 3.11+ con FastAPI
- **Base de Datos**: PostgreSQL 15+
- **Cache/Queue**: Redis 7+
- **Frontend**: Flutter Web/Mobile (responsivo)
- **API Docs**: OpenAPI 3.1 + Swagger UI
- **Testing**: Pytest + Flutter Test
- **Validación**: Pydantic v2 (backend) + freezed (Flutter)

### Estructura de Carpetas
```
contenedores/
├── backend/
│   ├── app/
│   │   ├── api/          # Endpoints por módulo
│   │   ├── models/       # SQLAlchemy models
│   │   ├── schemas/      # Pydantic schemas (validación)
│   │   ├── services/     # Lógica de negocio
│   │   ├── repositories/ # Acceso a datos
│   │   └── core/         # Config, seguridad, utils
│   ├── tests/
│   └── alembic/          # Migraciones DB
├── frontend/
│   ├── lib/
│   │   ├── models/       # Data models (freezed)
│   │   ├── services/     # API clients
│   │   ├── providers/    # State management
│   │   ├── screens/      # Pantallas
│   │   └── widgets/      # Componentes reutilizables
│   └── test/
└── docs/
    ├── api/              # Specs OpenAPI por módulo
    ├── database/         # Esquemas y diagramas
    ├── models/           # Definiciones de modelos
    └── workflows/        # Flujos de trabajo
```

---

## 🏗️ FASE 0: Fundación y Configuración (CRÍTICA)

**Duración estimada**: 1 semana
**Objetivo**: Establecer base sólida, herramientas de validación y flujo de trabajo

### Entregables
- [ ] Configuración de proyecto backend (FastAPI + PostgreSQL + Alembic)
- [ ] Configuración de proyecto frontend (Flutter Web)
- [ ] Sistema de autenticación base (JWT)
- [ ] OpenAPI generado automáticamente
- [ ] Cliente API generado para Flutter (openapi-generator)
- [ ] CI/CD básico (linting, type checking)
- [ ] Docker compose para desarrollo local
- [ ] Documentación de workflow

### Validación de Fase
✅ Backend corre y muestra Swagger UI en `/docs`
✅ Frontend conecta con backend y obtiene health check
✅ Tests de integración pasan
✅ Docker compose levanta todo el stack

---

## 🏗️ FASE 1: Gestión de Contenedores - Core (Módulo Base)

**Duración estimada**: 3 semanas
**Objetivo**: Sistema completo de gestión de contenedores con todas sus propiedades

### Sub-Fase 1.1: Definición de Contratos (Semana 1)
**Orden de ejecución**:

1. **Día 1-2: Modelado de Datos**
   - Definir modelo de datos en `/docs/models/contenedor.md`
   - Crear diagrama ER de base de datos
   - Validar con stakeholders

2. **Día 3-4: Especificación OpenAPI**
   - Crear `/docs/api/contenedores.yaml` con OpenAPI 3.1
   - Definir TODOS los endpoints:
     - `POST /api/v1/contenedores` - Crear contenedor
     - `GET /api/v1/contenedores` - Listar (con filtros, paginación)
     - `GET /api/v1/contenedores/{id}` - Obtener detalle
     - `PUT /api/v1/contenedores/{id}` - Actualizar
     - `PATCH /api/v1/contenedores/{id}/estado` - Cambiar estado
     - `DELETE /api/v1/contenedores/{id}` - Eliminar (soft delete)
     - `GET /api/v1/contenedores/{id}/historial` - Historial completo
   - Definir TODOS los schemas:
     - `ContenedorCreate` (input creación)
     - `ContenedorUpdate` (input actualización)
     - `ContenedorResponse` (output detalle)
     - `ContenedorList` (output lista)
     - `EstadoContenedor` (enum)
     - `OrigenContenedor` (enum)
   - Validar estructura con mock server

3. **Día 5: Generación de Código Base**
   - Generar modelos Pydantic desde OpenAPI
   - Generar cliente Flutter desde OpenAPI
   - Validar que compila en ambos lados

**Entregables Sub-Fase 1.1**:
- ✅ `/docs/models/contenedor.md` - Especificación completa
- ✅ `/docs/api/contenedores.yaml` - Contrato API OpenAPI
- ✅ `/docs/database/schema_contenedores.sql` - DDL inicial
- ✅ Mock server corriendo con respuestas de ejemplo

### Sub-Fase 1.2: Implementación Backend (Semana 2)
**Orden de ejecución**:

1. **Día 1: Base de Datos**
   - Crear modelo SQLAlchemy `models/contenedor.py`
   - Crear migración Alembic inicial
   - Ejecutar migración y validar schema
   - Crear seeds de datos de prueba

2. **Día 2-3: Capa de Repositorio**
   - Implementar `repositories/contenedor_repository.py`
   - Métodos CRUD completos con queries optimizadas
   - Tests unitarios del repositorio

3. **Día 4: Capa de Servicio**
   - Implementar `services/contenedor_service.py`
   - Lógica de negocio (validaciones, cálculos, auditoría)
   - Tests unitarios de servicio

4. **Día 5: API Endpoints**
   - Implementar `api/v1/contenedores.py`
   - EXACTAMENTE según especificación OpenAPI
   - Validar que Swagger UI coincide 100% con spec
   - Tests de integración end-to-end

**Entregables Sub-Fase 1.2**:
- ✅ Modelo DB creado y migrado
- ✅ Repositorio implementado con tests (100% coverage)
- ✅ Servicio implementado con tests (100% coverage)
- ✅ API implementada con tests de integración
- ✅ Swagger UI disponible en `/docs`
- ✅ Postman collection funcionando

### Sub-Fase 1.3: Implementación Frontend (Semana 3)
**Orden de ejecución**:

1. **Día 1: Modelos y API Client**
   - Generar/actualizar modelos freezed
   - Configurar cliente API (Dio)
   - Implementar servicio `contenedor_service.dart`
   - Tests unitarios del servicio

2. **Día 2: State Management**
   - Implementar providers (Riverpod)
   - `contenedorListProvider`
   - `contenedorDetailProvider`
   - `contenedorFormProvider`
   - Tests de providers

3. **Día 3-4: Interfaces de Usuario**
   - Pantalla de listado con:
     - Tabla responsiva con paginación
     - Filtros avanzados
     - Búsqueda
     - Estados visuales
   - Pantalla de detalle/visualización
   - Pantalla de creación/edición con:
     - Formulario completo validado
     - Campos condicionales según origen
     - Upload de fotos
   - Tests de widgets

4. **Día 5: Integración y Validación**
   - Tests end-to-end completos
   - Validación en diferentes resoluciones
   - Manejo de errores y estados de carga
   - Performance testing

**Entregables Sub-Fase 1.3**:
- ✅ Modelos Flutter generados y validados
- ✅ Servicio API implementado con tests
- ✅ Providers implementados con tests
- ✅ UI completa y responsiva
- ✅ Tests E2E pasando
- ✅ App funciona offline (cache básico)

### Validación de FASE 1 Completa
✅ CRUD completo de contenedores funciona end-to-end
✅ Todos los campos se guardan y recuperan correctamente
✅ Validaciones funcionan en frontend y backend
✅ Paginación y filtros funcionan
✅ UI es responsiva (mobile, tablet, desktop)
✅ Coverage de tests > 80% en backend y frontend
✅ Performance: Lista de 1000 contenedores carga en < 2s
✅ Documentación actualizada

**NO AVANZAR A FASE 2 HASTA CUMPLIR TODO LO ANTERIOR**

---

## 🏗️ FASE 2: Sistema de Estados y Transiciones

**Duración estimada**: 2 semanas
**Objetivo**: Máquina de estados para contenedores + auditoría completa

### Sub-Fase 2.1: Definición de Contratos (Días 1-2)

**Entregables**:
- `/docs/models/estados.md` - Diagrama de estados y transiciones
- `/docs/api/estados.yaml` - Endpoints de cambios de estado
- Schemas:
  - `EstadoContenedor` (enum extendido)
  - `CambioEstadoRequest`
  - `HistorialEstadoResponse`
  - `TransicionValida` (matriz de transiciones)

### Sub-Fase 2.2: Implementación Backend (Días 3-7)

**Día 3-4: Máquina de Estados**
- Implementar `services/estado_service.py`
- Validador de transiciones
- Triggers automáticos (ej: en mantenimiento → alerta a dispatch)
- Auditoría de cambios
- Tests completos de todas las transiciones

**Día 5: Historial y Auditoría**
- Tabla `contenedor_historial_estados`
- Endpoints de consulta de historial
- Reportes de tiempo en cada estado

**Día 6-7: API y Testing**
- Endpoints implementados
- Tests de integración
- Validación de reglas de negocio

### Sub-Fase 2.3: Implementación Frontend (Días 8-10)

**Día 8: Componente de Estados**
- Widget de estado actual (badge visual)
- Widget de cambio de estado (dropdown inteligente)
- Timeline de historial de estados

**Día 9-10: Integración**
- Integrar en pantallas existentes
- Validación de transiciones en UI
- Confirmaciones de cambios críticos
- Tests E2E

### Validación de FASE 2
✅ Máquina de estados funciona correctamente
✅ Solo transiciones válidas son permitidas
✅ Historial se registra correctamente
✅ UI refleja estados en tiempo real
✅ Tests cubren todas las transiciones

---

## 🏗️ FASE 3: Gestión de Ubicaciones e Integración con Romana

**Duración estimada**: 3 semanas
**Objetivo**: Tracking completo de ubicaciones + sync con sistema Romana

### Sub-Fase 3.1: Definición de Contratos (Días 1-3)

**Entregables**:
- `/docs/models/ubicaciones.md`
- `/docs/models/viajes.md`
- `/docs/api/ubicaciones.yaml`
- `/docs/api/integracion_romana.yaml`
- `/docs/workflows/sync_romana.md` - Proceso de sincronización

**Schemas**:
- `Ubicacion` (lat, lng, dirección, tipo)
- `HistorialUbicacion`
- `Viaje` (origen, destino, fechas, contenedor, camión)
- `SyncRomanaRequest` (datos del sistema Romana)

### Sub-Fase 3.2: Backend - Ubicaciones (Días 4-8)

**Día 4-5: Modelos y Repositorios**
- Tabla `ubicaciones`
- Tabla `historial_ubicaciones`
- Tabla `viajes`
- Relaciones con contenedores
- Geocodificación (integración OpenStreetMap)

**Día 6-7: Servicios**
- `ubicacion_service.py`
- `viaje_service.py`
- Cálculo de tiempo de permanencia
- Detección de contenedores "olvidados"
- Alertas automáticas

**Día 8: API**
- Endpoints de ubicaciones
- Endpoints de viajes
- Mapa de ubicaciones actuales
- Tests completos

### Sub-Fase 3.3: Backend - Integración Romana (Días 9-11)

**Día 9: Análisis del Sistema Romana**
- Documentar estructura de datos de Romana
- Crear adaptador/parser de datos
- Definir mapping de campos

**Día 10: Servicio de Sincronización**
- `romana_sync_service.py`
- Import manual (API o archivo)
- Validación de datos
- Manejo de duplicados
- Logs de sincronización

**Día 11: Automatización**
- Task programada (Celery)
- Endpoint de sync manual
- Dashboard de status de sync
- Tests de integración

### Sub-Fase 3.4: Frontend (Días 12-15)

**Día 12-13: Pantallas de Ubicaciones**
- Lista de ubicaciones históricas
- Mapa interactivo (Google Maps/OSM)
- Filtros por fecha/cliente
- Timeline de movimientos

**Día 14: Gestión de Viajes**
- Lista de viajes por contenedor
- Detalle de viaje
- Estadísticas de uso

**Día 15: Integración y Testing**
- Sincronización en UI
- Status de sync con Romana
- Tests E2E

### Validación de FASE 3
✅ Sistema de ubicaciones funciona correctamente
✅ Integración con Romana importa datos correctamente
✅ Mapas muestran ubicaciones actuales
✅ Historial de viajes es preciso
✅ Alertas de contenedores olvidados funcionan
✅ Performance: Sync de 1000 viajes < 30s

---

## 🏗️ FASE 4: Sistema de Mantenimiento Preventivo y Correctivo

**Duración estimada**: 4 semanas
**Objetivo**: CMMS completo para contenedores

### Sub-Fase 4.1: Definición de Contratos (Días 1-3)

**Entregables**:
- `/docs/models/mantenimiento.md`
- `/docs/api/mantenimiento.yaml`
- `/docs/workflows/mantenimiento_preventivo.md`
- `/docs/workflows/mantenimiento_correctivo.md`

**Schemas**:
- `PlanMantenimiento` (configuración preventiva)
- `OrdenTrabajo` (orden de mantenimiento)
- `ChecklistInspeccion`
- `ActividadMantenimiento`
- `Mecanico` / `Tecnico`

### Sub-Fase 4.2: Backend - Mantenimiento Preventivo (Días 4-9)

**Día 4-5: Modelos**
- Tabla `planes_mantenimiento`
- Tabla `ordenes_trabajo`
- Tabla `actividades_mantenimiento`
- Tabla `checklists_inspeccion`
- Relaciones y constraints

**Día 6-7: Lógica de Generación Automática**
- `mantenimiento_preventivo_service.py`
- Cálculo de próxima fecha según reglas:
  - Por horas de uso
  - Por número de viajes
  - Por tiempo transcurrido
  - Por kilometraje
- Generación automática de órdenes
- Sistema de priorización

**Día 8-9: Alertas y Notificaciones**
- Motor de alertas escalonadas
- Integración con sistema de notificaciones
- API de mantenimientos pendientes
- Tests completos

### Sub-Fase 4.3: Backend - Mantenimiento Correctivo (Días 10-14)

**Día 10-11: Órdenes de Trabajo**
- CRUD completo de órdenes
- Estados de orden (Pendiente, En Proceso, Completada, Cancelada)
- Asignación de técnicos
- Estimación de tiempo y costos
- Repositorio y servicio

**Día 12-13: Gestión de Técnicos**
- CRUD de técnicos
- Asignación de trabajos
- Carga de trabajo actual
- Historial de trabajos por técnico

**Día 14: API y Testing**
- Endpoints completos
- Tests de integración
- Validación de flujos

### Sub-Fase 4.4: Backend - Integración ERP (Días 15-17)

**Día 15: Análisis de ERP**
- Documentar API/estructura del ERP
- Definir campos a sincronizar
- Crear adaptador

**Día 16-17: Servicio de Integración**
- `erp_integration_service.py`
- Envío de consumo de materiales
- Recepción de costos
- Sincronización bidireccional
- Tests con mock del ERP

### Sub-Fase 4.5: Frontend (Días 18-20)

**Día 18: Pantallas de Planes**
- Configuración de planes preventivos
- Calendario de mantenimientos
- Dashboard de próximos vencimientos

**Día 19: Órdenes de Trabajo**
- Lista de órdenes (con filtros)
- Creación de orden
- Detalle de orden
- Asignación de técnicos
- Registro de actividades
- Cierre de orden

**Día 20: Checklists e Inspecciones**
- Componente de checklist dinámico
- Registro de inspecciones
- Galería de fotos

### Validación de FASE 4
✅ Sistema genera automáticamente órdenes preventivas
✅ Alertas se envían en tiempos correctos
✅ Órdenes de trabajo se gestionan completamente
✅ Integración con ERP sincroniza materiales
✅ Checklists son flexibles y personalizables
✅ Reportes de mantenimiento son precisos

---

## 🏗️ FASE 5: Sistema de Alertas y Notificaciones Multi-Canal

**Duración estimada**: 2 semanas
**Objetivo**: Motor de notificaciones robusto (in-app, email, WhatsApp)

### Sub-Fase 5.1: Definición de Contratos (Días 1-2)

**Entregables**:
- `/docs/models/notificaciones.md`
- `/docs/api/notificaciones.yaml`
- `/docs/workflows/motor_alertas.md`

**Schemas**:
- `TipoAlerta` (enum)
- `CanalNotificacion` (enum)
- `PreferenciaNotificacion` (por usuario)
- `Notificacion`
- `AlertaGenerada`

### Sub-Fase 5.2: Backend (Días 3-8)

**Día 3-4: Motor de Alertas**
- `alert_engine_service.py`
- Evaluador de condiciones
- Cola de procesamiento (Celery + Redis)
- Persistencia de alertas generadas

**Día 5: Canal In-App**
- WebSocket para notificaciones real-time
- Persistencia en DB
- Marca de leído/no leído
- API de notificaciones del usuario

**Día 6: Canal Email**
- Templates de email (HTML responsive)
- Servicio de envío (SMTP/SendGrid)
- Cola de envío
- Tracking de entregas

**Día 7: Canal WhatsApp**
- Integración WhatsApp Business API
- Templates aprobados
- Servicio de envío
- Manejo de rate limits

**Día 8: Preferencias y Testing**
- CRUD de preferencias de usuario
- Tests de todos los canales
- Tests de concurrencia

### Sub-Fase 5.3: Frontend (Días 9-10)

**Día 9: Componentes de Notificaciones**
- Badge de notificaciones en navbar
- Panel de notificaciones
- WebSocket client
- Sonidos/vibración

**Día 10: Configuración de Preferencias**
- Pantalla de preferencias de usuario
- Toggle por tipo de alerta y canal
- Tests

### Validación de FASE 5
✅ Alertas se generan automáticamente según condiciones
✅ Notificaciones in-app funcionan en tiempo real
✅ Emails se envían correctamente
✅ WhatsApp se envía correctamente (si configurado)
✅ Usuarios pueden configurar sus preferencias
✅ No hay pérdida de notificaciones

---

## 🏗️ FASE 6: Gestión Comercial (Contratos y Carreras)

**Duración estimada**: 3 semanas
**Objetivo**: Módulo completo de operaciones comerciales

### Sub-Fase 6.1: Definición de Contratos (Días 1-3)

**Entregables**:
- `/docs/models/contratos.md`
- `/docs/models/carreras.md`
- `/docs/api/contratos.yaml`
- `/docs/api/carreras.yaml`

**Schemas**:
- `Cliente`
- `Contrato` (alquiler)
- `ContratoLineaDetalle` (contenedores asignados)
- `Carrera` (servicio puntual)
- `Tarifa`
- `EstadoContrato` (enum)

### Sub-Fase 6.2: Backend - Clientes (Días 4-6)

- Modelo de clientes
- CRUD completo
- Historial de servicios por cliente
- API y tests

### Sub-Fase 6.3: Backend - Contratos (Días 7-12)

**Día 7-8: Modelos y Lógica**
- Tablas de contratos
- Asignación de contenedores
- Validación de disponibilidad
- Cálculo de tarifas

**Día 9-10: Gestión de Vigencia**
- Alertas de vencimiento
- Renovación automática/manual
- Liberación de contenedores al vencer
- Facturación periódica (integración)

**Día 11-12: API y Testing**
- Endpoints completos
- Tests de lógica de negocio
- Tests de concurrencia (mismo contenedor)

### Sub-Fase 6.4: Backend - Carreras (Días 13-15)

- Modelo de carreras
- Registro de servicio puntual
- Cálculo de tarifas
- Integración con viajes
- API y tests

### Sub-Fase 6.5: Frontend (Días 16-21)

**Día 16-17: Clientes**
- CRUD de clientes
- Vista de historial

**Día 18-19: Contratos**
- Lista de contratos
- Creación de contrato
- Asignación de contenedores
- Renovación
- Dashboard de contratos activos

**Día 20-21: Carreras**
- Registro de carreras
- Lista y filtros
- Integración con viajes
- Tests E2E

### Validación de FASE 6
✅ CRUD de clientes completo
✅ Contratos se gestionan correctamente
✅ Contenedores no se pueden asignar si no están disponibles
✅ Alertas de vencimiento funcionan
✅ Carreras se registran correctamente
✅ Integración con facturación funciona

---

## 🏗️ FASE 7: Reportes, Analytics y Business Intelligence

**Duración estimada**: 3 semanas
**Objetivo**: Dashboard ejecutivo y reportes avanzados

### Sub-Fase 7.1: Definición (Días 1-2)

**Entregables**:
- `/docs/reportes/catalogo_reportes.md`
- `/docs/api/reportes.yaml`
- Mockups de dashboards

### Sub-Fase 7.2: Backend - Motor de Reportes (Días 3-12)

**Día 3-5: Queries Optimizadas**
- Vistas materializadas para reportes
- Queries SQL optimizadas
- Índices específicos
- Cache de resultados

**Día 6-8: Reportes Operativos**
- Utilización de contenedores
- Disponibilidad por tipo
- Rotación
- Tiempo promedio de alquiler
- Viajes por contenedor

**Día 9-11: Reportes Financieros**
- Ingresos por contenedor
- Costos de mantenimiento
- ROI por contenedor
- Rentabilidad por tipo
- Proyecciones

**Día 12: API y Export**
- Endpoints de reportes
- Export a Excel/PDF
- Programación de reportes
- Tests

### Sub-Fase 7.3: Frontend (Días 13-21)

**Día 13-15: Dashboard Ejecutivo**
- KPIs principales
- Gráficas interactivas (FL Chart)
- Filtros por fecha
- Responsive

**Día 16-18: Reportes Detallados**
- Generador de reportes
- Filtros avanzados
- Tablas con drill-down
- Export

**Día 19-21: Analytics Avanzados**
- Análisis de tendencias
- Predicciones (si aplica ML)
- Comparativas
- Tests

### Validación de FASE 7
✅ Dashboard carga en < 3s
✅ Reportes son precisos (validados con data real)
✅ Export a Excel/PDF funciona
✅ Gráficas son interactivas
✅ Performance con 10K+ registros es aceptable

---

## 🏗️ FASE 8: App Móvil para Conductores

**Duración estimada**: 2 semanas
**Objetivo**: App nativa para operación en campo

### Sub-Fase 8.1: Definición (Días 1-2)

**Entregables**:
- `/docs/workflows/conductor_workflow.md`
- `/docs/api/mobile.yaml`
- Mockups de app móvil

### Sub-Fase 8.2: Backend (Días 3-5)

- Endpoints específicos para móvil
- Autenticación móvil
- Sync offline
- API optimizada para móvil

### Sub-Fase 8.3: Frontend Mobile (Días 6-14)

**Día 6-8: Core Features**
- Login
- Lista de órdenes del día
- Escaneo QR
- Geolocalización

**Día 9-11: Operaciones**
- Check-in/Check-out
- Captura de fotos
- Reportar incidencias
- Firma digital del cliente

**Día 12-14: Offline y Testing**
- Modo offline
- Sincronización
- Tests en dispositivos reales
- Performance

### Validación de FASE 8
✅ App funciona offline
✅ Sincronización es confiable
✅ Escaneo QR funciona rápido
✅ Fotos se suben correctamente
✅ UX es fluida en dispositivos gama media

---

## 🏗️ FASE 9: Seguridad, Performance y Productización

**Duración estimada**: 2 semanas
**Objetivo**: Preparar para producción

### Checklist

**Seguridad**:
- [ ] Penetration testing
- [ ] Validación OWASP Top 10
- [ ] Rate limiting
- [ ] Encriptación de datos sensibles
- [ ] Backup automático
- [ ] Disaster recovery plan

**Performance**:
- [ ] Load testing (1000+ usuarios concurrentes)
- [ ] Optimización de queries
- [ ] CDN para assets
- [ ] Lazy loading
- [ ] Image optimization
- [ ] Database tuning

**Infraestructura**:
- [ ] CI/CD completo
- [ ] Monitoring (Sentry, Prometheus)
- [ ] Logging centralizado
- [ ] Health checks
- [ ] Auto-scaling
- [ ] Backup automatizado

**Documentación**:
- [ ] Manual de usuario
- [ ] Documentación técnica completa
- [ ] Runbooks para operaciones
- [ ] Training materials

### Validación de FASE 9
✅ Penetration test sin issues críticos
✅ Load test soporta carga esperada
✅ Uptime SLA definido y medible
✅ Backups automáticos funcionan
✅ Rollback probado
✅ Equipo capacitado

---

## 🏗️ FASE 10 (Futuro): IoT y Features Avanzadas

**Funcionalidades**:
- Integración con GPS trackers en tiempo real
- Sensores de llenado de contenedores
- ML para predicción de mantenimiento
- Optimización de rutas con IA
- Reconocimiento de imágenes para evaluación de daños

---

## 📊 Métricas de Éxito por Fase

| Fase | Coverage Tests | Performance | Bugs Críticos | Docs |
|------|---------------|-------------|---------------|------|
| 1    | > 80%         | Lista 1K < 2s | 0 | 100% |
| 2    | > 80%         | Transición < 500ms | 0 | 100% |
| 3    | > 75%         | Sync 1K viajes < 30s | 0 | 100% |
| 4    | > 80%         | Gen órdenes < 5s | 0 | 100% |
| 5    | > 75%         | Notif real-time < 1s | 0 | 100% |
| 6    | > 80%         | CRUD < 1s | 0 | 100% |
| 7    | > 70%         | Dashboard < 3s | 0 | 100% |
| 8    | > 75%         | Sync offline < 10s | 0 | 100% |
| 9    | > 85%         | Load test 1K users | 0 | 100% |

---

## 🔄 Workflow de Cada Fase

```
1. DISEÑO
   ├─ Definir modelos de datos (docs/models/)
   ├─ Crear esquema DB (docs/database/)
   └─ Escribir spec OpenAPI (docs/api/)

2. VALIDACIÓN DE DISEÑO
   ├─ Review con stakeholders
   ├─ Mock server con ejemplos
   └─ Generación de código base

3. BACKEND
   ├─ Modelos SQLAlchemy + migración
   ├─ Repositorio + tests
   ├─ Servicio + tests
   └─ API + tests integración

4. VALIDACIÓN BACKEND
   ├─ Tests pasan 100%
   ├─ Swagger UI correcto
   └─ Postman collection funciona

5. FRONTEND
   ├─ Generar modelos desde OpenAPI
   ├─ Servicio API + tests
   ├─ Providers + tests
   └─ UI + tests E2E

6. VALIDACIÓN FRONTEND
   ├─ Tests E2E pasan
   ├─ UI responsive
   └─ Performance OK

7. VALIDACIÓN DE FASE
   ├─ Checklist de fase completo
   ├─ Demo con stakeholders
   └─ Sign-off para siguiente fase
```

---

## 📝 Convenciones de Código

### Backend (Python)
```python
# Naming
- Modelos: PascalCase (Contenedor, OrdenTrabajo)
- Funciones: snake_case (get_contenedor, create_orden)
- Constantes: UPPER_SNAKE_CASE (MAX_CONTENEDORES)

# Estructura de archivo
1. Imports (stdlib, third-party, local)
2. Constants
3. Type definitions
4. Functions/Classes
5. Main execution (if applicable)

# Docstrings: Google style
# Type hints: SIEMPRE (mypy strict)
# Tests: test_<nombre_funcion>_<escenario>
```

### Frontend (Flutter/Dart)
```dart
// Naming
- Classes: PascalCase (ContenedorScreen, ContenedorCard)
- Variables/Functions: camelCase (contenedorList, fetchContenedores)
- Constants: lowerCamelCase con const (defaultPadding)
- Private: _prefijo (_privateMethod)

// Estructura de widget
1. Constructor
2. State variables
3. Lifecycle methods
4. Build method
5. Helper methods
6. Event handlers

// State management: Riverpod
// Modelos: freezed + json_serializable
// Tests: widget_test, integration_test
```

---

## 🚀 Criterios de "Definition of Done"

Una tarea/fase está completa SOLO SI:
- [ ] Código escrito y commiteado
- [ ] Tests escritos y pasando (coverage mínimo alcanzado)
- [ ] Documentación actualizada
- [ ] Code review aprobado (si aplica)
- [ ] No hay warnings de linter
- [ ] Type checking pasa (mypy/dart analyzer)
- [ ] Manual testing realizado
- [ ] Performance validado
- [ ] Accesibilidad validada (frontend)
- [ ] Demo aprobado por stakeholder

---

**REGLA DE ORO**: No avanzar a siguiente fase hasta completar 100% la actual
