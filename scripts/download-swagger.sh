#!/bin/bash

set -e

# Конфигурация
SWAGGER_URL="https://storm.alabuga.space/cwm/public/swagger/v1/swagger.json"
OUTPUT_DIR="api/spec"
OUTPUT_FILE="$OUTPUT_DIR/swagger.json"

# Создание директории
mkdir -p "$OUTPUT_DIR"

echo "📥 Загрузка Swagger спецификации из $SWAGGER_URL..."

# Загрузка с проверкой
if command -v curl &> /dev/null; then
    curl -sSL "$SWAGGER_URL" -o "$OUTPUT_FILE"
elif command -v wget &> /dev/null; then
    wget -q "$SWAGGER_URL" -O "$OUTPUT_FILE"
else
    echo "❌ Ошибка: не найден curl или wget"
    exit 1
fi

# Проверка успешности загрузки
if [ $? -ne 0 ]; then
    echo "❌ Ошибка при загрузке Swagger спецификации"
    exit 1
fi

# Проверка, что файл валидный JSON
if ! jq empty "$OUTPUT_FILE" 2>/dev/null; then
    echo "❌ Ошибка: загруженный файл не является валидным JSON"
    exit 1
fi

echo "✅ Swagger спецификация успешно загружена в $OUTPUT_FILE"

# Подсчет количества схем
SCHEMAS_COUNT=$(jq '.components.schemas | length' "$OUTPUT_FILE")
echo "📊 Найдено схем: $SCHEMAS_COUNT"

# Создание YAML версии (опционально)
if command -v yq &> /dev/null; then
    yq -P eval "$OUTPUT_FILE" > "$OUTPUT_DIR/swagger.yaml"
    echo "🔄 Создана YAML версия: $OUTPUT_DIR/swagger.yaml"
fi