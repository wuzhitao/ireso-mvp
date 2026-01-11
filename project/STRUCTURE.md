# 代码结构框架

```yaml
src/
├── core/                              # 核心框架
│   ├── config/                       # 配置管理
│   │   ├── manager.py               # 配置管理器
│   │   ├── forecasting.yaml         # 预测配置
│   │   └── optimization.yaml        # 优化配置
│   ├── utils/                       # 工具函数
│   │   ├── logger.py               # 日志系统
│   │   ├── exceptions.py           # 异常处理
│   │   └── helpers.py              # 通用函数
│   └── models/                      # 数据模型
│       ├── base.py                 # 基础模型
│       └── enums.py                # 枚举定义
│
├── data/                            # 数据处理
│   ├── loader.py                   # 数据加载
│   ├── cleaner.py                  # 数据清洗
│   ├── validator.py                # 数据验证
│   └── anomaly_detector.py         # 异常检测（3σ、孤立森林）
│
├── forecasting/                     # 预测模块（MVP核心）
│   ├── engine.py                   # 预测引擎总入口
│   ├── scheduler.py                # 预测调度器
│   ├── channels/                   # 预测通道
│   │   ├── base.py                # 通道基类
│   │   ├── load.py               # 负荷预测通道
│   │   ├── pv.py                 # 光伏预测通道
│   │   └── price.py              # 电价预测通道
│   │
│   ├── features/                   # 特征工程
│   │   ├── base.py               # 特征提取器基类
│   │   ├── load_features.py      # 负荷特征集
│   │   ├── pv_features.py        # 光伏特征集
│   │   ├── price_features.py     # 电价特征集
│   │   └── processor.py          # 特征处理器
│   │
│   ├── models/                     # 模型库
│   │   ├── factory.py            # 模型工厂
│   │   ├── classical.py          # 7种经典模型
│   │   ├── ensemble.py           # 模型融合引擎
│   │   └── trainer.py            # 模型训练器
│   │
│   ├── clustering/                 # 场景聚类
│   │   ├── base.py               # 聚类基类
│   │   ├── kmeans_cluster.py     # K-means聚类器（负荷）
│   │   ├── hierarchical_cluster.py # 层次聚类器（光伏）
│   │   ├── dbscan_cluster.py     # DBSCAN聚类器（电价）
│   │   └── scene_matcher.py      # 场景匹配器
│   │
│   ├── validation/                 # 预测校验
│   │   ├── base.py               # 校验基类
│   │   ├── load_validator.py     # 负荷预测校验器
│   │   ├── pv_validator.py       # 光伏预测校验器
│   │   ├── price_validator.py    # 电价预测校验器
│   │   └── retrain_handler.py    # 自动重训练机制
│   │
│   └── execution/                  # 预测执行
│       ├── rolling.py            # 滚动预测器（15分钟）
│       ├── dayahead.py           # 日前预测器（14:00）
│       ├── batch.py              # 批量预测器
│       └── formatter.py          # 结果格式化器
│
├── optimization/                   # 优化模块
│   ├── day_ahead.py              # 日前优化模型设计
│   ├── constraints.py            # 储能/电网约束建模
│   ├── solver.py                 # MILP求解器集成
│   └── engine.py                 # 优化引擎
│
├── api/                           # API接口层
│   ├── routes/                   # 路由定义
│   │   ├── forecasting.py       # 预测相关API
│   │   ├── optimization.py      # 优化相关API
│   │   ├── data.py             # 数据管理API
│   │   ├── health.py           # 健康检查端点
│   │   └── monitoring.py       # 监控端点
│   ├── schemas.py               # 请求/响应数据模型
│   ├── dependencies.py          # 依赖注入
│   └── middleware.py            # 中间件（认证、限流）
│
├── services/                      # 业务服务层
│   ├── forecasting_service.py    # 预测服务
│   ├── optimization_service.py   # 优化服务
│   ├── data_service.py          # 数据服务
│   └── kafka_service.py         # Kafka生产者/消费者服务
│
├── db/                           # 数据库模块
│   ├── client.py                # 数据库客户端
│   ├── models.py                # ORM模型定义
│   └── migrations/              # 数据库迁移脚本（按需）
│
├── monitoring/                   # 监控模块
│   ├── health_check.py          # 健康检查逻辑
│   ├── metrics.py               # 性能指标收集
│   └── alert.py                 # 告警机制
│
├── tests/                        # 测试套件
│   ├── unit/                    # 单元测试
│   │   ├── test_data_processing.py
│   │   ├── test_forecasting.py
│   │   ├── test_optimization.py
│   │   └── test_api.py
│   ├── integration/             # 集成测试
│   │   ├── test_forecast_pipeline.py
│   │   ├── test_optimization_flow.py
│   │   └── test_api_integration.py
│   ├── performance/             # 性能测试
│   │   ├── benchmark_forecasting.py
│   │   └── stress_test.py
│   └── conftest.py              # 测试配置
│
├── scripts/                      # 运维脚本
│   ├── run_forecast.py          # 运行预测
│   ├── train_models.py          # 训练模型
│   ├── evaluate.py              # 评估性能
│   ├── data_pipeline.py         # 数据流水线
│   └── deploy.py                # 部署脚本
│
├── config.py                     # 主配置文件
├── main.py                      # 应用入口
├── requirements.txt             # 依赖列表
├── Dockerfile                   # 容器化配置
└── README.md                    # 项目说明
```

## 🔧 开发指南

### 开发顺序建议

1. core/           ← 基础框架，最先开发
2. data/           ← 数据处理，第二开发
3. forecasting/    ← 预测模块，MVP核心（按子模块顺序开发）
4. optimization/   ← 优化模块，与预测并行
5. api/            ← API接口
6. services/       ← 业务服务层
7. db/ + monitoring/ ← 基础设施
8. tests/          ← 测试（伴随开发）

### 添加新预测模型

1. 在 `forecasting/models/classical.py` 中添加模型类
2. 在 `forecasting/models/factory.py` 中注册模型
3. 在 `core/config/forecasting.yaml` 中配置参数

### 添加新特征

1. 在对应特征文件（如 `forecasting/features/load_features.py`）中添加特征方法
2. 在特征基类中注册特征
3. 更新配置文件

### 运行测试

```bash
# 运行所有测试
pytest tests/

# 运行特定模块测试
pytest tests/unit/test_forecasting.py

# 生成测试覆盖率报告
pytest --cov=src tests/
```

## 📊 API文档

启动服务后访问：

* Swagger UI: [http://localhost:8000/docs](http://localhost:8000/docs)
* ReDoc: [http://localhost:8000/redoc](http://localhost:8000/redoc)

## 🐳 Docker部署

```bash
# 构建镜像
docker build -t wnhc-optimization .

# 运行容器
docker run -p 8000:8000 wnhc-optimization
```

## 📈 监控指标

系统提供以下监控端点：

* `/health` - 健康检查
* `/metrics` - Prometheus指标
* `/monitoring/performance` - 性能指标
