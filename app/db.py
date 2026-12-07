import json
from datetime import date, datetime
from decimal import Decimal
from typing import Iterator

import pyodbc

from app.config import Settings


def _json_default(obj):
    if isinstance(obj, (datetime, date)):
        return obj.isoformat()
    if isinstance(obj, Decimal):
        return float(obj)
    return str(obj)


def stream_query_json(
    settings: Settings,
    sql_text: str,
    limit: int | None = None,
    offset: int = 0,
    fetch_size: int = 1000,
) -> Iterator[bytes]:
    """Ejecuta el SQL y emite un array JSON en streaming para no saturar la memoria."""
    conn = pyodbc.connect(settings.connection_string, timeout=30)
    cursor = conn.cursor()
    try:
        cursor.execute(sql_text)
        columns = [col[0] for col in cursor.description]

        # Saltar filas si se especificó offset
        skipped = 0
        while skipped < offset:
            to_skip = min(fetch_size, offset - skipped)
            rows = cursor.fetchmany(to_skip)
            if not rows:
                break
            skipped += len(rows)

        yield b"["
        first = True
        emitted = 0

        while True:
            if limit is not None and emitted >= limit:
                break

            batch_size = fetch_size if limit is None else min(fetch_size, limit - emitted)
            rows = cursor.fetchmany(batch_size)
            if not rows:
                break

            for row in rows:
                record = dict(zip(columns, row))
                chunk = json.dumps(record, default=_json_default, ensure_ascii=False).encode("utf-8")
                yield (b"" if first else b",") + chunk
                first = False
                emitted += 1

        yield b"]"
    finally:
        cursor.close()
        conn.close()
