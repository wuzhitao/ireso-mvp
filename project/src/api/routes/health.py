# 健康检查端点，监控系统运行状态
# 健康检查API，满足开发进度中的"健康检查与监控端点"
from fastapi import APIRouter, Depends
from monitoring.health_check import HealthChecker

router = APIRouter(prefix="/health", tags=["health"])


@router.get("/")
async def health_check():
    """系统健康检查"""
    checker = HealthChecker()
    return await checker.check_all()


@router.get("/readiness")
async def readiness():
    """就绪检查"""
    return {"status": "ready"}


@router.get("/liveness")
async def liveness():
    """存活检查"""
    return {"status": "alive"}
