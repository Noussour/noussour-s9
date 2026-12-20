# DevOps et Cloud Computing — Résumé des TD et TP

Mise à jour du 20 décembre 2026. Méthodes de résolution, étapes pratiques et pièges des travaux dirigés et pratiques. Le [résumé des cours](resumer.md) conserve les chapitres théoriques. Les ajouts pédagogiques sont distingués des observations présentes dans les supports.

## TP1 et TP2 — Ce qu'il faut savoir expliquer

### TP1 : VM locale, réseau, SSH et snapshot

Le laboratoire demande deux VM Linux, l'allocation de vCPU/RAM/disque, une duplication avec identités distinctes, des communications entre hôte et invités, puis un retour à un snapshot. Le nom affiché par l'hyperviseur peut différer du hostname interne.

| Mode réseau | Communication typique | Point à retenir |
| --- | --- | --- |
| NAT | Sortie via traduction d'adresses | Une entrée depuis l'extérieur demande généralement une redirection |
| Bridged | VM participante du réseau local | Adressage et filtrage du LAN s'appliquent |
| Host-only | Hôte et VM sur un réseau privé | Pas d'accès Internet par défaut |
| Réseau interne | VM entre elles | Hôte non connecté directement par défaut |

Ces descriptions ne constituent pas une garantie de sécurité ; les règles de filtrage et la configuration réelle restent à vérifier.

```sh
hostname
whoami
ip a
sudo systemctl status ssh
ssh utilisateur@ADRESSE_VM
```

Les trois premières commandes permettent d'identifier la machine distante. `ssh localhost` teste le serveur local, sans prouver que le réseau entre machines fonctionne. Après restauration du snapshot, constater l'état réel du système ; arrêter un service n'est pas la même chose que restaurer un état antérieur.

### TP2 : VM IaaS et serveur web

Chaîne à comprendre : choisir image/région/taille → créer la VM → restreindre les accès réseau → se connecter en SSH → installer Nginx → vérifier le service et l'accès HTTP → contrôler les ressources restantes.

```sh
sudo apt update
sudo apt install -y nginx
sudo systemctl enable --now nginx
sudo systemctl status nginx --no-pager
curl -I http://localhost
```

Un service actif localement peut rester inaccessible depuis un navigateur à cause du pare-feu, du réseau ou d'une mauvaise adresse. Le TP demande SSH depuis l'IP autorisée et HTTP selon la règle de l'enseignante. Arrêter une VM peut laisser des disques, adresses ou snapshots facturables : vérifier les ressources effectivement créées.

Cette section résume les énoncés ; elle ne prétend pas qu'un nouveau déploiement cloud a été effectué pour rédiger cette fiche.

## TP3 et TP4 — Codespaces et OpenStack

### TP3 : environnement de développement GitHub Codespaces

Le sujet porte le titre « TP2 » mais est distribué comme TP3. Chaîne : créer un dépôt → ouvrir un Codespace 2 cœurs → explorer Linux (`whoami`, `hostname`, `uname -a`, `df -h`, `free -h`, `uptime`) → installer et lancer Nginx → exposer le port 80 par redirection de port → observer l'usage → arrêter ou supprimer le Codespace.

```sh
sudo apt-get update
sudo apt-get install -y nginx
sudo nginx
curl -I http://localhost
```

| Caractéristique cloud | Observation dans Codespaces |
| --- | --- |
| Libre-service à la demande | Création du Codespace sans intervention humaine |
| Accès réseau large | Éditeur et page Nginx accessibles depuis un navigateur |
| Mutualisation | Matériel, hyperviseur et réseau gérés par GitHub |
| Provisionnement rapide | Environnement prêt en quelques minutes ; type de machine modifiable |
| Service mesuré | Page de facturation : heures-cœur et Go-mois de stockage |

Le port redirigé reste **privé** sauf demande explicite. Un Codespace arrêté ne consomme plus de calcul, mais son stockage reste compté : supprimer ceux qui ne servent plus.

### TP4 : installation d'OpenStack avec DevStack

Sur Ubuntu Server 24.04 dédiée (recommandation de classe : 4 vCPU, 16 Go RAM, 80 Go disque, virtualisation imbriquée si possible) : mettre à jour le système → créer l'utilisateur `stack` avec sudo sans mot de passe → cloner DevStack → écrire `local.conf` → lancer `./stack.sh` en tant que `stack`, jamais avec sudo.

```sh
source openrc admin admin
openstack service list
openstack image list
openstack network list
```

| Composant | Rôle |
| --- | --- |
| Keystone | Identité et authentification |
| Nova | Instances de calcul |
| Neutron | Réseaux, sous-réseaux, routage, groupes de sécurité |
| Glance | Images de VM |
| Cinder | Volumes bloc |
| Horizon | Tableau de bord web (`http://<IP>/dashboard`) |
| Placement | Inventaire et allocation des ressources de calcul |

DevStack sert au développement et à l'enseignement, pas à la production : il modifie la configuration système et réseau.

## TD1 — Architecture, stockage et services

### Plateforme de commerce en ligne

Une architecture en couches sépare interface utilisateur, traitement métier et persistance. Le **back end** comprend les services côté serveur ; la logique métier et l'accès aux données en font partie, ce ne sont pas nécessairement quatre serveurs distincts.

| Couche / ressource | Proposition pour le cas du TD | Justification |
| --- | --- | --- |
| Front end | Interface web | Interaction avec les utilisateurs |
| Logique métier | Commandes et paiements | Règles et traitements applicatifs |
| Données structurées | Base relationnelle, telle que RDS dans l'exemple AWS | Relations, intégrité et transactions |
| Images | Stockage objet, tel que S3 dans l'exemple | Stockage et distribution de fichiers avec métadonnées |

Le besoin de 50 000 utilisateurs simultanés exige un dimensionnement et des mesures ; ce nombre seul ne permet pas de déduire une taille de VM. La disponibilité nécessite plusieurs instances, un routage vers les instances saines et une stratégie de reprise des données. Une sauvegarde permet une restauration ; elle ne remplace pas un basculement automatique.

Les microservices permettent de faire évoluer certains composants séparément, mais ajoutent échanges réseau et exploitation distribuée. Leur choix doit être justifié par les besoins et l'équipe ; plusieurs fonctions métier ne rendent pas un monolithe automatiquement inadapté.

### Ressources virtuelles et contention

Pour trois départements, une VM par département fournit une séparation logique sur le serveur physique. L'hyperviseur attribue et ordonnance les ressources. Un invité trop consommateur peut dégrader les autres : prévoir limites, réservations et surveillance adaptées. La panne du seul hôte reste un risque commun.

**Migration** : déplacer une VM vers un autre hôte. **Réplication** : maintenir une copie selon la stratégie prévue, utilisable notamment pour une reprise. Une copie ne reste pas synchronisée spontanément ; il faut un mécanisme de réplication.

### Stockage fichier, objet, bloc et VFS

| Notion | Fonction |
| --- | --- |
| Partage de fichiers | Accès à une arborescence avec un protocole et des droits |
| SMB / NFS | Protocoles de partage de fichiers, fréquemment associés à Windows / Unix mais pas exclusifs à ces OS |
| Stockage objet | Accès à des objets identifiés, avec données et métadonnées |
| Stockage bloc | Volumes vus comme blocs par un système, qui peut y créer un système de fichiers |
| VFS | Abstraction d'accès aux systèmes de fichiers au niveau du système d'exploitation |

Pour des postes Windows et Linux, vérifier le protocole, les clients, les identités et les permissions réellement compatibles. Dire seulement « virtualisation de fichiers » ne résout pas ces exigences. Un VFS n'est pas une garantie automatique de chemins réseau identiques après déplacement des fichiers.

Le stockage objet convient au scénario d'images proposé ; le choix final dépend aussi des applications et contraintes d'accès. Pour protéger les données, distinguer **accès non autorisé** (identités, autorisations, chiffrement) et **perte de données** (sauvegardes, versions, réplication et essais de restauration). Un pare-feu ou le chiffrement ne suffit pas à restaurer des données effacées.

### FaaS et traitement d'images

Le traitement événementiel peut suivre : dépôt de l'image dans un stockage → notification de création d'objet → fonction de traitement → résultat stocké. Le déclencheur cloud est l'événement configuré après le dépôt, pas le simple clic sur un bouton de l'interface.

Le modèle FaaS évite de gérer directement les serveurs d'exécution. Le coût dépend de la tarification du service, notamment invocations, durée et ressources, avec d'autres coûts possibles ; il n'est pas limité universellement au seul temps d'exécution. Le cold start peut ajouter de la latence ; une capacité préinitialisée, quand le service la propose, constitue un compromis de coût et de délai. Le TD ne fournit pas de tarifs à mémoriser.

### SOA, SOAP et REST

Des services Java, Python et Node.js peuvent coopérer grâce à des contrats d'interface et des formats/protocoles communs. Le couplage faible limite certaines dépendances ; il ne signifie pas absence de dépendances.

**SOAP** est un protocole de messages utilisant XML. **REST** est un style d'architecture fondé notamment sur des ressources et des interactions définies ; REST n'impose pas JSON, même si ce format est courant dans les exemples web.

Une panne de notification ne doit pas nécessairement arrêter un paiement, mais cela dépend de l'implémentation. Une notification asynchrone avec reprise et gestion des erreurs limite la propagation ; un appel synchrone mal géré peut au contraire bloquer le flux. L'indépendance annoncée dans un schéma ne suffit pas à garantir la résilience.

## TP7 — Pipeline CI/CD avec GitHub Actions et Docker

Le TP7 automatise la livraison de l'application Flask et Redis du TP6 : tests avec Pytest, construction de l'image Docker et publication sur GitHub Container Registry (GHCR) à chaque `push`.

### Mise en place

1. Créer un dépôt GitHub, relier le projet local (`git init`, `git add .`, `git commit`, `git remote add origin …`, `git branch -M main`, `git push -u origin main`) et vérifier les fichiers `app.py`, `requirements.txt`, `Dockerfile`, `docker-compose.yml`.
2. Ajouter `tests/test_app.py` et `pytest` dans `requirements.txt`. Le test remplace `incr` de Redis par une fonction qui renvoie 1 (`monkeypatch`), appelle la route `/` et vérifie le code 200 et le texte `Hello Unknown Student!` ; on isole ainsi le test de Redis. Lancer `python -m pytest -v`.
3. Créer `.github/workflows/ci-cd.yml`.

### Le workflow

| Élément | Rôle |
| --- | --- |
| `on: push` / `pull_request` sur `main` | Déclencheurs du workflow |
| Job `test` | Récupère le code, installe Python 3.11 et les dépendances, lance Pytest |
| Job `build-and-publish` | Se connecte à GHCR, construit l'image et la pousse |
| `needs: test` | Ce job attend le succès des tests |
| `if: github.event_name == 'push' && github.ref == 'refs/heads/main'` | Publier seulement sur un `push` vers `main` |
| `permissions: packages: write` | Autorise l'écriture de paquets avec `GITHUB_TOKEN` |
| Tags `latest` et `${{ github.sha }}` | Dernière version et version précise liée au commit |

Un **runner** est la machine qui exécute les jobs (`runs-on: ubuntu-latest`) ; un job regroupe des étapes (steps) qui s'exécutent dans l'ordre. `GITHUB_TOKEN` est un jeton fourni automatiquement au workflow. Le tag SHA permet de retrouver et redéployer exactement une version, alors que `latest` bouge à chaque publication.

### Récupérer et exécuter l'image

`docker pull ghcr.io/USERNAME/…:latest`, puis `docker run -d --name … -p 5000:5000 -e STUDENT_NAME="…" …`, `docker ps`, `docker logs` et le navigateur sur `http://localhost:5000`. Si le paquet est privé, `docker login ghcr.io` avec un jeton personnel ayant le droit de lecture ; ne jamais publier ce jeton. L'image seule ne démarre pas Redis : le compteur de visites du TP6 demande le service Redis connecté. GitHub Actions ne déploie pas l'application sur l'ordinateur local : il publie une image, que l'on déploie soi-même.

### Pièges et observation de l'échec

- Remplacer `firstname-lastname-cicd-lab` dans les deux tags par un identifiant en minuscules.
- Casser volontairement l'assertion, pousser, puis constater : le job `test` échoue, `build-and-publish` est ignoré, aucune nouvelle image n'est publiée. Restaurer l'assertion et pousser à nouveau pour retrouver un pipeline vert.
- Vérifier qu'aucun jeton ni identifiant n'est commité.
- Livraison continue : une version validée est prête à être publiée. Déploiement continu : elle est aussi mise en production automatiquement ; ici le pipeline s'arrête à la publication de l'image.

## TP8 — Terraform, Ansible et Kubernetes

Le TP8 réutilise l'application Flask et Redis et le Dockerfile du TP7. Terraform gère des ressources Docker locales (aucun compte cloud payant), Ansible exécute une tâche locale, Kubernetes est une introduction guidée.

### Terraform avec le provider Docker

Préparer `tp8-iac/` avec `app.py`, `requirements.txt`, `Dockerfile` et un sous-dossier `terraform/`. Dans `main.tf`, déclarer le provider `kreuzwerker/docker` (version `~> 3.0`) puis :

| Ressource | Rôle |
| --- | --- |
| `docker_network.app_network` | Réseau `tp8-app-network` |
| `docker_image.flask_image` | Construit `flask-redis-iac:1.0` depuis le dossier parent (`context = ".."`) |
| `docker_container.redis` | Conteneur `redis:7-alpine` sur le réseau |
| `docker_container.flask` | Conteneur Flask, port 5000 publié, variable `STUDENT_NAME`, `depends_on` Redis |

Le conteneur Flask joint Redis par son nom d'hôte `redis` sur le réseau Docker, pas par `localhost` : chaque conteneur a son propre `localhost`.

Commandes, dans l'ordre : `terraform init`, `terraform validate`, `terraform plan` (relire les ressources prévues et ne pas appliquer si elles sont inattendues), `terraform apply` (confirmer par `yes`), puis `docker ps`, `docker network ls`, `http://localhost:5000` et `docker logs tp8-flask`. Docker Desktop doit tourner.

### Cycle de vie et état

- `terraform state list` et `terraform state show docker_container.flask` montrent ce que Terraform suit. Le fichier `terraform.tfstate` ne doit être ni édité à la main ni publié.
- Changer le port externe de 5000 à 8080 puis relancer `plan` et `apply` : Terraform compare configuration et état et ne modifie que ce qui diffère. Le port interne reste 5000, c'est celui du conteneur.
- `terraform destroy` supprime les ressources gérées (conteneurs, réseau), pas les fichiers sources. Vérifier avec `docker ps -a` et `docker network ls` et mesurer l'impact avant de confirmer.

### Ansible

Installer avec `python -m pip install ansible` (nœud de contrôle sous Linux ou macOS ; sous Windows, WSL ou une machine virtuelle Linux). Le playbook `configure.yml` utilise `hosts: localhost`, `connection: local`, le module `file` pour créer `./deployment` et le module `copy` pour créer `README.txt`. Exécution : `ansible-playbook configure.yml`, puis vérification du dossier et du fichier.

### Kubernetes (si un cluster local existe)

Avec Docker Desktop Kubernetes ou Minikube : `minikube start`, `kubectl get nodes` (un nœud `Ready`), `kubectl cluster-info`. Le fichier `nginx-deployment.yaml` déclare un Deployment `tp8-nginx` de 2 réplicas avec `nginx:1.27`. Appliquer avec `kubectl apply -f`, vérifier avec `kubectl get deployments` et `kubectl get pods`, passer à 3 réplicas, réappliquer et constater un Pod de plus, puis `kubectl delete -f`. Sans cluster local, étudier le YAML et répondre aux questions ; ne pas payer un service cloud pour ce TP.

### Rôle de chaque outil

| Outil | Responsabilité principale |
| --- | --- |
| GitHub Actions | Tester, construire et publier automatiquement |
| Docker | Empaqueter et exécuter l'application en conteneurs |
| Terraform | Provisionner l'infrastructure de façon déclarative |
| Ansible | Configurer les systèmes et automatiser des tâches |
| Kubernetes | Orchestrer les conteneurs : déploiement, mise à l'échelle, reprise |
| GHCR | Stocker les images publiées |

L'IaC prépare l'infrastructure, l'orchestration gère les conteneurs en fonctionnement ; Terraform ne remplace pas Kubernetes et Ansible ne remplace pas Terraform, car leurs rôles diffèrent. Le CI/CD de TP7 produit l'image, le TP8 prépare et gère l'environnement qui la fait tourner.

Rendu du TP7 et du TP8 : un rapport PDF (réponses, commandes expliquées, description du workflow ou des ressources, comparaison des outils, conclusion), des captures des étapes principales et le dossier du projet.

## Révision active — Pratique

5. **Pourquoi comparer curl local et accès navigateur distant ?** Ils ne testent pas le même chemin réseau.
6. **Pourquoi la publication de l'image est-elle ignorée quand un test échoue ?** Le job de publication dépend du job `test` (`needs: test`), qui n'a pas réussi.
7. **Pourquoi taguer l'image avec le SHA du commit en plus de `latest` ?** Le SHA désigne une version précise et retrouvable ; `latest` change à chaque publication.
8. **Que compare `terraform plan` ?** La configuration et l'état connu, pour montrer les changements avant `apply`.
9. **Pourquoi le port interne reste-t-il 5000 quand l'externe passe à 8080 ?** L'application écoute sur 5000 dans le conteneur ; seul le port publié sur l'hôte change.
