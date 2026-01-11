# API中间件，包括认证、限流、日志等
# API中间件，支持认证、限流、日志
from fastapi import Request
import time


async def logging_middleware(request: Request, call_next):
    """请求日志中间件"""
    start_time = time.time()

    response = await call_next(request)

    process_time = time.time() - start_time
    print(
        f"{request.method} {request.url.path} - {response.status_code} - {process_time:.3f}s"
    )

    return response
