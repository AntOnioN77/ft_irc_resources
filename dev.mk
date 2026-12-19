# Reglas locales de desarrollo. PENDIENTE DE REVISAR antes de subirlas.
DEV_DB     = tr-dev-db
DEV_DB_URL = postgresql://dev:dev@localhost:5433/dev
API_DIR    = srcs/apps/api

dev-db:
	@docker container inspect $(DEV_DB) >/dev/null 2>&1 || \
		docker run --rm -d --name $(DEV_DB) -p 127.0.0.1:5433:5432 \
		-e POSTGRES_USER=dev -e POSTGRES_PASSWORD=dev -e POSTGRES_DB=dev \
		postgres:18-alpine
	@until docker exec $(DEV_DB) pg_isready -h 127.0.0.1 -U dev -d dev >/dev/null 2>&1; do sleep 1; done
	@echo "Base de datos de desarrollo lista: $(DEV_DB_URL)"

dev-db-stop:
	docker stop $(DEV_DB)

dev-api: dev-db
	cd $(API_DIR) && DATABASE_URL=$(DEV_DB_URL) npx prisma migrate deploy
	cd $(API_DIR) && DATABASE_URL=$(DEV_DB_URL) npx prisma db seed
	cd $(API_DIR) && DATABASE_URL=$(DEV_DB_URL) npx tsx watch src/server.ts | npx pino-pretty -t SYS:HH:MM:ss -i pid,hostname

migration: dev-db
	cd $(API_DIR) && DATABASE_URL=$(DEV_DB_URL) npx prisma migrate dev --name $(name)

req-register:
	read -p "username: " username; \
	read -p "password: " password; echo ""; \
	curl -X POST http://localhost:3000/api/auth/register \
	  -H 'Content-Type: application/json' \
	  -d "{\"email\":\"$$username@mail.com\", \"username\":\"$$username\", \"password\":\"$$password\"}"

.PHONY: dev-db dev-db-stop dev-api migration req-register

# make -f dev.mk dev-api	levanta la base desechable,
#	migra, carga el seed y arranca la API con logs legibles

# make -f dev.mk migration name=add_algo	crea una migración nueva

# make -f dev.mk dev-db-stop	para la base y borra sus datos