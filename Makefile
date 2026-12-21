.PHONY: up stop down logs ps build login

# VARIABLES
URL ?= devops-master:8083
IMAGE ?= $(URL)/game-app
USERNAME ?= admin
TAG ?= 1

MAJOR ?= 1
MINOR ?= 1

VERSION = v${MAJOR}.${MINOR}.${TAG}

#--DOOCKER--#
build: 
	docker build -t $(IMAGE):$(VERSION) .

login:
	docker login $(URL) -u $(USERNAME)  --password-stdin

push:
	docker push $(IMAGE):$(VERSION)

rmi:
	docker rmi $(IMAGE):$(VERSION)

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
