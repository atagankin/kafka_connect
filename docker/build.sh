#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

IMAGE_NAME="${IMAGE_NAME:-kafka-connect-rnd}"
IMAGE_TAG="${IMAGE_TAG:-latest}"
REGISTRY="${REGISTRY:-}"
KAFKA_CONNECT_JDBC_VERSION="${KAFKA_CONNECT_JDBC_VERSION:-10.7.6}"
CONNECT_TRANSFORMS_VERSION="${CONNECT_TRANSFORMS_VERSION:-1.4.7}"

DOCKERFILE="${SCRIPT_DIR}/Dockerfile"
CONTEXT_DIR="${SCRIPT_DIR}"

NO_CACHE=false
PUSH=false

usage() {
  cat <<'EOF'
Сборка Docker-образа Kafka Connect.

Использование:
  ./build.sh                 обычная сборка
  ./build.sh --no-cache      сборка без кэша
  ./build.sh --push          собрать и отправить в registry
  ./build.sh --help          показать эту справку

Переопределяемые переменные окружения:
  IMAGE_NAME                 имя образа (по умолчанию: kafka-connect-rnd)
  IMAGE_TAG                  тег образа (по умолчанию: latest)
  REGISTRY                   registry, например ghcr.io/user (опционально)
  KAFKA_CONNECT_JDBC_VERSION версия JDBC-коннектора (по умолчанию: 10.7.6)
  CONNECT_TRANSFORMS_VERSION версия connect-transforms (по умолчанию: 1.4.7)

Примеры:
  IMAGE_TAG=1.0.0 ./build.sh
  REGISTRY=ghcr.io/user IMAGE_TAG=1.0.0 ./build.sh --push
EOF
}

for arg in "$@"; do
  case "${arg}" in
    --no-cache) NO_CACHE=true ;;
    --push)     PUSH=true ;;
    -h|--help)  usage; exit 0 ;;
    *)
      echo "Неизвестный аргумент: ${arg}" >&2
      echo "Используйте --help для справки." >&2
      exit 1
      ;;
  esac
done

if ! command -v docker >/dev/null 2>&1; then
  echo "Ошибка: docker не найден в PATH." >&2
  exit 1
fi

if [[ ! -f "${DOCKERFILE}" ]]; then
  echo "Ошибка: Dockerfile не найден: ${DOCKERFILE}" >&2
  exit 1
fi

if [[ -n "${REGISTRY}" ]]; then
  IMAGE_REF="${REGISTRY%/}/${IMAGE_NAME}:${IMAGE_TAG}"
else
  IMAGE_REF="${IMAGE_NAME}:${IMAGE_TAG}"
fi

BUILD_ARGS=(
  --file "${DOCKERFILE}"
  --tag "${IMAGE_REF}"
  --build-arg "KAFKA_CONNECT_JDBC_VERSION=${KAFKA_CONNECT_JDBC_VERSION}"
  --build-arg "CONNECT_TRANSFORMS_VERSION=${CONNECT_TRANSFORMS_VERSION}"
)

if [[ "${NO_CACHE}" == "true" ]]; then
  BUILD_ARGS+=(--no-cache)
fi

echo "==> Сборка образа ${IMAGE_REF}"
docker build "${BUILD_ARGS[@]}" "${CONTEXT_DIR}"
echo "==> Готово: ${IMAGE_REF}"

if [[ "${PUSH}" == "true" ]]; then
  echo "==> Отправка образа ${IMAGE_REF}"
  docker push "${IMAGE_REF}"
  echo "==> Образ отправлен"
fi
