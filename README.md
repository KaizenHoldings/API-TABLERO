# BI Data Gateway API

API REST en FastAPI para encapsular consultas SQL y alimentar tableros de BI de forma segura y eficiente.

## Estructura
- `app/main.py`: Aplicación FastAPI, `GZipMiddleware` y endpoints (`/health`, `/api/v1/data/{query_name}`).
- `app/config.py`: Carga de `.env` (`pydantic-settings`) y `config/queries.yaml`.
- `app/security.py`: Validación de `X-API-Key` con `secrets.compare_digest`.
- `app/db.py`: Conexión `pyodbc` y streaming JSON por lotes.
- `config/queries.yaml`: Registro de endpoints permitidos.
- `queries/`: Archivos `.sql` puros.

## Instalación y ejecución
```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
copy .env.example .env
# Edita .env con tus credenciales y API_KEYS
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

## Uso
- Healthcheck: `GET http://localhost:8000/health`
- Consultar datos:
  `GET http://localhost:8000/api/v1/data/tabla_1`
  Header: `X-API-Key: tu-clave`
  Paginación opcional: `?limit=5000&offset=0`
