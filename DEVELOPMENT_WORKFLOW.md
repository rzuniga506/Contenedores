# Workflow de Desarrollo - Evitar que "Reviente Todo"

## 🎯 Problema que Resolvemos

**Síntoma**: "Frontend envía `fecha_creacion` pero backend espera `created_at`" → TODO EXPLOTA

**Causa**: Falta de contrato entre frontend y backend

**Solución**: Contract-First Development con validación automática

---

## 🔄 Flujo de Trabajo Correcto (OBLIGATORIO)

### Paso 1: NUNCA Empezar Codificando

❌ **MAL**:
```bash
# Empezar directo en backend
cd backend
touch app/api/contenedores.py
# Escribir código...
```

✅ **BIEN**:
```bash
# Primero documentar el contrato
cd docs
# Crear especificación OpenAPI primero
```

---

## 📋 Checklist Obligatorio por Feature

### ☑️ FASE 1: DISEÑO (Sin código aún)

**1.1 Definir Modelo de Datos**
```bash
# Crear archivo de especificación
nvim docs/models/[nombre_entidad].md
```

**Contenido mínimo**:
```markdown
# Modelo: [Nombre]

## Descripción
[Para qué sirve esta entidad]

## Campos

| Campo | Tipo | Requerido | Descripción | Validaciones |
|-------|------|-----------|-------------|--------------|
| id | UUID | Sí | Identificador único | PK, auto |
| codigo | String | Sí | Código visual | Único, 2-20 chars |
| ... | ... | ... | ... | ... |

## Relaciones
- Pertenece a: [Entidad padre]
- Tiene muchos: [Entidades hijas]

## Índices
- idx_codigo (UNIQUE)
- idx_estado

## Reglas de Negocio
1. [Regla 1]
2. [Regla 2]
```

**1.2 Crear Especificación OpenAPI**
```bash
nvim docs/api/[nombre_modulo].yaml
```

**Estructura**:
```yaml
openapi: 3.1.0
info:
  title: Módulo de [Nombre]
  version: 1.0.0

paths:
  /api/v1/contenedores:
    get:
      summary: Listar contenedores
      parameters:
        - name: page
          in: query
          schema:
            type: integer
            default: 1
        - name: limit
          in: query
          schema:
            type: integer
            default: 20
      responses:
        '200':
          description: Lista exitosa
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/ContenedorListResponse'
    post:
      summary: Crear contenedor
      requestBody:
        required: true
        content:
          application/json:
            schema:
              $ref: '#/components/schemas/ContenedorCreate'
      responses:
        '201':
          description: Creado exitosamente
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/ContenedorResponse'

components:
  schemas:
    ContenedorCreate:
      type: object
      required:
        - codigo
        - tipo
        - capacidad_yardas
      properties:
        codigo:
          type: string
          minLength: 2
          maxLength: 20
          example: "CONT-001"
        tipo:
          $ref: '#/components/schemas/TipoContenedor'
        capacidad_yardas:
          type: number
          format: float
          minimum: 1
          maximum: 40
          example: 20.0
        # ... más campos

    ContenedorResponse:
      allOf:
        - $ref: '#/components/schemas/ContenedorCreate'
        - type: object
          properties:
            id:
              type: string
              format: uuid
            created_at:
              type: string
              format: date-time
            updated_at:
              type: string
              format: date-time

    ContenedorListResponse:
      type: object
      properties:
        items:
          type: array
          items:
            $ref: '#/components/schemas/ContenedorResponse'
        total:
          type: integer
        page:
          type: integer
        limit:
          type: integer
        pages:
          type: integer

    TipoContenedor:
      type: string
      enum:
        - roll_off
        - carreta
        - compactador
```

**1.3 Validar OpenAPI**
```bash
# Instalar validador
npm install -g @apidevtools/swagger-cli

# Validar spec
swagger-cli validate docs/api/[nombre_modulo].yaml

# Debe mostrar: "docs/api/[nombre_modulo].yaml is valid"
```

**1.4 Levantar Mock Server**
```bash
# Instalar Prism (mock server)
npm install -g @stoplight/prism-cli

# Levantar mock
prism mock docs/api/[nombre_modulo].yaml -p 4010

# Probar endpoints
curl http://localhost:4010/api/v1/contenedores
```

**1.5 Crear Schema de Base de Datos**
```bash
nvim docs/database/schema_[nombre_modulo].sql
```

```sql
-- Tabla: contenedores
CREATE TABLE contenedores (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    codigo VARCHAR(20) NOT NULL UNIQUE,
    tipo VARCHAR(50) NOT NULL,
    capacidad_yardas DECIMAL(5,2) NOT NULL,
    estado VARCHAR(50) NOT NULL DEFAULT 'disponible',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE,

    CONSTRAINT chk_capacidad CHECK (capacidad_yardas > 0),
    CONSTRAINT chk_tipo CHECK (tipo IN ('roll_off', 'carreta', 'compactador'))
);

-- Índices
CREATE INDEX idx_contenedores_codigo ON contenedores(codigo);
CREATE INDEX idx_contenedores_estado ON contenedores(estado);
CREATE INDEX idx_contenedores_tipo ON contenedores(tipo);
CREATE INDEX idx_contenedores_deleted_at ON contenedores(deleted_at) WHERE deleted_at IS NULL;

-- Trigger para updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_contenedores_updated_at BEFORE UPDATE ON contenedores
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
```

### ☑️ FASE 2: GENERACIÓN DE CÓDIGO BASE

**2.1 Generar Modelos Pydantic desde OpenAPI**
```bash
cd backend

# Instalar generador
pip install openapi-python-client

# Generar código
openapi-python-client generate --path ../docs/api/[nombre_modulo].yaml \
    --output-path app/generated/[nombre_modulo]

# Esto crea:
# - Modelos Pydantic
# - Enums
# - Types
```

**2.2 Generar Cliente Flutter desde OpenAPI**
```bash
cd frontend

# Instalar generador
dart pub global activate openapi_generator_cli

# Generar código
openapi-generator-cli generate \
    -i ../docs/api/[nombre_modulo].yaml \
    -g dart \
    -o lib/generated/[nombre_modulo] \
    --additional-properties=pubName=api_client

# Esto crea:
# - Modelos Dart
# - API Client
# - Serializers
```

**2.3 Verificar Compilación**
```bash
# Backend
cd backend
mypy app/generated/[nombre_modulo]

# Frontend
cd frontend
dart analyze lib/generated/[nombre_modulo]
```

### ☑️ FASE 3: IMPLEMENTACIÓN BACKEND

**3.1 Crear Modelo SQLAlchemy**
```bash
cd backend
nvim app/models/contenedor.py
```

```python
from sqlalchemy import Column, String, DateTime, Numeric, Enum
from sqlalchemy.dialects.postgresql import UUID
import enum
from app.core.database import Base
import uuid

class TipoContenedor(str, enum.Enum):
    """DEBE coincidir EXACTAMENTE con OpenAPI"""
    ROLL_OFF = "roll_off"
    CARRETA = "carreta"
    COMPACTADOR = "compactador"

class Contenedor(Base):
    __tablename__ = "contenedores"

    # IMPORTANTE: Nombres de columnas DEBEN coincidir con OpenAPI
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    codigo = Column(String(20), nullable=False, unique=True, index=True)
    tipo = Column(Enum(TipoContenedor), nullable=False, index=True)
    capacidad_yardas = Column(Numeric(5, 2), nullable=False)
    estado = Column(String(50), nullable=False, default="disponible", index=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())
    deleted_at = Column(DateTime(timezone=True), nullable=True)
```

**3.2 Crear Migración Alembic**
```bash
# Generar migración
alembic revision --autogenerate -m "add contenedores table"

# Revisar archivo generado
nvim alembic/versions/[hash]_add_contenedores_table.py

# IMPORTANTE: Comparar con docs/database/schema_[modulo].sql
# Agregar manualmente: índices, constraints, triggers que Alembic no detecta

# Aplicar migración
alembic upgrade head

# Verificar en DB
psql -d contenedores_db -c "\d contenedores"
```

**3.3 Crear Schemas Pydantic (Validación)**
```bash
nvim app/schemas/contenedor.py
```

```python
from pydantic import BaseModel, Field, field_validator
from typing import Optional
from datetime import datetime
from uuid import UUID
from enum import Enum

# COPIAR enums desde OpenAPI
class TipoContenedor(str, Enum):
    roll_off = "roll_off"
    carreta = "carreta"
    compactador = "compactador"

# Schema para creación (input)
class ContenedorCreate(BaseModel):
    """DEBE coincidir EXACTAMENTE con OpenAPI ContenedorCreate"""
    codigo: str = Field(..., min_length=2, max_length=20)
    tipo: TipoContenedor
    capacidad_yardas: float = Field(..., gt=0, le=40)

    @field_validator('codigo')
    @classmethod
    def codigo_must_be_uppercase(cls, v: str) -> str:
        return v.upper()

# Schema para actualización
class ContenedorUpdate(BaseModel):
    codigo: Optional[str] = Field(None, min_length=2, max_length=20)
    tipo: Optional[TipoContenedor] = None
    capacidad_yardas: Optional[float] = Field(None, gt=0, le=40)

# Schema para respuesta (output)
class ContenedorResponse(ContenedorCreate):
    """DEBE coincidir EXACTAMENTE con OpenAPI ContenedorResponse"""
    id: UUID
    estado: str
    created_at: datetime
    updated_at: Optional[datetime] = None

    class Config:
        from_attributes = True  # Para SQLAlchemy

# Schema para lista paginada
class ContenedorListResponse(BaseModel):
    items: list[ContenedorResponse]
    total: int
    page: int
    limit: int
    pages: int
```

**3.4 Crear Repositorio**
```bash
nvim app/repositories/contenedor_repository.py
```

```python
from sqlalchemy.orm import Session
from sqlalchemy import select, func
from app.models.contenedor import Contenedor
from typing import Optional, List
from uuid import UUID

class ContenedorRepository:
    def __init__(self, db: Session):
        self.db = db

    def create(self, contenedor: Contenedor) -> Contenedor:
        self.db.add(contenedor)
        self.db.commit()
        self.db.refresh(contenedor)
        return contenedor

    def get_by_id(self, contenedor_id: UUID) -> Optional[Contenedor]:
        return self.db.query(Contenedor).filter(
            Contenedor.id == contenedor_id,
            Contenedor.deleted_at.is_(None)
        ).first()

    def get_by_codigo(self, codigo: str) -> Optional[Contenedor]:
        return self.db.query(Contenedor).filter(
            Contenedor.codigo == codigo,
            Contenedor.deleted_at.is_(None)
        ).first()

    def list(
        self,
        skip: int = 0,
        limit: int = 20,
        tipo: Optional[str] = None
    ) -> tuple[List[Contenedor], int]:
        query = self.db.query(Contenedor).filter(
            Contenedor.deleted_at.is_(None)
        )

        if tipo:
            query = query.filter(Contenedor.tipo == tipo)

        total = query.count()
        items = query.offset(skip).limit(limit).all()

        return items, total

    def update(self, contenedor: Contenedor) -> Contenedor:
        self.db.commit()
        self.db.refresh(contenedor)
        return contenedor

    def soft_delete(self, contenedor: Contenedor) -> None:
        contenedor.deleted_at = func.now()
        self.db.commit()
```

**3.5 Crear Tests del Repositorio**
```bash
nvim tests/repositories/test_contenedor_repository.py
```

```python
import pytest
from app.repositories.contenedor_repository import ContenedorRepository
from app.models.contenedor import Contenedor, TipoContenedor
from sqlalchemy.orm import Session

@pytest.fixture
def repository(db_session: Session):
    return ContenedorRepository(db_session)

def test_create_contenedor(repository):
    contenedor = Contenedor(
        codigo="TEST-001",
        tipo=TipoContenedor.ROLL_OFF,
        capacidad_yardas=20.0
    )
    result = repository.create(contenedor)

    assert result.id is not None
    assert result.codigo == "TEST-001"
    assert result.created_at is not None

def test_get_by_codigo(repository):
    # Arrange
    contenedor = Contenedor(
        codigo="TEST-002",
        tipo=TipoContenedor.ROLL_OFF,
        capacidad_yardas=20.0
    )
    repository.create(contenedor)

    # Act
    result = repository.get_by_codigo("TEST-002")

    # Assert
    assert result is not None
    assert result.codigo == "TEST-002"

def test_list_with_pagination(repository):
    # Arrange: crear 25 contenedores
    for i in range(25):
        contenedor = Contenedor(
            codigo=f"TEST-{i:03d}",
            tipo=TipoContenedor.ROLL_OFF,
            capacidad_yardas=20.0
        )
        repository.create(contenedor)

    # Act: pedir página 1 con 10 items
    items, total = repository.list(skip=0, limit=10)

    # Assert
    assert len(items) == 10
    assert total == 25

# Ejecutar tests
# pytest tests/repositories/test_contenedor_repository.py -v
```

**3.6 Crear Servicio (Lógica de Negocio)**
```bash
nvim app/services/contenedor_service.py
```

```python
from app.repositories.contenedor_repository import ContenedorRepository
from app.schemas.contenedor import ContenedorCreate, ContenedorUpdate, ContenedorResponse
from app.models.contenedor import Contenedor
from fastapi import HTTPException, status
from uuid import UUID
import math

class ContenedorService:
    def __init__(self, repository: ContenedorRepository):
        self.repository = repository

    def create_contenedor(self, data: ContenedorCreate) -> ContenedorResponse:
        # Validar que no exista el código
        existing = self.repository.get_by_codigo(data.codigo)
        if existing:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Contenedor con código {data.codigo} ya existe"
            )

        # Crear modelo
        contenedor = Contenedor(**data.model_dump())

        # Guardar
        contenedor = self.repository.create(contenedor)

        # Retornar schema de respuesta
        return ContenedorResponse.model_validate(contenedor)

    def get_contenedor(self, contenedor_id: UUID) -> ContenedorResponse:
        contenedor = self.repository.get_by_id(contenedor_id)
        if not contenedor:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Contenedor no encontrado"
            )
        return ContenedorResponse.model_validate(contenedor)

    def list_contenedores(
        self,
        page: int = 1,
        limit: int = 20,
        tipo: Optional[str] = None
    ) -> dict:
        skip = (page - 1) * limit
        items, total = self.repository.list(skip=skip, limit=limit, tipo=tipo)

        pages = math.ceil(total / limit)

        return {
            "items": [ContenedorResponse.model_validate(c) for c in items],
            "total": total,
            "page": page,
            "limit": limit,
            "pages": pages
        }
```

**3.7 Crear API Endpoints**
```bash
nvim app/api/v1/contenedores.py
```

```python
from fastapi import APIRouter, Depends, status
from app.schemas.contenedor import (
    ContenedorCreate,
    ContenedorUpdate,
    ContenedorResponse,
    ContenedorListResponse
)
from app.services.contenedor_service import ContenedorService
from app.dependencies import get_contenedor_service
from uuid import UUID

router = APIRouter(prefix="/api/v1/contenedores", tags=["contenedores"])

@router.post(
    "",
    response_model=ContenedorResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Crear contenedor"
)
def create_contenedor(
    data: ContenedorCreate,
    service: ContenedorService = Depends(get_contenedor_service)
):
    """
    Crear un nuevo contenedor.

    - **codigo**: Código único del contenedor (2-20 caracteres)
    - **tipo**: Tipo de contenedor (roll_off, carreta, compactador)
    - **capacidad_yardas**: Capacidad en yardas cúbicas (1-40)
    """
    return service.create_contenedor(data)

@router.get(
    "",
    response_model=ContenedorListResponse,
    summary="Listar contenedores"
)
def list_contenedores(
    page: int = 1,
    limit: int = 20,
    tipo: Optional[str] = None,
    service: ContenedorService = Depends(get_contenedor_service)
):
    """Listar contenedores con paginación"""
    return service.list_contenedores(page=page, limit=limit, tipo=tipo)

@router.get(
    "/{contenedor_id}",
    response_model=ContenedorResponse,
    summary="Obtener contenedor"
)
def get_contenedor(
    contenedor_id: UUID,
    service: ContenedorService = Depends(get_contenedor_service)
):
    """Obtener detalles de un contenedor específico"""
    return service.get_contenedor(contenedor_id)
```

**3.8 Probar Manualmente**
```bash
# Levantar servidor
uvicorn app.main:app --reload

# Abrir Swagger UI
open http://localhost:8000/docs

# VALIDAR:
# 1. Que todos los endpoints aparezcan
# 2. Que los schemas coincidan con OpenAPI
# 3. Probar cada endpoint desde Swagger
# 4. Revisar respuestas
```

### ☑️ FASE 4: TESTS DE INTEGRACIÓN BACKEND

```bash
nvim tests/api/test_contenedores.py
```

```python
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_create_contenedor_success():
    response = client.post(
        "/api/v1/contenedores",
        json={
            "codigo": "CONT-001",
            "tipo": "roll_off",
            "capacidad_yardas": 20.0
        }
    )

    assert response.status_code == 201
    data = response.json()
    assert data["codigo"] == "CONT-001"
    assert "id" in data
    assert "created_at" in data

def test_create_contenedor_duplicate_codigo():
    # Primer contenedor
    client.post(
        "/api/v1/contenedores",
        json={
            "codigo": "CONT-002",
            "tipo": "roll_off",
            "capacidad_yardas": 20.0
        }
    )

    # Intentar duplicado
    response = client.post(
        "/api/v1/contenedores",
        json={
            "codigo": "CONT-002",  # mismo código
            "tipo": "carreta",
            "capacidad_yardas": 15.0
        }
    )

    assert response.status_code == 400
    assert "ya existe" in response.json()["detail"]

def test_list_contenedores_pagination():
    response = client.get("/api/v1/contenedores?page=1&limit=10")

    assert response.status_code == 200
    data = response.json()
    assert "items" in data
    assert "total" in data
    assert "page" in data
    assert "limit" in data
    assert "pages" in data

# Ejecutar
# pytest tests/api/test_contenedores.py -v --cov
```

### ☑️ FASE 5: IMPLEMENTACIÓN FRONTEND

**5.1 Crear Modelos Freezed**
```bash
cd frontend
nvim lib/models/contenedor.dart
```

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'contenedor.freezed.dart';
part 'contenedor.g.dart';

// IMPORTANTE: Nombres y tipos DEBEN coincidir con OpenAPI

enum TipoContenedor {
  @JsonValue('roll_off')
  rollOff,
  @JsonValue('carreta')
  carreta,
  @JsonValue('compactador')
  compactador,
}

@freezed
class ContenedorCreate with _$ContenedorCreate {
  const factory ContenedorCreate({
    required String codigo,
    required TipoContenedor tipo,
    @JsonKey(name: 'capacidad_yardas') required double capacidadYardas,
  }) = _ContenedorCreate;

  factory ContenedorCreate.fromJson(Map<String, dynamic> json) =>
      _$ContenedorCreateFromJson(json);
}

@freezed
class ContenedorResponse with _$ContenedorResponse {
  const factory ContenedorResponse({
    required String id,
    required String codigo,
    required TipoContenedor tipo,
    @JsonKey(name: 'capacidad_yardas') required double capacidadYardas,
    required String estado,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _ContenedorResponse;

  factory ContenedorResponse.fromJson(Map<String, dynamic> json) =>
      _$ContenedorResponseFromJson(json);
}

@freezed
class ContenedorListResponse with _$ContenedorListResponse {
  const factory ContenedorListResponse({
    required List<ContenedorResponse> items,
    required int total,
    required int page,
    required int limit,
    required int pages,
  }) = _ContenedorListResponse;

  factory ContenedorListResponse.fromJson(Map<String, dynamic> json) =>
      _$ContenedorListResponseFromJson(json);
}

// Generar código
// dart run build_runner build --delete-conflicting-outputs
```

**5.2 Crear Servicio API**
```bash
nvim lib/services/contenedor_service.dart
```

```dart
import 'package:dio/dio.dart';
import '../models/contenedor.dart';

class ContenedorService {
  final Dio _dio;
  final String baseUrl;

  ContenedorService(this._dio, {required this.baseUrl});

  Future<ContenedorResponse> create(ContenedorCreate data) async {
    try {
      final response = await _dio.post(
        '$baseUrl/api/v1/contenedores',
        data: data.toJson(),
      );
      return ContenedorResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ContenedorListResponse> list({
    int page = 1,
    int limit = 20,
    TipoContenedor? tipo,
  }) async {
    try {
      final response = await _dio.get(
        '$baseUrl/api/v1/contenedores',
        queryParameters: {
          'page': page,
          'limit': limit,
          if (tipo != null) 'tipo': tipo.name,
        },
      );
      return ContenedorListResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ContenedorResponse> getById(String id) async {
    try {
      final response = await _dio.get('$baseUrl/api/v1/contenedores/$id');
      return ContenedorResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map && data.containsKey('detail')) {
        return Exception(data['detail']);
      }
    }
    return Exception('Error de conexión');
  }
}
```

**5.3 Crear Provider (Riverpod)**
```bash
nvim lib/providers/contenedor_provider.dart
```

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/contenedor_service.dart';
import '../models/contenedor.dart';

// Provider del servicio
final contenedorServiceProvider = Provider<ContenedorService>((ref) {
  // Obtener dio del provider
  final dio = ref.watch(dioProvider);
  return ContenedorService(dio, baseUrl: 'http://localhost:8000');
});

// Provider de lista de contenedores
final contenedorListProvider = FutureProvider.autoDispose
    .family<ContenedorListResponse, ContenedorListParams>((ref, params) async {
  final service = ref.watch(contenedorServiceProvider);
  return service.list(
    page: params.page,
    limit: params.limit,
    tipo: params.tipo,
  );
});

class ContenedorListParams {
  final int page;
  final int limit;
  final TipoContenedor? tipo;

  ContenedorListParams({
    this.page = 1,
    this.limit = 20,
    this.tipo,
  });
}

// Provider de detalle de contenedor
final contenedorDetailProvider =
    FutureProvider.autoDispose.family<ContenedorResponse, String>((ref, id) async {
  final service = ref.watch(contenedorServiceProvider);
  return service.getById(id);
});

// Provider para crear contenedor (StateNotifier)
final createContenedorProvider =
    StateNotifierProvider<CreateContenedorNotifier, AsyncValue<ContenedorResponse?>>(
  (ref) => CreateContenedorNotifier(ref.watch(contenedorServiceProvider)),
);

class CreateContenedorNotifier extends StateNotifier<AsyncValue<ContenedorResponse?>> {
  final ContenedorService _service;

  CreateContenedorNotifier(this._service) : super(const AsyncValue.data(null));

  Future<void> create(ContenedorCreate data) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _service.create(data));
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}
```

**5.4 Crear UI**
```bash
nvim lib/screens/contenedores/contenedor_list_screen.dart
```

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/contenedor_provider.dart';

class ContenedorListScreen extends ConsumerStatefulWidget {
  const ContenedorListScreen({super.key});

  @override
  ConsumerState<ContenedorListScreen> createState() => _ContenedorListScreenState();
}

class _ContenedorListScreenState extends ConsumerState<ContenedorListScreen> {
  int _currentPage = 1;

  @override
  Widget build(BuildContext context) {
    final contenedoresAsync = ref.watch(
      contenedorListProvider(ContenedorListParams(page: _currentPage)),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contenedores'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.pushNamed(context, '/contenedores/create'),
          ),
        ],
      ),
      body: contenedoresAsync.when(
        data: (data) => Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: data.items.length,
                itemBuilder: (context, index) {
                  final contenedor = data.items[index];
                  return ListTile(
                    title: Text(contenedor.codigo),
                    subtitle: Text(
                      '${contenedor.tipo.name} - ${contenedor.capacidadYardas} yardas',
                    ),
                    trailing: Chip(
                      label: Text(contenedor.estado),
                      backgroundColor: _getEstadoColor(contenedor.estado),
                    ),
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/contenedores/${contenedor.id}',
                    ),
                  );
                },
              ),
            ),
            // Paginación
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: _currentPage > 1
                      ? () => setState(() => _currentPage--)
                      : null,
                ),
                Text('Página $_currentPage de ${data.pages}'),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: _currentPage < data.pages
                      ? () => setState(() => _currentPage++)
                      : null,
                ),
              ],
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'disponible':
        return Colors.green.shade100;
      case 'en_uso':
        return Colors.blue.shade100;
      case 'en_mantenimiento':
        return Colors.orange.shade100;
      default:
        return Colors.grey.shade100;
    }
  }
}
```

### ☑️ FASE 6: TESTS END-TO-END

**6.1 Test de Integración Flutter**
```bash
nvim integration_test/contenedor_flow_test.dart
```

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:my_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Contenedor Flow E2E', () {
    testWidgets('Crear, listar y ver detalle de contenedor', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // 1. Navegar a lista de contenedores
      expect(find.text('Contenedores'), findsOneWidget);

      // 2. Click en botón crear
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      // 3. Llenar formulario
      await tester.enterText(find.byKey(const Key('codigo_field')), 'TEST-E2E-001');
      await tester.tap(find.byKey(const Key('tipo_dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Roll-Off').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('capacidad_field')), '20');

      // 4. Guardar
      await tester.tap(find.byKey(const Key('submit_button')));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // 5. Verificar que aparece en lista
      expect(find.text('TEST-E2E-001'), findsOneWidget);

      // 6. Click en contenedor para ver detalle
      await tester.tap(find.text('TEST-E2E-001'));
      await tester.pumpAndSettle();

      // 7. Verificar datos en detalle
      expect(find.text('Roll-Off'), findsOneWidget);
      expect(find.text('20.0 yardas'), findsOneWidget);
    });
  });
}

// Ejecutar:
// flutter test integration_test/contenedor_flow_test.dart
```

---

## ✅ Checklist de Validación por Fase

### Antes de Implementar
- [ ] OpenAPI spec validada con `swagger-cli validate`
- [ ] Mock server levantado y probado
- [ ] Schemas de DB revisados
- [ ] Modelos generados en ambos lados
- [ ] Código generado compila sin errores

### Backend Completo
- [ ] Migración aplicada exitosamente
- [ ] Tests unitarios > 80% coverage
- [ ] Tests de integración pasando
- [ ] Swagger UI funciona y coincide con spec
- [ ] No hay warnings de mypy
- [ ] Postman collection funciona

### Frontend Completo
- [ ] Modelos freezed generados
- [ ] Tests de servicio pasando
- [ ] Tests de providers pasando
- [ ] UI responsiva (mobile, tablet, desktop)
- [ ] No hay warnings de analyzer
- [ ] Tests E2E pasando

### Fase Completa
- [ ] Demo realizado con stakeholder
- [ ] Performance validado
- [ ] Documentación actualizada
- [ ] Code review aprobado
- [ ] Merge a develop

---

## 🚨 Señales de Alerta (STOP!)

Si ves esto, DETENTE:
- ❌ "Error 422: Unprocessable Entity" → Schema mismatch
- ❌ "KeyError: 'campo_x'" → Campo no existe en respuesta
- ❌ "Type 'X' is not assignable to type 'Y'" → Tipo incorrecto
- ❌ Tests fallando → No avanzar hasta arreglar
- ❌ Swagger UI no muestra endpoint → Ruta mal definida

**Solución**: Volver al contrato OpenAPI y sincronizar

---

## 📚 Comandos Útiles

```bash
# Validar OpenAPI
swagger-cli validate docs/api/[modulo].yaml

# Mock server
prism mock docs/api/[modulo].yaml -p 4010

# Backend: generar código
openapi-python-client generate --path docs/api/[modulo].yaml

# Frontend: generar código
openapi-generator-cli generate -i docs/api/[modulo].yaml -g dart

# Backend: tests con coverage
pytest --cov=app --cov-report=html

# Frontend: tests
flutter test --coverage

# Frontend: análisis estático
dart analyze

# Backend: type checking
mypy app/

# Backend: migración
alembic revision --autogenerate -m "mensaje"
alembic upgrade head

# Frontend: generar freezed/json
dart run build_runner build --delete-conflicting-outputs
```

---

## 🎓 Resumen: Por Qué Este Flujo Funciona

1. **Contrato primero** → Ambos lados saben qué esperar
2. **Validación automática** → Detecta errores antes de codificar
3. **Generación de código** → Elimina errores de tipeo
4. **Tests desde el inicio** → Detecta regresiones temprano
5. **Validación continua** → No avanzar hasta confirmar

**Resultado**: Frontend y backend siempre sincronizados 🎯
