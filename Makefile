.PHONY: up stop down logs ps build login

# VARIABLES
URL ?= devops-master:8083
IMAGE ?= $(URL)/game-app
TAG ?= v1.1.1
USERNAME ?= admin


#--DOOCKER--#
build: 
	docker build -t $(IMAGE):$(TAG) .

login:
	docker login $(URL) -u $(USERNAME)  --password-stdin

push:
	docker push $(IMAGE):$(TAG)

logout:	
	docker logout $(URL)

#--DOCKER COMPOSE--#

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
