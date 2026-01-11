# Kafka服务，实现消息生产和消费
# Kafka生产者/消费者实现，满足"Kafka生产者/消费者实现"
from kafka import KafkaProducer, KafkaConsumer
import json


class KafkaService:
    def __init__(self, bootstrap_servers):
        self.producer = KafkaProducer(
            bootstrap_servers=bootstrap_servers,
            value_serializer=lambda v: json.dumps(v).encode("utf-8"),
        )

    def send_forecast_result(self, topic, result):
        """发送预测结果到Kafka"""
        self.producer.send(topic, result)

    def create_consumer(self, topic, group_id):
        """创建Kafka消费者"""
        return KafkaConsumer(
            topic,
            bootstrap_servers=self.bootstrap_servers,
            group_id=group_id,
            value_deserializer=lambda v: json.loads(v.decode("utf-8")),
        )
