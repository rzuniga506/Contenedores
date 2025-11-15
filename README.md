# Sistema de Administración de Contenedores Roll-Off

Sistema integral de gestión de contenedores para empresa de recolección de basura, con tracking completo del inventario, mantenimiento, ubicaciones, operaciones comerciales y análisis de rentabilidad.

## 📋 Tabla de Contenidos

- [Características Principales](#características-principales)
- [Stack Tecnológico](#stack-tecnológico)
- [Documentación](#documentación)
- [Metodología de Desarrollo](#metodología-de-desarrollo)
- [Estructura del Proyecto](#estructura-del-proyecto)
- [Inicio Rápido](#inicio-rápido)
- [Roadmap](#roadmap)
- [Contribuir](#contribuir)

---

## 🎯 Características Principales

### ✅ Fase 1: Gestión de Contenedores (En Desarrollo)
- Inventario completo de contenedores (roll-off, carretas, compactadores)
- Tracking de origen (comprado vs fabricado en taller)
- Cálculo automático de depreciación y valor actual
- Gestión de estados operativos
- Galería de fotos por contenedor
- Historial completo de cambios
- Soft delete para auditoría

### 🔜 Próximas Fases (Roadmap Completo)
- **Fase 2**: Sistema de estados y transiciones (máquina de estados)
- **Fase 3**: Ubicaciones e integración con sistema Romana
- **Fase 4**: Mantenimiento preventivo y correctivo (CMMS)
- **Fase 5**: Alertas y notificaciones multi-canal
- **Fase 6**: Gestión comercial (contratos y carreras)
- **Fase 7**: Reportes y Business Intelligence
- **Fase 8**: App móvil para conductores
- **Fase 9**: Seguridad y productización
- **Fase 10**: IoT y features avanzadas

---

## 🛠️ Stack Tecnológico

### Backend
- **Framework**: FastAPI (Python 3.11+)
- **Base de Datos**: PostgreSQL 15+
- **ORM**: SQLAlchemy
- **Migraciones**: Alembic
- **Validación**: Pydantic v2
- **Queue/Cache**: Redis + Celery
- **Testing**: Pytest + Coverage

### Frontend
- **Framework**: Flutter (Web + Mobile responsivo)
- **State Management**: Riverpod
- **HTTP Client**: Dio
- **Modelos**: Freezed + json_serializable
- **Gráficos**: FL Chart
- **Testing**: Flutter Test + Integration Test

### DevOps & Herramientas
- **Containerización**: Docker + Docker Compose
- **CI/CD**: GitHub Actions
- **API Docs**: OpenAPI 3.1 + Swagger UI
- **Linting**: Pylint, Black, Flake8 (backend) / Dart Analyzer (frontend)
- **Type Checking**: mypy (backend)
- **Monitoring**: Sentry + Prometheus (fase 9)

---

## 📚 Documentación

### Documentos Principales

1. **[PLAN_MAESTRO.md](./PLAN_MAESTRO.md)** ⭐
   - Roadmap completo por fases
   - Estimaciones de tiempo
   - Métricas de éxito
   - Definition of Done

2. **[DEVELOPMENT_WORKFLOW.md](./DEVELOPMENT_WORKFLOW.md)** ⭐
   - Flujo de trabajo correcto (API-First)
   - Cómo evitar errores frontend-backend
   - Checklist obligatorio por feature
   - Comandos útiles

### Documentación Técnica

#### API
- [`docs/api/contenedores.yaml`](./docs/api/contenedores.yaml) - Especificación OpenAPI del módulo de contenedores

#### Modelos de Datos
- [`docs/models/contenedor.md`](./docs/models/contenedor.md) - Documentación completa del modelo Contenedor

#### Base de Datos
- [`docs/database/schema_contenedores.sql`](./docs/database/schema_contenedores.sql) - DDL inicial de PostgreSQL

---

## 🔄 Metodología de Desarrollo

Este proyecto sigue **API-First + Contract-Driven Development** para evitar desincronización entre frontend y backend.

### Principios Fundamentales

```
1. DISEÑO PRIMERO → Código después
2. OpenAPI es la fuente de verdad
3. Backend implementa según contrato
4. Frontend consume según contrato
5. Tests en cada capa
6. No avanzar hasta validar 100%
```

### Flujo de Trabajo por Feature

```mermaid
graph TD
    A[Definir Modelo de Datos] --> B[Crear OpenAPI Spec]
    B --> C[Validar con swagger-cli]
    C --> D[Mock Server]
    D --> E[Generar código backend/frontend]
    E --> F[Implementar Backend]
    F --> G[Tests Backend]
    G --> H[Implementar Frontend]
    H --> I[Tests Frontend]
    I --> J[Tests E2E]
    J --> K[Demo y Sign-off]
```

Ver [DEVELOPMENT_WORKFLOW.md](./DEVELOPMENT_WORKFLOW.md) para detalles completos.

---

## 📁 Estructura del Proyecto

```
contenedores/
├── README.md                      # Este archivo
├── PLAN_MAESTRO.md                # Roadmap completo por fases
├── DEVELOPMENT_WORKFLOW.md        # Guía de desarrollo
│
├── docs/                          # Documentación técnica
│   ├── api/                       # Especificaciones OpenAPI
│   │   └── contenedores.yaml
│   ├── database/                  # Schemas SQL
│   │   └── schema_contenedores.sql
│   ├── models/                    # Documentación de modelos
│   │   └── contenedor.md
│   └── workflows/                 # Diagramas y flujos
│
├── backend/                       # API Backend (Python/FastAPI)
│   ├── app/
│   │   ├── api/                   # Endpoints REST
│   │   │   └── v1/
│   │   │       └── contenedores.py
│   │   ├── models/                # SQLAlchemy models
│   │   │   └── contenedor.py
│   │   ├── schemas/               # Pydantic schemas
│   │   │   └── contenedor.py
│   │   ├── services/              # Lógica de negocio
│   │   │   └── contenedor_service.py
│   │   ├── repositories/          # Acceso a datos
│   │   │   └── contenedor_repository.py
│   │   ├── core/                  # Config, seguridad
│   │   │   ├── config.py
│   │   │   ├── database.py
│   │   │   └── security.py
│   │   └── main.py                # Entry point
│   ├── tests/                     # Tests (pytest)
│   │   ├── api/
│   │   ├── services/
│   │   └── repositories/
│   ├── alembic/                   # Migraciones DB
│   ├── requirements.txt
│   ├── Dockerfile
│   └── pytest.ini
│
├── frontend/                      # App Flutter
│   ├── lib/
│   │   ├── main.dart
│   │   ├── models/                # Freezed models
│   │   │   └── contenedor.dart
│   │   ├── services/              # API clients
│   │   │   └── contenedor_service.dart
│   │   ├── providers/             # Riverpod providers
│   │   │   └── contenedor_provider.dart
│   │   ├── screens/               # Pantallas
│   │   │   └── contenedores/
│   │   ├── widgets/               # Componentes
│   │   └── core/                  # Config, themes
│   ├── test/                      # Unit tests
│   ├── integration_test/          # E2E tests
│   ├── pubspec.yaml
│   └── Dockerfile
│
├── docker-compose.yml             # Stack completo local
└── .github/
    └── workflows/                 # CI/CD
        ├── backend-ci.yml
        └── frontend-ci.yml
```

---

## 🚀 Inicio Rápido

### Prerrequisitos

- Docker & Docker Compose
- Git
- Node.js (para herramientas de validación OpenAPI)
- Python 3.11+ (opcional, si no usas Docker)
- Flutter 3.x (opcional, si no usas Docker)

### Instalación

1. **Clonar repositorio**
   ```bash
   git clone <repo-url>
   cd Contenedores
   ```

2. **Instalar herramientas de validación**
   ```bash
   npm install -g @apidevtools/swagger-cli @stoplight/prism-cli
   ```

3. **Validar especificación OpenAPI**
   ```bash
   swagger-cli validate docs/api/contenedores.yaml
   ```

4. **Levantar mock server (opcional - para testing de frontend antes de backend)**
   ```bash
   prism mock docs/api/contenedores.yaml -p 4010
   ```

5. **Levantar stack completo con Docker**
   ```bash
   docker-compose up -d
   ```

   Esto levanta:
   - Backend (FastAPI): http://localhost:8000
   - Frontend (Flutter Web): http://localhost:3000
   - PostgreSQL: localhost:5432
   - Redis: localhost:6379
   - Swagger UI: http://localhost:8000/docs

6. **Aplicar migraciones de BD**
   ```bash
   docker-compose exec backend alembic upgrade head
   ```

7. **Acceder a la aplicación**
   - Frontend: http://localhost:3000
   - API Docs: http://localhost:8000/docs
   - API: http://localhost:8000/api/v1

### Desarrollo Local (sin Docker)

#### Backend
```bash
cd backend

# Crear entorno virtual
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate

# Instalar dependencias
pip install -r requirements.txt

# Configurar variables de entorno
cp .env.example .env
# Editar .env con tus credenciales

# Aplicar migraciones
alembic upgrade head

# Levantar servidor
uvicorn app.main:app --reload --port 8000
```

#### Frontend
```bash
cd frontend

# Instalar dependencias
flutter pub get

# Generar código (freezed, json_serializable)
dart run build_runner build --delete-conflicting-outputs

# Levantar app web
flutter run -d chrome
```

---

## 📊 Roadmap

### ✅ Fase 0: Fundación (Completada)
- [x] Estructura de proyecto
- [x] Documentación de arquitectura
- [x] Plan maestro por fases
- [x] Workflow de desarrollo
- [x] Especificación OpenAPI inicial

### 🔄 Fase 1: Gestión de Contenedores (En Progreso)
- [ ] Backend: Modelo + API + Tests
- [ ] Frontend: UI + Providers + Tests
- [ ] Tests E2E completos
- [ ] Demo con stakeholders

### 🔜 Próximas Fases
Ver [PLAN_MAESTRO.md](./PLAN_MAESTRO.md#roadmap) para el roadmap completo detallado.

---

## 🧪 Testing

### Backend
```bash
# Tests unitarios + integración
pytest

# Con coverage
pytest --cov=app --cov-report=html

# Solo tests específicos
pytest tests/api/test_contenedores.py -v

# Type checking
mypy app/
```

### Frontend
```bash
# Tests unitarios
flutter test

# Con coverage
flutter test --coverage

# Tests de integración
flutter test integration_test/

# Análisis estático
dart analyze
```

---

## 🤝 Contribuir

### Flujo de Trabajo Git

1. Crear feature branch desde `develop`
   ```bash
   git checkout develop
   git pull origin develop
   git checkout -b feature/nombre-feature
   ```

2. Desarrollar siguiendo el [DEVELOPMENT_WORKFLOW.md](./DEVELOPMENT_WORKFLOW.md)

3. Tests deben pasar al 100%
   ```bash
   # Backend
   pytest --cov=app --cov-report=term-missing
   mypy app/

   # Frontend
   flutter test
   dart analyze
   ```

4. Commit siguiendo convenciones
   ```bash
   git commit -m "feat(contenedores): agregar validación de código único"
   ```

   Convenciones de commits:
   - `feat`: Nueva funcionalidad
   - `fix`: Corrección de bug
   - `docs`: Cambios en documentación
   - `refactor`: Refactorización de código
   - `test`: Agregar o modificar tests
   - `chore`: Tareas de mantenimiento

5. Push y crear Pull Request
   ```bash
   git push origin feature/nombre-feature
   ```

### Checklist de Pull Request

- [ ] Código sigue convenciones de estilo
- [ ] Tests unitarios agregados/actualizados
- [ ] Tests de integración agregados/actualizados
- [ ] Coverage >= 80%
- [ ] Documentación actualizada
- [ ] OpenAPI spec actualizada (si aplica)
- [ ] No hay warnings de linter/analyzer
- [ ] Revisado personalmente el diff completo

---

## 📖 Recursos Adicionales

### Documentación Externa
- [FastAPI Docs](https://fastapi.tiangolo.com/)
- [Flutter Docs](https://docs.flutter.dev/)
- [OpenAPI Specification](https://spec.openapis.org/oas/latest.html)
- [PostgreSQL Docs](https://www.postgresql.org/docs/)

### Referencias de Sistemas Similares
- Dispatcher.com (Roll-off management)
- Hauler Hero (Waste hauling)
- Limble CMMS (Asset maintenance)

---

## 📝 Licencia

[Especificar licencia aquí]

---

## 👥 Equipo

- **Product Owner**: [Nombre]
- **Tech Lead**: [Nombre]
- **Backend Dev**: [Nombre]
- **Frontend Dev**: [Nombre]
- **QA**: [Nombre]

---

## 📞 Contacto

- Email: dev@empresa.com
- Slack: #proyecto-contenedores
- Jira: [Link al proyecto]

---

## 🎓 Aprendizajes Clave

Este proyecto implementa las siguientes mejores prácticas:

1. **API-First Design**: Contrato antes que código
2. **Contract-Driven Development**: Frontend y backend sincronizados
3. **Test-Driven Development**: Tests en todas las capas
4. **Clean Architecture**: Separación de responsabilidades
5. **SOLID Principles**: Código mantenible y extensible
6. **Documentación como código**: Docs versionadas junto al código
7. **Continuous Integration**: Validación automática en cada commit
8. **Type Safety**: Type hints en Python, strong typing en Dart

---

**⚠️ REGLA DE ORO**: No avanzar a siguiente fase hasta completar 100% la actual

Ver [PLAN_MAESTRO.md](./PLAN_MAESTRO.md) para el plan detallado.
