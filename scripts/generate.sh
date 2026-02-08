#!/bin/bash

set -e

echo "🚀 Начало генерации Go типов из Swagger спецификации..."

# Переменные
SWAGGER_FILE="api/spec/swagger.json"
OUTPUT_FILE="api/generated/models.gen.go"
CODECONFIG="codegen.yaml"

# Проверка наличия файла спецификации
if [ ! -f "$SWAGGER_FILE" ]; then
    echo "❌ Файл $SWAGGER_FILE не найден"
    echo "   Запустите сначала: make download-swagger"
    exit 1
fi

# Проверка наличия oapi-codegen
if ! command -v oapi-codegen &> /dev/null; then
    echo "❌ oapi-codegen не установлен"
    echo "   Установите: go install github.com/oapi-codegen/oapi-codegen/v2/cmd/oapi-codegen@latest"
    exit 1
fi

# Создание директории для сгенерированного кода
mkdir -p "$(dirname "$OUTPUT_FILE")"

echo "📋 Генерация моделей из $SWAGGER_FILE..."

# Генерация с использованием конфигурационного файла
if [ -f "$CODECONFIG" ]; then
    echo "   Используется конфигурация из $CODECONFIG"
    oapi-codegen --config "$CODECONFIG" "$SWAGGER_FILE"
else
    # Генерация без конфига (базовый вариант)
    oapi-codegen \
        -generate types \
        -package api \
        -o "$OUTPUT_FILE" \
        "$SWAGGER_FILE"
fi

if [ $? -eq 0 ]; then
    echo "✅ Модели успешно сгенерированы в $OUTPUT_FILE"
    
    # Форматирование кода
    echo "🎨 Форматирование сгенерированного кода..."
    gofmt -w "$OUTPUT_FILE"
    
    # Проверка синтаксиса
    echo "🔍 Проверка синтаксиса..."
    go vet ./api/generated/... 2>/dev/null || true
    
    # Подсчет сгенерированных типов
    TYPE_COUNT=$(grep -c "^type.*struct" "$OUTPUT_FILE" || true)
    echo "📊 Сгенерировано структур: $TYPE_COUNT"
else
    echo "❌ Ошибка при генерации моделей"
    exit 1
fi