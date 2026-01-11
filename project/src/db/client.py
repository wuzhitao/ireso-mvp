# 数据库客户端，管理数据库连接和会话
# 数据库客户端实现，满足"数据库客户端实现"
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from db.models import Base


class DatabaseClient:
    def __init__(self, connection_string):
        self.engine = create_engine(connection_string)
        self.SessionLocal = sessionmaker(
            autocommit=False, autoflush=False, bind=self.engine
        )
        Base.metadata.create_all(bind=self.engine)

    def get_session(self):
        """获取数据库会话"""
        return self.SessionLocal()

    def save_forecast_result(self, result):
        """保存预测结果到数据库"""
        session = self.get_session()
        try:
            session.add(result)
            session.commit()
        finally:
            session.close()
