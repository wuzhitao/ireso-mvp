# FastAPI应用入口，启动Web服务
"""
源网荷储组合优化系统 - 主应用入口
启动命令：uvicorn main:app --host 0.0.0.0 --port 8000 --reload
"""
from api.middleware import logging_middleware
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

# 创建FastAPI应用
app = FastAPI(
    title="源网荷储组合优化系统",
    description="基于预测和优化的源网荷储协调控制系统",
    version="1.0.0",
)

# 添加中间件
app.middleware("http")(logging_middleware)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 导入路由
from api.routes import data, forecasting, health, monitoring, optimization

# 注册路由
app.include_router(forecasting.router, prefix="/api/v1")
app.include_router(optimization.router, prefix="/api/v1")
app.include_router(data.router, prefix="/api/v1")
app.include_router(health.router)
app.include_router(monitoring.router)


@app.get("/")
async def root():
    """根端点，返回系统信息"""
    return {
        "system": "源网荷储组合优化系统",
        "version": "1.0.0",
        "status": "running",
        "modules": ["forecasting", "optimization", "data", "monitoring"],
    }


if __name__ == "__main__":
    import uvicorn

    uvicorn.run(app, host="0.0.0.0", port=8000)
