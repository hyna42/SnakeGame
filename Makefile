.PHONY: up stop down logs ps build login deploy

# VARIABLES
URL ?= devops-master:8083
IMAGE ?= $(URL)/game-app
USERNAME ?= admin
TAG ?= 20

MAJOR ?= 1
MINOR ?= 1

VERSION = v${MAJOR}.${MINOR}.${TAG}

TYPE_NAME=deploy/game-app-v1
CONTAINER_NAME=game-app
NAMESPACE=game-app

# Dossier du composant = contexte du build Docker (Dockerfile + fichiers copiés)
FRONT_DIR ?= frontend


#--DOOCKER--#
build: 
	docker build --build-arg VERSION=$(VERSION) -t $(IMAGE):$(VERSION) $(FRONT_DIR)

login:
	docker login $(URL) -u $(USERNAME)  --password-stdin

push:
	docker push $(IMAGE):$(VERSION)

rmi:
	docker rmi $(IMAGE):$(VERSION)

logout:	
	docker logout $(URL)

#-- MAKEFILE --#
deploy:
	kubectl set image $(TYPE_NAME) $(CONTAINER_NAME)=$(IMAGE):$(VERSION) -n $(NAMESPACE)
	

#--DOCKER COMPOSE--#

up:
	VERSION=$(VERSION) docker compose up --build -d

stop:
	docker compose stop

down:
	docker compose down

logs:
	docker compose logs -f

ps:
	docker compose ps
