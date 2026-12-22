# TP03 — Snake Game : CI/CD Jenkins et déploiement Kubernetes

Application web statique (Snake Game, HTML/CSS/JS) conteneurisée avec Docker, publiée sur un registre Nexus par un pipeline Jenkins, puis déployée sur Kubernetes. Automatisation Ansible dans `ansible/`.

## Architecture

```text
.
├── frontend/      # Application, Dockerfile, tests (npm)
├── compose.yaml   # Exécution locale (Docker Compose)
├── Makefile       # Build, push et déploiement
├── Jenkinsfile    # Pipeline CI/CD
├── ansible/       # ansible.cfg, inventories/, playbooks/, roles/
└── k8s/           # Namespace, Deployment, Service
```

Flux : Jenkins → image Docker → registre Nexus → mise à jour du Deployment sur le cluster.

## Prérequis

- Docker, Docker Compose, make
- Node.js / npm (tests)
- kubectl et un kubeconfig valide
- Registre Nexus accessible sur `devops-master:8083`
- Jenkins avec les credentials `nexus-credentials` (login/mot de passe) et `kubeconfig` (fichier)

## Exécution locale

```bash
make up
```

Accès : <http://localhost:8085>. Autres cibles : `make logs`, `make ps`, `make stop`, `make down`.

## Kubernetes

Premier déploiement (namespace `game-app`) :

```bash
kubectl apply -f k8s/
```

Les mises à jour suivantes passent par `make deploy`, qui change l'image du Deployment `game-app-v1`.

## Makefile

| Cible | Action |
| --- | --- |
| `build` | Construit l'image `devops-master:8083/game-app:<version>` |
| `login` / `logout` | Connexion / déconnexion au registre |
| `push` | Pousse l'image vers Nexus |
| `rmi` | Supprime l'image locale |
| `deploy` | `kubectl set image` sur `deploy/game-app-v1` (namespace `game-app`) |
| `up` `stop` `down` `logs` `ps` | Docker Compose |

Version de l'image : `v<MAJOR>.<MINOR>.<TAG>` (par défaut `v1.1.20`). Dans Jenkins, `TAG` vaut le numéro de build. Les variables se surchargent : `make build TAG=21`.

## Pipeline Jenkins

1. **Checkout** : `checkout scm`
2. **Test** : `npm test`
3. **Build** : `make build`
4. **Push** : login Nexus (`nexus-credentials`), `make push`, puis `make logout`
5. **Deploy** : `make deploy` (credential `kubeconfig`), puis `make rmi` en cas de succès

## Crédits et licence

Application d'origine : [SnakeGame](https://github.com/Alphka/SnakeGame), Kayo Souza, licence ISC (voir `LICENSE.md`).
