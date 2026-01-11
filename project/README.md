# 项目说明文档，包含安装和使用指南

# 源网荷储组合优化系统

基于预测和优化的源网荷储协调控制系统，实现负荷、光伏、电价的精准预测和日前优化调度。

## 🚀 快速开始

### 环境要求

- Python 3.9+
- PostgreSQL 12+
- Redis 6+
- Kafka 2.8+

### 安装步骤

1. 克隆项目
   ```bash
   git clone <repository-url>
   cd main
   ```

2. 安装依赖
   ```bash
   pip install -r requirements.txt
   ```

3. 配置环境
   ```bash
   copy config.example.py config.py
   # 编辑config.py，设置数据库连接等参数
   ```

4. 初始化数据库
   ```bash
   alembic upgrade head
   ```

5. 启动服务
   ```bash
   python main.py
   # 或使用uvicorn
   uvicorn main:app --host 0.0.0.0 --port 8000 --reload
   ```