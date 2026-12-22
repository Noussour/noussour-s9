# DevOps et Cloud Computing — Résumé des cours

Mise à jour du 22 décembre 2026. Définitions, raisonnements et exemples des cours. Les exercices, commandes et comptes rendus pratiques sont réunis dans [le résumé TD/TP](resumer-tp.md).

## Chapitre 1 — Principes de virtualisation

### Définition et vocabulaire

La **virtualisation** représente une ressource informatique sous une forme logique, découplée de certains détails physiques. Un même hôte peut ainsi exécuter plusieurs machines virtuelles isolées, chacune avec son système invité.

| Terme | Signification |
| --- | --- |
| Hôte, host | Machine qui fournit les ressources physiques |
| Invité, guest | Système exécuté dans une VM |
| Hyperviseur | Couche qui crée, exécute et gère les VM et leurs ressources |
| vCPU | Ressource de processeur présentée à l'invité |
| Disque virtuel | Support logique de stockage de l'invité |
| Snapshot | État conservé à un instant, utile pour un retour en arrière |

Chaîne conceptuelle : **matériel → hyperviseur → matériel virtuel → OS invité → applications**. L'abstraction ne permet pas pour autant d'exécuter sans contrainte n'importe quel OS sur n'importe quelle architecture.

### Objectifs et limites

La consolidation augmente l'utilisation de serveurs auparavant peu chargés. Elle peut réduire matériel, énergie et espace, et facilite création d'environnements, tests, migration et reprise. Les gains chiffrés d'une présentation sont des illustrations, pas une garantie pour tout déploiement.

L'isolation réduit les interférences entre invités, mais plusieurs VM restent dépendantes d'un même hôte. Sa panne peut toucher toutes ses VM ; il faut une architecture adaptée pour la continuité de service. Un snapshot n'est pas une sauvegarde indépendante complète.

### Types d'hyperviseurs


![Hyperviseurs de type 1 et 2, et conteneurs](figures/devops-hyperviseurs.png)

| Critère | Type 1, bare metal | Type 2, hosted |
| --- | --- | --- |
| Position | Directement au niveau matériel / noyau de virtualisation | Application d'un OS hôte |
| Usage classique | Infrastructure de production et centres de données | Poste personnel, développement et laboratoire |
| Exemples du cours | ESXi, Hyper-V, Xen, KVM | VirtualBox, VMware Workstation |
| Point de vigilance | Administration et capacité de l'hôte | Couche hôte supplémentaire et concurrence avec ses applications |

Le classement décrit une architecture. Il ne faut pas conclure qu'un type 1 sera plus rapide pour toute charge dans toute configuration. Les détails d'intégration varient selon le produit.

## Chapitre 1 — Conteneurs, domaines et performance

### VM et conteneurs

| Aspect | Machine virtuelle | Conteneur |
| --- | --- | --- |
| Unité isolée | Matériel virtuel avec OS invité | Processus et environnement logiciel |
| Noyau | Propre à l'invité | Partagé avec l'hôte d'exécution |
| Poids et démarrage | Généralement plus importants | Généralement plus légers et rapides |
| Usage | OS différents, isolation de machines | Déploiement d'applications et dépendances |

Un conteneur n'est pas simplement une petite VM avec son propre noyau. Une VM peut aussi héberger un moteur de conteneurs. Le choix suit les contraintes de compatibilité, d'isolation, d'exploitation et de densité.

### Domaines de virtualisation

- **Serveur** : plusieurs rôles logiques partagent un matériel.
- **Bureau** : environnement de travail accessible à distance et administré centralement.
- **Réseau** : commutateurs, routeurs ou fonctions réseau logiques.
- **Stockage** : volumes logiques construits au-dessus de supports physiques.
- **Application** : environnement isolé et gestion des dépendances.

### Surcoûts et optimisation

Le surcoût vient notamment de l'ordonnancement des vCPU, des E/S, de la gestion mémoire et des changements de contexte. Il faut mesurer la charge réelle plutôt que multiplier arbitrairement les ressources virtuelles.

| Technique citée | But |
| --- | --- |
| Assistance matérielle VT-x / AMD-V | Faciliter l'exécution virtualisée |
| Pilotes paravirtualisés | Réduire le coût des E/S virtuelles |
| Ballooning | Ajuster la mémoire récupérable des invités |
| CPU pinning | Contrôler l'affectation aux cœurs |
| SR-IOV | Fournir un accès optimisé à certaines fonctions matérielles réseau |

La chronologie utile est mainframes → virtualisation x86 → plateformes d'entreprise et cloud → conteneurs. Les dates et conditions commerciales parfois contradictoires du support ne sont pas utilisées comme faits à apprendre.

## Chapitre 2 — Systèmes distribués et cloud

### Le cloud s'appuie sur la distribution

Un système distribué réunit des machines indépendantes qui coordonnent leurs actions par messages. On recherche partage, extension de capacité, proximité géographique et continuité de service. La distribution crée aussi des difficultés de coordination, cohérence des répliques et pannes partielles.

| Architecture | Principe | Limite à comprendre |
| --- | --- | --- |
| Client-serveur | Clients consommateurs, serveur fournisseur | Un serveur unique peut devenir un point de panne ou un goulot |
| Pair-à-pair | Un nœud peut fournir et consommer | Coordination et découverte plus complexes |
| SOA | Services exposés via des interfaces et protocoles | Contrats et dépendances doivent rester maîtrisés |

La SOA recherche couplage faible, réutilisation et interopérabilité. Dans le schéma du cours : le fournisseur publie, un registre permet la découverte, puis le consommateur invoque le service. Un objet expose des méthodes ; un composant regroupe des fonctions réutilisables ; un service expose une capacité accessible en réseau.

### Définition et cinq caractéristiques

Le **cloud computing** donne un accès réseau à un ensemble de ressources configurables, provisionnées et libérées à la demande avec un effort de gestion limité.

| Caractéristique | Sens | Exemple pédagogique |
| --- | --- | --- |
| Libre-service à la demande | Le client demande ses ressources par console ou API | Créer une VM |
| Accès réseau étendu | Accès par mécanismes réseau usuels | Utiliser HTTPS ou SSH |
| Mutualisation | Ressources physiques partagées entre clients | Infrastructure multi-tenant |
| Élasticité rapide | Adapter les ressources à la variation de charge | Ajouter puis retirer des instances |
| Service mesuré | Quantifier l'utilisation | Heures de VM, stockage ou trafic |

La **scalabilité** concerne la capacité à supporter une charge croissante ; l'**élasticité** adapte la capacité aux variations, dans les deux sens. L'automatisation nécessite une configuration : créer une VM ne prouve pas qu'un autoscaling est actif.

## Chapitre 2 — Déploiement et modèles de service

### Public, privé, hybride et communautaire

| Modèle | Organisation | Compromis principal |
| --- | --- | --- |
| Public | Services d'un fournisseur accessibles à une clientèle large | Facilité de provisionnement, dépendance au fournisseur |
| Privé | Usage exclusif d'une organisation | Contrôle, mais exploitation et capacité à financer |
| Hybride | Association de clouds distincts reliés pour des usages coordonnés | Flexibilité avec complexité d'intégration |
| Communautaire | Plusieurs organisations ayant des exigences communes | Partage des coûts et gouvernance commune |

Une infrastructure privée n'est pas automatiquement plus sûre ; l'exploitation, les identités et les configurations comptent. Un cloud n'est pas simplement un serveur distant : les caractéristiques de service doivent être considérées.

### Répartition des responsabilités


![Qui gère quoi : sur site, IaaS, PaaS et SaaS](figures/devops-modeles-service.png)

| Modèle | Le client gère surtout | Le fournisseur prend en charge surtout |
| --- | --- | --- |
| Sur site | Toute la pile | Pas de délégation cloud par défaut |
| IaaS | OS invité, mises à jour, applications, données et règles d'accès | Matériel, infrastructure physique et couche de virtualisation |
| PaaS | Code, données et configuration applicative | Infrastructure, OS et environnement de plateforme selon l'offre |
| SaaS | Usage, comptes, configuration et gouvernance des données | Application et pile de service selon le contrat |

Exemples du cours : VM cloud pour IaaS, plateforme d'hébergement applicatif pour PaaS, application collaborative en ligne pour SaaS. La délégation ne supprime pas toutes les responsabilités du client. La sauvegarde, l'accès et la récupération doivent être prévus explicitement.

Les avantages attendus sont rapidité de mise à disposition, souplesse et investissement initial réduit. Les contraintes incluent coûts récurrents, dépendance réseau, sécurité, localisation des données et difficulté de migration. Les prix et les offres gratuites doivent être vérifiés au moment d'un déploiement ; aucun tarif n'est supposé ici.

## Chapitre 2 — Edge, fog et infrastructure physique

### Où traiter les données ?

| Niveau | Emplacement | Utilité |
| --- | --- | --- |
| Edge | Objet ou ressource proche de la source | Réponse locale, réduction des transmissions |
| Fog | Nœuds intermédiaires et passerelles | Agrégation et coordination de proximité |
| Cloud | Infrastructure distante mutualisée | Stockage massif, analyses et vision globale |

Exemple : une caméra filtre localement, une passerelle agrège plusieurs flux, le cloud conserve des historiques. Les délais réels dépendent du réseau et de l'implémentation ; une appellation ne suffit pas à garantir une latence.

### Du serveur au centre de données

Un serveur est aussi un rôle de service, pas seulement un format de boîtier. Les tours conviennent à de petits environnements ; les serveurs rack favorisent la densité ; les blades partagent un châssis et certaines ressources.

Un rack standard se décrit notamment en unités U : **1 U = 1,75 pouce = 44,45 mm** de hauteur. Le châssis accueille des modules ; le cluster associe des nœuds ; le centre de données rassemble calcul, stockage, réseau et infrastructure d'exploitation.

| Infrastructure | Rôle |
| --- | --- |
| Réseau | Commutateurs, routeurs, pare-feu et interconnexion |
| Refroidissement | Maîtriser la température et les flux d'air |
| UPS | Maintenir temporairement l'alimentation lors d'une coupure |
| PDU | Distribuer l'énergie aux équipements |
| Exploitation | Surveillance, maintenance, remplacement et gestion des incidents |

Des centres géographiquement répartis peuvent rapprocher les services des utilisateurs et limiter certains risques de panne. Cette répartition nécessite une architecture de données et de reprise appropriée.

Le plan du chapitre annonce des thèmes supplémentaires sur adoption, SLA et multi-cloud ; le PDF présent développe surtout les sections résumées ci-dessus. Ces thèmes annoncés ne sont pas traités ici comme des chapitres détaillés déjà disponibles.

## Chapitre 3 — Architecture du cloud

### Front end et back end

| Partie | Contenu | Rôle |
| --- | --- | --- |
| Front end | Terminal client, navigateur ou application, interface (portail, SaaS) | Permettre à l'utilisateur d'accéder aux services |
| Back end | Infrastructure physique, hyperviseurs (VMware, KVM), plateforme de gestion (OpenStack), stockage, sécurité et sauvegarde | Gérer les ressources, exécuter la logique métier, protéger les données |

L'architecture vise des solutions évolutives, fiables, sécurisées et économiques : redondance et tolérance aux pannes pour la disponibilité, réduction des dépenses d'investissement en matériel.

### Quatre briques d'architecture

| Brique | Principe | Exemple cloud |
| --- | --- | --- |
| N-Tiers | Couches présentation, logique métier, données ; séparation des responsabilités | Front sur S3/CloudFront, logique sur Lambda/EC2, données sur RDS/BigQuery |
| Machines virtuelles | Émulation logicielle d'un ordinateur : OS hôte, hyperviseur, OS invité | Isolation, portabilité, mutualisation |
| Virtualisation de fichiers | Découpler l'accès aux fichiers du stockage physique ; vue unifiée (VFS) | Dropbox, Google Drive, S3 |
| SOA | Services indépendants, faiblement couplés, réutilisables, communiquant par API | Utilisateur, produit, commande, notification d'un site e-commerce |

Chaque niveau N-Tiers peut évoluer indépendamment, ce qui simplifie les mises à jour et isole les pannes.

### SOA : caractéristiques et protocoles

- **Couplage faible** : un service ne dépend pas de l'implémentation des autres.
- **Communication par API** : REST, gRPC, GraphQL, SOAP.
- **Réutilisabilité** et **indépendance technologique** : chaque service peut utiliser son propre langage.
- Avantages annoncés : déploiement rapide, mise à l'échelle ciblée, résilience, mise à jour d'un seul service.

### Serverless et FaaS

Le développeur écrit des **fonctions** exécutées seulement en réponse à un événement (dépôt de fichier, modification de base, requête HTTP, message en file). Le fournisseur crée, exécute, met à l'échelle et arrête les ressources. Facturation **pay-as-you-go** : seule la durée d'exécution du code est payée, contre la durée de fonctionnement d'un serveur classique.

| Fournisseur | Service |
| --- | --- |
| AWS | Lambda |
| Azure | Azure Functions |
| Google Cloud | Cloud Functions / Cloud Run |
| Open source | OpenFaaS, OpenWhisk, Knative |

Limite à connaître (TD1) : la latence de démarrage à froid ; la concurrence provisionnée garde des environnements prêts.

## Chapitre 5 — DevOps et contrôle de version avec Git

![Les quatre zones et le flux de Git](figures/devops-git-zones.png)

### Culture, cycle et automatisation

DevOps relie développement et exploitation par responsabilité partagée, automatisation, mesure et retour rapide. La chaîne présentée va de la planification au code, build, tests, release, déploiement, exploitation et surveillance. L'intégration continue (CI) automatise l'intégration fréquente, le build et les vérifications. La livraison continue maintient une version prête au déploiement ; le déploiement continu automatise aussi la mise en production. Ces notions sont liées mais distinctes.

IaC décrit l'infrastructure dans des fichiers versionnés. La surveillance recueille métriques et journaux et soutient alertes et investigation. DevSecOps intègre les vérifications de sécurité tout au long du cycle : analyse statique, dépendances, secrets, images et contrôle d'accès. L'automatisation ne remplace pas la revue des changements ni la protection des secrets.

### Git : objets, zones et historique

Git est un système distribué de contrôle de version ; GitHub est une plateforme d'hébergement et de collaboration. Chaque clone possède l'historique local et un dépôt distant sert de point partagé. Les objets Git comprennent les blobs (contenu), les trees (arborescence) et les commits (snapshot, parent et métadonnées) ; des références comme les branches donnent des noms mobiles à des commits.

```text
Répertoire de travail → index (staging) → dépôt local → dépôt distant
         git diff          git add       git commit       git push
```

`git status` montre l'état des fichiers ; `git diff` compare répertoire et index ; `git diff --staged` compare index et dernier commit ; `git log --oneline` parcourt l'historique. Sélectionner avec `git add` des changements cohérents puis créer un commit au message précis. Un commit décrit un snapshot du projet, pas seulement un fichier.

### Branches et collaboration

Une branche est un pointeur vers un commit. Elle isole une fonctionnalité ou correction avant l'intégration par `git merge`. Un conflit apparaît lorsque Git ne peut pas choisir entre changements concurrents : éditer les marqueurs, vérifier le résultat, ajouter les fichiers résolus puis achever la fusion.

`git fetch` télécharge les données distantes sans intégrer ; `git pull` récupère puis intègre dans la branche active ; `git push` publie les commits locaux. Vérifier l'état et la branche avant intégration ou publication. `git revert` crée un commit qui inverse un précédent ; `git restore` peut abandonner des changements locaux ; `git reset --hard` peut détruire du travail non commité.

Les pull requests offrent un espace de revue avant fusion. Vérifier l'objectif, les tests, les effets et les conflits. Les chiffres comparatifs de fréquence de déploiement affichés dans les diapositives sont des statistiques datées, pas une garantie pour chaque équipe.

## Chapitre 7 — Intégration et livraison continues (CI/CD)

La **CI/CD** automatise le chemin du code depuis le poste du développeur jusqu'à la production : construire, tester et livrer. Objectifs : supprimer les tâches répétitives, détecter les erreurs tôt, améliorer la qualité, réduire le temps de déploiement et livrer plus souvent et plus sûrement.

| Pratique | But principal | Mise en production |
| --- | --- | --- |
| Intégration continue (CI) | Intégrer et tester souvent le code | Pas nécessairement |
| Livraison continue (Delivery) | Préparer une version toujours déployable | Approbation humaine en général |
| Déploiement continu (Deployment) | Publier automatiquement chaque changement validé | Automatique |

En **CI**, les développeurs intègrent fréquemment leurs changements dans un dépôt partagé ; chaque intégration récupère le code, installe les dépendances, construit, teste et contrôle la qualité.

### Le pipeline et ses déclencheurs

Étapes : **Source** (récupérer le code), **Build** (compiler ou préparer), **Test**, **Package** (artefact déployable), **Release** (préparer le déploiement), **Deploy** (installer dans l'environnement cible), **Monitor** (observer performances et erreurs).

Déclencheurs courants : push, pull request, fusion, planification (schedule) et lancement manuel.

```yaml
on:
  push:
    branches: [main]
```

| Outil | Usage visé | Prise en main |
| --- | --- | --- |
| GitHub Actions | Utilisateurs de GitHub, offre gratuite puis payante | Facile |
| Jenkins | Installations sur mesure, libre et gratuit | Difficile |
| GitLab CI/CD | Solution tout-en-un | Moyenne |
| Azure DevOps | Écosystème Microsoft | Moyenne |
| AWS CodePipeline | Écosystème AWS, paiement à l'usage | Moyenne |

CircleCI est aussi cité.

### GitHub Actions

Un **workflow** est un processus automatisé, déclenché par un **événement**, composé de **jobs** ; chaque job enchaîne des **steps** sur un **runner** (la machine d'exécution) et peut réutiliser des **actions**. Les fichiers YAML sont dans `.github/workflows/`.

```yaml
name: Python CI
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
      - name: Set up Python
        uses: actions/setup-python@v5
        with:
          python-version: '3.11'
      - name: Install dependencies
        run: pip install -r requirements.txt
      - name: Run tests
        run: python -m pytest
```

`uses` appelle une action réutilisable, `run` exécute une commande shell.

### Tests automatisés

| Test | Vérifie |
| --- | --- |
| Unitaire | Une fonction ou un composant isolé ; rapide, exécuté en premier, un échec bloque le pipeline |
| Intégration | Les échanges entre composants (base de données, API, services) |
| Système ou bout en bout | L'application complète, des parcours utilisateur ; plus lent |
| Régression | Que les fonctions existantes marchent encore après une modification |

Le cours ajoute les analyses de sécurité (SonarQube par exemple) et les tests de charge. Automatiser le déploiement sans tests revient à déployer automatiquement du code peut-être cassé.

### Docker, registre et surveillance

Docker construit automatiquement les images, assure un environnement identique, empaquette l'application avec ses dépendances et rend les déploiements reproductibles. Un **registre de conteneurs** stocke et distribue les images : Docker Hub, GHCR, Amazon ECR, Azure ACR. La **surveillance continue** après déploiement détecte erreurs, problèmes de performance, consommation de ressources, indisponibilité et incidents de sécurité.

| Bénéfices | Difficultés |
| --- | --- |
| Livraison plus rapide, erreurs détectées tôt, moins d'opérations manuelles, déploiements cohérents, meilleure collaboration | Configuration initiale, besoin de tests fiables, maintenance du pipeline, protection des secrets, coûts d'infrastructure |

### Architecture complète et DevSecOps

1. Un développeur modifie une application Flask et pousse le code sur GitHub.
2. GitHub Actions lance le pipeline, construit et teste.
3. En cas d'échec, le développeur est averti ; sinon une image Docker est créée et stockée dans un registre.
4. L'image est déployée, puis la surveillance contrôle l'application.

Le **DevSecOps** déplace la sécurité vers le début du pipeline : les contrôles s'exécutent automatiquement et une vulnérabilité détectée doit faire échouer le pipeline.

## Chapitre 8 — Infrastructure as Code

### Pourquoi décrire l'infrastructure par du code

À la main, un administrateur crée le serveur, installe Python et Flask, règle le réseau et la sécurité puis déploie l'application : c'est lent, difficile à reproduire et source d'erreurs. L'**Infrastructure as Code (IaC)** décrit au contraire l'infrastructure (machines virtuelles, réseaux, stockage, bases de données) dans des fichiers lisibles par une machine, versionnés avec Git. On gagne en automatisation, cohérence entre environnements, rapidité, réutilisation, traçabilité des changements et passage à l'échelle.

| Approche manuelle | Infrastructure as Code |
| --- | --- |
| Configuration à la main, longue | Configuration définie dans le code, répétable |
| Plus d'erreurs humaines | Plus de cohérence |
| Difficile à reproduire | Facile à reproduire |
| Changements difficiles à suivre | Changements versionnés |

### Déclaratif ou impératif

Une description **déclarative** dit *ce qui est voulu* (« trois machines virtuelles ») ; l'outil calcule les opérations pour atteindre cet état final. Une description **impérative** dit *comment faire*, étape par étape (créer la machine, installer l'OS, installer et démarrer le serveur web), comme un script shell. Terraform est l'exemple déclaratif du cours, les scripts shell l'exemple impératif.

| Outil | Rôle principal | Langage |
| --- | --- | --- |
| Terraform | Créer et gérer l'infrastructure | HCL |
| Ansible | Configurer les systèmes | YAML (playbooks) |
| CloudFormation | Infrastructure AWS | YAML ou JSON |
| Pulumi | Créer l'infrastructure | Langages de programmation (Python, TypeScript, Go) |

### Terraform

Terraform, outil open source de HashiCorp, décrit les ressources en HCL dans des fichiers `.tf` : `main.tf` (ressources), `variables.tf` (entrées), `outputs.tf` (sorties), `providers.tf` (fournisseurs). Ses composants sont la configuration, le **core** (compare l'état voulu à l'état connu et déduit les changements), les **providers** (plugins vers AWS, Azure, Google Cloud, Docker, etc.), les **resources** et le **fichier d'état**.

```hcl
resource "local_file" "example" {
  filename = "hello.txt"
  content  = "Hello from Terraform!"
}
```

`resource` déclare une ressource, `local_file` est son type, `example` son nom dans la configuration. Une `variable` avec valeur par défaut rend la configuration réutilisable, et un `output` affiche une information après l'application.

Flux de travail standard :

| Étape | Commande | Effet |
| --- | --- | --- |
| Écrire | — | Décrire l'infrastructure voulue |
| Initialiser | `terraform init` | Télécharge les providers |
| Valider | `terraform validate` | Vérifie la syntaxe et la structure |
| Planifier | `terraform plan` | Montre les changements prévus |
| Appliquer | `terraform apply` | Exécute les changements |
| Détruire | `terraform destroy` | Supprime les ressources gérées, selon le provider |

Le fichier d'état, par défaut `terraform.tfstate`, associe chaque ressource de la configuration à un objet réel et permet de calculer ce qui a changé. Il peut contenir des informations sensibles : ne pas le publier, envisager un stockage distant sécurisé et le manipuler avec précaution.

### Ansible

Après Terraform, les serveurs existent mais ne sont pas forcément prêts : il faut installer les paquets, configurer les services, préparer l'environnement. Ansible automatise ces tâches (paquets, utilisateurs, services, fichiers, démarrage et arrêt) avec des **playbooks** YAML. Ses éléments : le **nœud de contrôle** (où Ansible s'exécute), les **nœuds gérés**, l'**inventaire** (liste des hôtes), les **playbooks** et les **modules** qui font le travail.

```yaml
- name: Configure Web Server
  hosts: webservers
  become: true
  tasks:
    - name: Install Nginx
      ansible.builtin.package: { name: nginx, state: present }
    - name: Start Nginx
      ansible.builtin.service: { name: nginx, state: started, enabled: true }
```

`hosts` désigne les machines visées, `become` demande une élévation de privilèges, et les modules décrivent un état (« installé », « démarré ») plutôt qu'une commande.

| Terraform | Ansible |
| --- | --- |
| Provisionne l'infrastructure | Gère la configuration |
| Crée des ressources | Configure des systèmes existants |
| HCL, providers | YAML, modules |
| Suit l'état de l'infrastructure | Exécute des tâches de configuration |
| Exemple : créer une VM | Exemple : installer Nginx |

Les deux se complètent : Terraform crée les machines, Ansible les configure.

### Avantages, difficultés et bonnes pratiques

Avantages : automatisation, déploiement rapide, cohérence, réutilisation, traçabilité, mise à l'échelle, meilleure collaboration. Difficultés : apprentissage des outils, une erreur de configuration peut toucher plusieurs ressources, la gestion de l'état se complique, les secrets sont à protéger, les changements demandent des tests, certaines ressources exigent une intervention manuelle.

Bonnes pratiques : configuration dans Git, variables plutôt que valeurs en dur, validation avant application, relecture du plan, protection des secrets et de l'état, modules réutilisables, tests, contrôle d'accès et approbation, éviter de détruire inutilement des ressources de production.

## Chapitre 8 — Automatisation et orchestration

### Automatisation et CI/CD

L'automatisation exécute sans intervention manuelle des tâches répétitives : tester le code, construire les images Docker, les publier dans un registre, déployer, surveiller. La gestion de configuration maintient les systèmes dans un état voulu et cohérent (logiciels, fichiers de configuration, utilisateurs et droits, services).

La CI intègre automatiquement les changements de code et lance les tests. La livraison continue prépare un logiciel validé, prêt à être publié. Le déploiement continu publie automatiquement les changements validés en production.

L'IaC peut passer par le même pipeline : un développeur modifie les fichiers Terraform, les pousse sur Git, le pipeline démarre, Terraform valide puis génère un plan, le plan est relu et approuvé, puis Terraform applique les changements. On obtient des changements contrôlés et des environnements cohérents.

| Automatisation | Orchestration |
| --- | --- |
| Exécute des tâches automatiquement | Coordonne plusieurs tâches ou ressources |
| Porte sur des opérations ou des flux isolés | Porte sur la coordination d'ensemble |
| Exemple : construire une image Docker | Exemple : gérer plusieurs conteneurs applicatifs |

### Orchestration de conteneurs et Kubernetes

Quand une application a besoin de nombreux conteneurs, les démarrer à la main, relancer ceux qui tombent ou les multiplier devient ingérable. L'orchestration déploie, met à l'échelle, redémarre, fait communiquer les services et maintient l'**état voulu**.

Kubernetes (K8s) est une plateforme open source d'orchestration. Son architecture a deux parties : le **plan de contrôle** (API Server, Scheduler, Controller Manager) qui décide de l'état voulu, et les **nœuds de travail** (Kubelet, runtime de conteneurs) qui exécutent les charges.

| Concept | Rôle |
| --- | --- |
| Cluster | Ensemble de machines gérées par Kubernetes |
| Node | Une machine du cluster |
| Pod | Plus petite unité déployable, un ou plusieurs conteneurs |
| Deployment | Définit et maintient le nombre voulu de réplicas |
| Service | Accès stable à un ensemble de Pods |

Un Deployment avec `replicas: 3` demande trois Pods de l'application ; si l'un échoue, Kubernetes en crée un autre pour revenir à l'état voulu.

| Docker Compose | Kubernetes |
| --- | --- |
| Gère une application multi-conteneurs | Orchestre des applications conteneurisées |
| Souvent sur un seul hôte Docker | Conçu pour la gestion en cluster |
| Configuration simple | Architecture plus avancée |
| Développement et petits déploiements | Déploiements plus grands et distribués |

### Tout relier

Chaque famille d'outils répond à une question : l'IaC prépare l'environnement (Terraform crée l'infrastructure, Ansible configure les systèmes), l'automatisation construit et livre l'application (CI/CD, par exemple GitHub Actions), l'orchestration gère l'application en fonctionnement (Kubernetes : déploiement, mise à l'échelle, reprise).

| Concept | Question | Outil d'exemple |
| --- | --- | --- |
| Infrastructure as Code | Comment créer l'infrastructure par le code ? | Terraform |
| Gestion de configuration | Comment configurer les systèmes ? | Ansible |
| Automatisation | Comment exécuter des tâches automatiquement ? | GitHub Actions |
| Orchestration de conteneurs | Comment gérer de nombreux conteneurs ? | Kubernetes |

Cas du cours : une application Flask avec Redis sur deux machines virtuelles, un réseau, un stockage et un serveur web. Terraform crée les machines, le réseau et le stockage ; Ansible installe et configure les logiciels ; Docker empaquette et exécute l'application ; le CI/CD automatise build, tests et déploiement. Le résultat est un déploiement automatisé et reproductible.

## Révision active — Cours

1. **Une VM suffit-elle à faire un cloud ?** Non, considérer aussi les caractéristiques de service.
2. **Quel modèle laisse l'OS invité au client ?** IaaS.
3. **Quel mode pour une VM directement adressable sur le LAN ?** Bridged, sous réserve du réseau et du filtrage.
4. **Pourquoi distinguer snapshot et sauvegarde ?** Un état de retour local ne couvre pas tous les scénarios de perte de l'hôte ou du stockage.
6. **Que signifie élasticité dans les deux sens ?** Ajouter des ressources puis les libérer lorsque la demande baisse.
7. **Une sauvegarde garantit-elle la continuité immédiate après une panne ?** Non : elle doit être distinguée de la redondance et du basculement.
8. **REST implique-t-il JSON ?** Non, c'est un style architectural ; plusieurs représentations sont possibles.
9. **Un service de notification en panne bloque-t-il toujours le paiement ?** Cela dépend des dépendances et de la gestion des erreurs.
10. **Quelle différence entre déclaratif et impératif ?** Le déclaratif décrit l'état voulu et laisse l'outil trouver les opérations ; l'impératif donne la suite d'opérations à exécuter.
11. **Terraform peut-il remplacer Ansible ?** Ils ont des rôles différents : Terraform provisionne l'infrastructure, Ansible configure les systèmes. Ils se combinent.
12. **Pourquoi ne pas publier `terraform.tfstate` ?** Il décrit l'infrastructure gérée et peut contenir des valeurs sensibles.
13. **Quelle différence entre automatisation et orchestration ?** L'une exécute des tâches, l'autre coordonne plusieurs tâches ou conteneurs vers un état voulu.
14. **Que fait Kubernetes si un Pod du Deployment tombe ?** Il en crée un autre pour retrouver le nombre de réplicas demandé.
15. **Livraison continue ou déploiement continu ?** La livraison garde une version prête et demande en général une approbation ; le déploiement publie automatiquement.
16. **Workflow, job, step et runner ?** Le workflow contient des jobs, chaque job des steps, exécutés sur un runner.
17. **Pourquoi les tests unitaires d'abord ?** Ils sont les plus rapides et bloquent tôt le pipeline en cas d'échec.
