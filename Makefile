include .env
export

export PROJECT_ROOT=$(CURDIR)

env-up:
	@docker compose up -d todoapp-postgres

env-down:
	@docker compose down

env-cleanup:
	@powershell -Command " \
		$$ans = Read-Host 'clean all? [y/n]'; \
		if ($$ans -eq 'y') { \
			docker compose down; \
			Remove-Item -Recurse -Force out/pgdata; \
			Write-Host 'done'; \
		} else { \
			Write-Host 'aborted'; \
		} \
	"
env-port-forward:
	@docker compose up -d port-forwarder

env-port-close:
	@docker compose down port-forwarder


migrate-create:
	@if "$(seq)"=="" ( \
		echo Error: write seq, example=make migrate-create seq=init && exit /b 1 \
	)
	docker compose run --rm todoapp-postgres-migrate \
		create \
		-ext sql \
		-dir /migrations \
		-seq "$(seq)"

migrate-up:
	@make migrate-action action=up

migrate-down:
	@make migrate-action action=down

migrate-action:
	@if "$(action)"=="" ( \
		echo Error: write action, example=make migrate-action action="down" && exit /b 1 \
	)
	@docker compose run --rm todoapp-postgres-migrate \
		-path /migrations \
		-database postgres://${POSTGRES_USER}:${POSTGRES_PASSWORD}@todoapp-postgres:5432/${POSTGRES_DB}?sslmode=disable \
		"${action}"
	