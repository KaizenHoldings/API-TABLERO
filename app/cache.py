import gzip
from functools import lru_cache

import redis


@lru_cache
def get_redis_client(redis_url: str) -> redis.Redis | None:
    if not redis_url:
        return None
    return redis.Redis.from_url(redis_url, socket_connect_timeout=2, socket_timeout=5)


def get_cached_gzip(redis_url: str, key: str) -> bytes | None:
    client = get_redis_client(redis_url)
    if not client:
        return None
    try:
        return client.get(key)
    except redis.RedisError:
        return None


def set_cached_gzip(redis_url: str, key: str, raw_json: bytes, ttl_seconds: int) -> bytes:
    compressed = gzip.compress(raw_json)
    client = get_redis_client(redis_url)
    if client and ttl_seconds > 0:
        try:
            client.setex(key, ttl_seconds, compressed)
        except redis.RedisError:
            pass
    return compressed
