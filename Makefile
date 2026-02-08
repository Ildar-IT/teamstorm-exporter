.PHONY: help download-swagger generate-api clean all install-tools

# Переменные
SWAGGER_URL=https://storm.alabuga.space/cwm/public/swagger/v1/swagger.json
SWAGGER_FILE=api/spec/swagger.json
GENERATED_FILE=api/generated/models.gen.go
OAPI_CODEGEN=oapi-codegen

help:
	@echo "Доступные команды:"
	@echo "  make install-tools - Установить необходимые инструменты"
	@echo "  make download-swagger - Загрузить свежую Swagger спецификацию"
	@echo "  make generate-api    - Сгенерировать Go типы из Swagger"
	@echo "  make all             - Выполнить все шаги"
	@echo "  make clean           - Очистить сгенерированные файлы"

install-tools:
	@echo "🔧 Установка инструментов..."
	@go install github.com/oapi-codegen/oapi-codegen/v2/cmd/oapi-codegen@latest
	@go install github.com/mikefarah/yq/v4@latest  # для конвертации YAML
	@echo "✅ Инструменты установлены"

download-swagger:
	@echo "📥 Загрузка Swagger спецификации..."
	@mkdir -p api/spec
	@if command -v curl >/dev/null 2>&1; then \
		curl -sSL "$(SWAGGER_URL)" -o "$(SWAGGER_FILE)"; \
	elif command -v wget >/dev/null 2>&1; then \
		wget -q "$(SWAGGER_URL)" -O "$(SWAGGER_FILE)"; \
	else \
		echo "❌ Не установлен curl или wget"; \
		exit 1; \
	fi
	@if [ $$? -eq 0 ]; then \
		echo "✅ Swagger загружен в $(SWAGGER_FILE)"; \
	else \
		echo "❌ Ошибка загрузки"; \
		exit 1; \
	fi

generate-api: $(SWAGGER_FILE)
	@echo "🚀 Генерация Go типов..."
	@mkdir -p api/generated
	$(OAPI_CODEGEN) \
	  -generate types \
	  -package api \
	  -o $(GENERATED_FILE) \
	  $(SWAGGER_FILE)
	@echo "✅ Сгенерировано: $(GENERATED_FILE)"

all: download-swagger generate-api
	@echo "✅ Все задачи выполнены!"

clean:
	@echo "🧹 Очистка..."
	@rm -rf api/generated/*.go api/spec/swagger.*
	@echo "✅ Очистка завершена"

# Автоматическая проверка
$(SWAGGER_FILE):
	@make download-swagger

.PHONY: check
check:
	@which go >/dev/null 2>&1 || (echo "❌ Go не установлен" && exit 1)
	@echo "✅ Go установлен: $$(go version)"