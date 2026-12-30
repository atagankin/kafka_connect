FROM confluentinc/cp-kafka-connect:7.6.1

# Версии подобраны под Kafka Connect 3.6 (Confluent Platform 7.6.x)
ARG KAFKA_CONNECT_JDBC_VERSION=10.9.10
ARG CONNECT_TRANSFORMS_VERSION=1.4.7

USER root

RUN confluent-hub install --no-prompt confluentinc/kafka-connect-jdbc:${KAFKA_CONNECT_JDBC_VERSION} && \
    confluent-hub install --no-prompt confluentinc/connect-transforms:${CONNECT_TRANSFORMS_VERSION}

# JDBC-драйверы для популярных БД (опционально)
RUN mkdir -p /usr/share/java/kafka-connect-jdbc && \
    curl -fsSL -o /usr/share/java/kafka-connect-jdbc/postgresql.jar \
      https://jdbc.postgresql.org/download/postgresql-42.7.3.jar && \
    

USER appuser
