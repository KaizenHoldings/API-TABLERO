from functools import lru_cache
from pathlib import Path
from typing import Dict

import yaml
from pydantic import BaseModel
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    app_env: str = "production"
    app_host: str = "0.0.0.0"
    app_port: int = 8000

    api_keys: str = "ab7176b9ab54406800f8300a88829ad0d68599ac888eb3e0baeb1f4c100a7463"

    db_driver: str = "ODBC Driver 18 for SQL Server"
    db_server: str = "192.168.1.253"
    db_port: int = 1433
    db_name: str = "INVECA_A"
    db_user: str = "BI_SRV"
    db_password: str = "$Bi2026kh*"
    db_trust_cert: str = "yes"

    queries_config_path: str = "config/queries.yaml"

    redis_url: str = ""
    cache_ttl_seconds: int = 3600

    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    @property
    def api_keys_list(self) -> list[str]:
        return [k.strip() for k in self.api_keys.split(",") if k.strip()]

    @property
    def connection_string(self) -> str:
        return (
            f"DRIVER={{{self.db_driver}}};"
            f"SERVER={self.db_server},{self.db_port};"
            f"DATABASE={self.db_name};"
            f"UID={self.db_user};"
            f"PWD={self.db_password};"
            f"TrustServerCertificate={self.db_trust_cert};"
        )


class QueryEntry(BaseModel):
    file: Path
    description: str = ""


@lru_cache
def get_settings() -> Settings:
    return Settings()


def load_queries_registry(config_path: str | Path) -> Dict[str, QueryEntry]:
    path = Path(config_path)
    if not path.exists():
        raise FileNotFoundError(f"No se encontró el archivo de configuración: {path}")

    with path.open("r", encoding="utf-8") as f:
        data = yaml.safe_load(f) or {}

    raw_queries = data.get("queries", {})
    return {name: QueryEntry(**cfg) for name, cfg in raw_queries.items()}
