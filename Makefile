.PHONY: dev up down restart logs ps psql migrate fresh

DEV_SERVICE := com.laravel-go.dev

dev: up

up:
	docker compose up -d --build --wait
	go build
	npm run build
	@mkdir -p storage/logs
	@launchctl list $(DEV_SERVICE) >/dev/null 2>&1 || launchctl submit -l $(DEV_SERVICE) -o "$(CURDIR)/storage/logs/dev.log" -e "$(CURDIR)/storage/logs/dev-error.log" -- /usr/bin/env PATH="$(PATH)" /bin/sh -c 'cd "$$1" && exec npm run dev' sh "$(CURDIR)"

down:
	@if launchctl list $(DEV_SERVICE) >/dev/null 2>&1; then launchctl remove $(DEV_SERVICE); fi
	docker compose down

restart: down up

logs:
	docker compose logs -f

ps:
	docker compose ps

psql: up
	docker compose exec postgres psql -U postgres -d laravel

migrate: up
	laravel migrate

fresh: up
	laravel migrate:fresh
