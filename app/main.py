from pathlib import Path

from fastapi import Depends, FastAPI, HTTPException, Query, Response, status
from fastapi.middleware.gzip import GZipMiddleware
from fastapi.responses import StreamingResponse

from app.cache import get_cached_gzip, set_cached_gzip
from app.config import Settings, get_settings, load_queries_registry
from app.db import stream_query_json
from app.security import verify_api_key

app = FastAPI(
    title="BI Data Gateway API",
    version="1.0.0",
    description="API segura para encapsular consultas SQL hacia tableros de BI.",
)

app.add_middleware(GZipMiddleware, minimum_size=1000)


@app.get("/")
def root():
    return {"status": "ok"}

@app.get("/health", tags=["Health"])
def health_check():
    return {"status": "ok"}


@app.get(
    "/api/v1/data/{query_name}",
    tags=["BI Data"],
    dependencies=[Depends(verify_api_key)],
)
def get_query_data(
    query_name: str,
    limit: int | None = Query(default=None, ge=1, le=500000, description="Máximo de filas a devolver"),
    offset: int = Query(default=0, ge=0, description="Filas a omitir"),
    settings: Settings = Depends(get_settings),
):
    registry = load_queries_registry(settings.queries_config_path)

    if query_name not in registry:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Query '{query_name}' no registrado.",
        )

    sql_path = Path(registry[query_name].file)
    if not sql_path.exists():
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Archivo SQL no encontrado: {sql_path}",
        )

    sql_text = sql_path.read_text(encoding="utf-8").strip()
    if not sql_text:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"El archivo SQL '{sql_path}' está vacío.",
        )

    if settings.redis_url:
        cache_key = f"bi_cache:{query_name}:{limit}:{offset}"
        cached = get_cached_gzip(settings.redis_url, cache_key)
        if cached is not None:
            return Response(
                content=cached,
                media_type="application/json",
                headers={"Content-Encoding": "gzip", "X-Cache": "HIT"},
            )

        raw_json = b"".join(
            stream_query_json(settings=settings, sql_text=sql_text, limit=limit, offset=offset)
        )
        compressed = set_cached_gzip(
            settings.redis_url, cache_key, raw_json, settings.cache_ttl_seconds
        )
        return Response(
            content=compressed,
            media_type="application/json",
            headers={"Content-Encoding": "gzip", "X-Cache": "MISS"},
        )

    return StreamingResponse(
        stream_query_json(settings=settings, sql_text=sql_text, limit=limit, offset=offset),
        media_type="application/json",
    )
