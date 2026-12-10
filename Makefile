.PHONY: up stop down logs ps build

build: 
	docker build -t devops-master:8083/game-app:v1.1.1 .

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
