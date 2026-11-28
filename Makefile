COMPOSE := docker compose
BACKEND := penpot-backend

.PHONY: init up down restart ps logs pull update config create-user backup sync-upstream

init:            ## Create .env with generated secrets
	./scripts/init-env.sh

up: init         ## Start Penpot (http://localhost:9001)
	$(COMPOSE) up -d

down:            ## Stop Penpot (data volumes are kept)
	$(COMPOSE) down

restart:
	$(COMPOSE) restart

ps:
	$(COMPOSE) ps

logs:            ## Follow logs (make logs s=penpot-backend)
	$(COMPOSE) logs -f --tail=200 $(s)

pull:
	$(COMPOSE) pull

update: pull     ## Pull images for PENPOT_VERSION and recreate containers
	$(COMPOSE) up -d

config:          ## Print the merged compose config
	$(COMPOSE) config

create-user:     ## Create a user interactively
	$(COMPOSE) exec $(BACKEND) python3 manage.py create-profile --skip-tutorial --skip-walkthrough

backup:          ## Dump DB and assets to ./backups/<timestamp>
	@ts=$$(date +%Y%m%d-%H%M%S); mkdir -p backups/$$ts; \
	$(COMPOSE) exec -T penpot-postgres pg_dump -U penpot -Fc penpot > backups/$$ts/penpot.dump && \
	$(COMPOSE) exec -T $(BACKEND) tar -C /opt/data -czf - assets > backups/$$ts/assets.tar.gz && \
	echo "Backup written to backups/$$ts"

sync-upstream:   ## Refresh docker-compose.yaml from official Penpot repo
	./scripts/sync-upstream.sh
