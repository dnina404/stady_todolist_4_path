include .env
export

export PROJECT_ROOT=$(shell pwd)

env-up:
	@docker compose up -d todoapp-postgres

env-down:
	@docker compose down todoapp-postgres

env-port-forward:
	@docker compose up -d port-forwarder

env-port-close:
	@docker compose down port-forwarder

env-cleanup:
	@read -p "Очистить все volume файлы окружения? Опасность утери данных. [y/N]:" ans; \
	if [ "$$ans" = "y" ]; then \
		docker compose down todoapp-postgres && \
		rm -rf out/pgdata && \
		echo "Файлы окружения очищены"; \
	else \
		echo "Очистка окружения отменена"; \
	fido
	
migrate-create:
	@if [ -z "$(seq)"]; then \
		echo "отсутствует параметр seq. Пример: make migrate-create seq = init"; \
		exit 1; \
	fi; \

	docker compose run --rm todoapp-postgres-migrate \
		create \
		-ext sql \
		-dir /migrations \
		-seq "$(seq)" 

test-target:
	@echo "value: $(var)"

migrate-action:
	@if [ -z "$(action)" ]; then \
		echo "отсутствует параметр action. Пример: make migrate-action action = up 1"; \
		exit 1; \
	fi; \
	docker compose run --rm todoapp-postgres-migrate \
		-path /migrations \
		-database "postgres://${POSTGRES_USER}:${POSTGRES_PASSWORD}@todoapp-postgres:5432/${POSTGRES_DB}?sslmode=disable" \
		"$(action)"

connect-psql:
	@psql -h localhost -p 5432 -U ${POSTGRES_USER} -d ${POSTGRES_DB}