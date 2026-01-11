# 主配置文件，加载环境配置
"""
源网荷储组合优化系统 - 配置文件模板
将此文件复制为 config.py 并根据环境修改配置
"""

import os
from pathlib import Path
from typing import Any, Dict, List, Optional

from pydantic import BaseModel, Field
from pydantic_settings import BaseSettings

# 项目根目录
BASE_DIR = Path(__file__).resolve().parent


class Settings(BaseSettings):
    """
    应用配置类
    使用环境变量覆盖配置，优先级：环境变量 > .env文件 > 默认值
    """

    # ==================== 基础配置 ====================
    APP_NAME: str = "源网荷储组合优化系统"
    APP_VERSION: str = "1.0.0"
    DEBUG: bool = False
    ENVIRONMENT: str = "development"  # development, testing, production

    # ==================== 服务器配置 ====================
    HOST: str = "0.0.0.0"
    PORT: int = 8000
    WORKERS: int = 4
    RELOAD: bool = True

    # ==================== 数据库配置 ====================
    # PostgreSQL 配置
    DATABASE_URL: str = Field(
        default="postgresql://user:password@localhost:5432/wnhc_optimization",
        env="DATABASE_URL",
    )

    # Redis 配置
    REDIS_HOST: str = "localhost"
    REDIS_PORT: int = 6379
    REDIS_DB: int = 0
    REDIS_PASSWORD: Optional[str] = None

    # ==================== 消息队列配置 ====================
    # Kafka 配置
    KAFKA_BOOTSTRAP_SERVERS: List[str] = ["localhost:9092"]
    KAFKA_FORECAST_TOPIC: str = "forecast_results"
    KAFKA_OPTIMIZATION_TOPIC: str = "optimization_results"

    # ==================== 日志配置 ====================
    LOG_LEVEL: str = "INFO"  # DEBUG, INFO, WARNING, ERROR, CRITICAL
    LOG_FILE: str = "logs/app.log"
    LOG_FORMAT: str = "%(asctime)s - %(name)s - %(levelname)s - %(message)s"

    # ==================== 预测模块配置 ====================
    # 数据源配置
    DATA_SOURCES: Dict[str, Dict[str, Any]] = {
        "load": {
            "type": "database",  # database, csv, api
            "table": "load_data",
            "columns": ["timestamp", "load_value", "temperature", "humidity"],
        },
        "pv": {
            "type": "database",
            "table": "pv_data",
            "columns": ["timestamp", "pv_power", "irradiance", "temperature"],
        },
        "price": {
            "type": "api",
            "endpoint": "https://api.market.com/prices",
            "api_key": "",
        },
    }

    # 预测参数
    FORECAST_HORIZON: int = 24  # 预测步长（小时）
    ROLLING_INTERVAL: int = 15  # 滚动预测间隔（分钟）
    DAYAHEAD_TIME: str = "14:00"  # 日前预测触发时间

    # 模型配置
    MODELS_CONFIG: Dict[str, Dict[str, Any]] = {
        "load": {
            "primary_models": ["xgboost", "svr", "random_forest"],
            "backup_model": "arima",
            "fusion_strategy": "dynamic_weight",
            "training_days": 90,
        },
        "pv": {
            "primary_models": ["random_forest", "gbrt", "xgboost"],
            "backup_model": "linear_regression",
            "fusion_strategy": "voting",
            "training_days": 60,
        },
        "price": {
            "primary_models": ["xgboost", "moving_average", "random_forest"],
            "backup_model": "linear_regression",
            "fusion_strategy": "weighted_average",
            "training_days": 30,
        },
    }

    # ==================== 优化模块配置 ====================
    OPTIMIZATION_CONFIG: Dict[str, Any] = {
        "time_horizon": 24,  # 优化时间范围（小时）
        "time_step": 1,  # 时间步长（小时）
        "solver": "cbc",  # 求解器: cbc, glpk, gurobi, cplex
        "solver_options": {
            "time_limit": 300,  # 求解时间限制（秒）
            "mip_gap": 0.01,  # MIP gap
            "threads": 4,  # 求解器线程数
        },
        "constraints": {
            "storage": {
                "min_soc": 0.1,  # 最小荷电状态
                "max_soc": 0.9,  # 最大荷电状态
                "charge_rate": 0.5,  # 最大充电速率（MW）
                "discharge_rate": 0.5,  # 最大放电速率（MW）
            },
            "grid": {
                "import_limit": 10.0,  # 最大购电功率（MW）
                "export_limit": 5.0,  # 最大售电功率（MW）
                "voltage_limit": 1.1,  # 电压限制（pu）
            },
        },
        "cost_parameters": {
            "electricity_price": 0.5,  # 基础电价（元/kWh）
            "feed_in_tariff": 0.3,  # 上网电价（元/kWh）
            "storage_cost": 0.01,  # 储能运行成本（元/kWh）
            "curtailment_penalty": 100.0,  # 弃光惩罚（元/MWh）
        },
    }

    # ==================== 特征工程配置 ====================
    FEATURE_CONFIG: Dict[str, List[str]] = {
        "load": [
            "hour_of_day",
            "day_of_week",
            "month",
            "is_weekend",
            "temperature",
            "lag_24h",
            "rolling_mean_7d",
        ],
        "pv": [
            "hour_of_day",
            "month",
            "solar_noon",
            "clear_sky_index",
            "cloud_cover",
            "temperature",
            "wind_speed",
        ],
        "price": [
            "hour_of_day",
            "day_of_week",
            "load_demand",
            "renewable_generation",
            "market_liquidity",
            "lag_24h",
        ],
    }

    # ==================== 聚类配置 ====================
    CLUSTERING_CONFIG: Dict[str, Dict[str, Any]] = {
        "load": {
            "algorithm": "kmeans",
            "n_clusters": 5,
            "features": ["load_pattern", "temperature", "day_type"],
        },
        "pv": {"algorithm": "hierarchical", "n_clusters": 4, "linkage": "ward"},
        "price": {"algorithm": "dbscan", "eps": 0.5, "min_samples": 5},
    }

    # ==================== 校验配置 ====================
    VALIDATION_CONFIG: Dict[str, Dict[str, Any]] = {
        "load": {
            "mape_threshold": 0.08,  # MAPE阈值
            "rmse_threshold": 100.0,  # RMSE阈值（kW）
            "retrain_threshold": 0.1,  # 重训练阈值
        },
        "pv": {
            "mape_threshold": 0.15,
            "rmse_threshold": 50.0,  # kW
            "retrain_threshold": 0.12,
        },
        "price": {
            "mape_threshold": 0.10,
            "mae_threshold": 10.0,  # 元/MWh
            "retrain_threshold": 0.08,
        },
    }

    # ==================== 安全配置 ====================
    SECRET_KEY: str = Field(
        default="your-secret-key-here-change-in-production", env="SECRET_KEY"
    )
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 30

    # API密钥配置
    API_KEYS: Dict[str, str] = {"weather_api": "", "market_api": "", "grid_api": ""}

    # ==================== 监控配置 ====================
    MONITORING_CONFIG: Dict[str, Any] = {
        "enabled": True,
        "prometheus_port": 9090,
        "health_check_interval": 60,  # 秒
        "metrics_interval": 30,  # 秒
        "alert_channels": ["log", "email"],  # log, email, webhook
        "alert_thresholds": {
            "cpu_usage": 80.0,
            "memory_usage": 85.0,
            "disk_usage": 90.0,
            "response_time": 5.0,  # 秒
        },
    }

    # ==================== 缓存配置 ====================
    CACHE_CONFIG: Dict[str, Any] = {
        "enabled": True,
        "backend": "redis",  # redis, memory
        "ttl": 300,  # 缓存时间（秒）
        "prefix": "wnhc:",
    }

    # ==================== 文件存储配置 ====================
    STORAGE_CONFIG: Dict[str, Any] = {
        "models_dir": "models/",
        "data_dir": "data/",
        "results_dir": "results/",
        "logs_dir": "logs/",
        "backup_enabled": True,
        "backup_interval": 24,  # 小时
    }

    # ==================== 外部服务配置 ====================
    EXTERNAL_SERVICES: Dict[str, Dict[str, Any]] = {
        "weather_service": {
            "base_url": "https://api.weather.com",
            "api_key": "",
            "timeout": 10,
        },
        "market_service": {
            "base_url": "https://api.market.com",
            "api_key": "",
            "timeout": 15,
        },
        "grid_operator": {
            "base_url": "https://api.grid.com",
            "api_key": "",
            "timeout": 20,
        },
    }

    # ==================== 邮件配置 ====================
    EMAIL_CONFIG: Dict[str, Any] = {
        "enabled": False,
        "smtp_server": "smtp.gmail.com",
        "smtp_port": 587,
        "username": "",
        "password": "",
        "sender": "noreply@wnhc-optimization.com",
        "recipients": ["admin@example.com"],
    }

    class Config:
        env_file = ".env"
        env_file_encoding = "utf-8"
        case_sensitive = False


# 创建配置实例
settings = Settings()

# ==================== 配置文件使用说明 ====================
"""
使用说明：

1. 复制配置文件：
   cp config.example.py config.py

2. 修改配置：
   - 根据环境修改数据库连接、API密钥等敏感信息
   - 生产环境务必修改 SECRET_KEY
   - 根据实际情况调整预测和优化参数

3. 环境变量优先级（从高到低）：
   - 系统环境变量
   - .env 文件中的变量
   - config.py 中的默认值

4. 创建 .env 文件（可选）：
   DATABASE_URL=postgresql://user:password@localhost:5432/wnhc_prod
   SECRET_KEY=your-production-secret-key
   DEBUG=False
   ENVIRONMENT=production

5. 配置文件验证：
   from core.config.manager import config_manager
   config = config_manager.get_config("forecasting")
"""

"""
# 在项目中使用配置
from config import settings

# 访问配置项
print(f"应用名称: {settings.APP_NAME}")
print(f"环境: {settings.ENVIRONMENT}")
print(f"数据库URL: {settings.DATABASE_URL}")

# 访问嵌套配置
load_models = settings.MODELS_CONFIG["load"]["primary_models"]
print(f"负荷预测主模型: {load_models}")

# 根据环境加载不同配置
if settings.ENVIRONMENT == "production":
    # 生产环境配置
    settings.DEBUG = False
    settings.RELOAD = False
elif settings.ENVIRONMENT == "testing":
    # 测试环境配置
    settings.DATABASE_URL = "postgresql://test_user:test_password@localhost:5432/wnhc_test"
"""

# 导出配置
__all__ = ["settings", "BASE_DIR"]
