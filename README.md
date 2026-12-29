# TP03 — Snake Game : CI/CD Jenkins et déploiement Kubernetes

Application web statique (Snake Game, HTML/CSS/JS) conteneurisée avec Docker, publiée sur un registre Nexus par un pipeline Jenkins, puis déployée sur Kubernetes. La base de données MySQL du classement est installée par Ansible sur une VM dédiée.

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

| VM | IP | Rôle |
| --- | --- | --- |
| devops-master | 192.168.1.10 | GitLab, Jenkins, Nexus, Ansible, control plane Kubernetes |
| k8s-node1 | 192.168.1.20 | Worker Kubernetes |
| db-server | 192.168.1.30 | MySQL 8.4 |

Flux : Jenkins → image Docker → registre Nexus → mise à jour du Deployment sur le cluster.

## Prérequis

- Docker, Docker Compose, make
- Node.js / npm (tests)
- kubectl et un kubeconfig valide
- Ansible et les collections `ansible.mysql` et `community.general`
- Registre Nexus accessible sur `devops-master:8083`
- Jenkins avec les credentials `nexus-credentials` (login/mot de passe) et `kubeconfig` (fichier)
- La clé du vault Ansible (voir [Ansible](#ansible))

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

Accès au jeu : `http://k8s-node1:30080` (Service NodePort).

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

## Ansible

Toutes les commandes se lancent depuis `ansible/`.

```text
ansible/
├── ansible.cfg                    # inventaire, roles_path, vault_password_file
├── inventories/
│   ├── hosts.yaml                 # groupes k8s_nodes et db_servers
│   └── group_vars/
│       ├── all.yaml
│       └── db_servers/
│           ├── vars.yaml          # valeurs de l'environnement (en clair)
│           └── vault.yaml         # secrets chiffrés (ansible-vault)
├── playbooks/
│   ├── setup_vms.yaml             # base commune (tous les hôtes)
│   ├── setup_k8s.yaml             # prérequis Kubernetes (k8s_nodes)
│   └── setup_mysql.yaml           # MySQL (db_servers)
└── roles/
    └── mysql_install/
```

### Clé du vault

Les secrets (mot de passe et sel de l'utilisateur MySQL) sont chiffrés dans `vault.yaml`. La clé n'est **jamais** dans le dépôt : `ansible.cfg` la lit dans `~/.ansible/vault_pass`.

```bash
read -rs P && printf '%s' "$P" > ~/.ansible/vault_pass && unset P
chmod 600 ~/.ansible/vault_pass
```

Sans ce fichier, ajouter `--ask-vault-pass` à chaque commande.

Commandes utiles : `ansible-vault view`, `ansible-vault edit` (modifier un secret), `ansible-vault rekey` (changer la clé).

### Playbooks

```bash
ansible-playbook playbooks/setup_vms.yaml      # paquets communs
ansible-playbook playbooks/setup_k8s.yaml      # swap, modules noyau, sysctl
ansible-playbook playbooks/setup_mysql.yaml    # base de données
```

Avant un vrai lancement : `--list-hosts` (qui est visé), `--check --diff` (ce qui changerait).

### Rôle `mysql_install`

| Étape | Résultat |
| --- | --- |
| Vérification | le mot de passe applicatif est fourni (`assert`) |
| Installation | `mysql-server`, `mysql-client`, `python3-pymysql`, service activé |
| Réseau | `bind-address` = IP de db-server, `skip-name-resolve` (clients identifiés par IP) |
| Base | `game_app_db` |
| Utilisateur | `game_user@192.168.1.%`, plugin `caching_sha2_password`, droits `SELECT, INSERT, UPDATE, DELETE, CREATE` sur `game_app_db` uniquement |
| Pare-feu | ufw : SSH, puis 3306/tcp depuis le LAN, activé en dernier |

Variables (valeurs par défaut sûres dans `defaults/main.yml`, remplacées par l'inventaire) :

| Variable | Défaut du rôle | Inventaire |
| --- | --- | --- |
| `mysql_bind_address` | `127.0.0.1` | `192.168.1.30` |
| `mysql_allowed_hosts` | `localhost` | `192.168.1.%` |
| `mysql_db` | `app_db` | `game_app_db` |
| `mysql_app_user` | `app_user` | `game_user` |
| `mysql_app_password` | — (obligatoire) | vault |
| `mysql_app_salt` | — (obligatoire) | vault, 20 caractères (`openssl rand -hex 10`) |

Root MySQL se connecte par le socket (`auth_socket`) : aucun mot de passe root n'est défini ni stocké.

### Vérifier

```bash
# depuis k8s-node1 : le port est joignable
nc -zv 192.168.1.30 3306

# connexion avec le compte applicatif
mysql -u game_user -h 192.168.1.30 -p game_app_db -e "SELECT CURRENT_USER();"
```

## Crédits et licence

Application d'origine : [SnakeGame](https://github.com/Alphka/SnakeGame), Kayo Souza, licence ISC (voir `LICENSE.md`).