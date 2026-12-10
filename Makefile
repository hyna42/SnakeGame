.PHONY: up stop down logs ps build

IMAGE ?= devops-master:8083/game-app
TAG ?= v1.1.1

build: 
	docker build -t $(IMAGE):$(TAG) .

up:
	docker compose up --build -d

stop:
	docker compose stop

down:
	docker compose down

logs:
	docker compose logs -f

ps:
	docker compose ps
