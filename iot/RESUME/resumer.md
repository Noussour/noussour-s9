# Internet of Things — Résumé des cours

Mise à jour du 20 décembre 2026. Définitions, raisonnements et exemples des cours. Les exercices, commandes et comptes rendus pratiques sont réunis dans [le résumé TD/TP](resumer-tp.md).

## Chapitre 1 — Définition, objets et chaîne de valeur

### Définir l'IoT

L'**Internet des objets** relie des objets physiques identifiables, dotés de capacités de mesure, de traitement et de communication, à des services qui exploitent leurs données ou commandent leurs actions. L'IoT est un concept et un écosystème, pas un appareil ou une technologie radio unique.

Trois visions se complètent : **Things** identifie les objets, **Internet** les relie et **Semantic** donne un sens partagé à leurs données. Une mesure sans identité, unité ou contexte peut être difficile à interpréter.

| Bloc | Fonction | Exemple |
| --- | --- | --- |
| Capteur / actionneur | Mesurer / agir | Humidité du sol / vanne |
| Calcul et mémoire | Exécuter le firmware et traiter | Microcontrôleur |
| Communication | Échanger des données et commandes | Radio ou interface filaire |
| Alimentation | Fournir l'énergie | Batterie, secteur ou énergie récupérée |

Le firmware est le logiciel de l'objet. Un objet connecté peut échanger ; un objet dit intelligent ajoute une logique de traitement ou d'adaptation. Une intelligence peut être locale ou distante : ces deux notions ne sont donc pas synonymes.

### De la mesure à l'action

```text
Mesure → transmission → stockage / traitement → analyse → décision → action
```

Exemple d'irrigation : 32 % est une donnée ; « sol sec à cet endroit » est une information contextualisée ; « irrigation nécessaire » résulte d'une règle ou d'une analyse ; ouvrir la vanne est l'action. L'intérêt du système vient du service rendu, pas de l'accumulation de mesures seule.

Un identifiant peut être MAC, IP, EPC/RFID, URI ou identifiant applicatif selon la couche. Un objet derrière une passerelle n'a pas nécessairement sa propre adresse IP publique. Le cloud est une option d'architecture, pas une obligation pour toute décision IoT.

## Chapitre 1 — Huit caractéristiques et contraintes

| Caractéristique | Sens | Exemple : caméras urbaines |
| --- | --- | --- |
| Connectivité | Échanges réseau | Envoi d'événements à une plateforme |
| Identification | Reconnaître la source | Identifiant de chaque caméra |
| Perception | Mesure du monde | Capture d'image ou de mouvement |
| Intelligence | Traitement utile | Détection d'événements |
| Hétérogénéité | Matériels et protocoles variés | Marques et réseaux différents |
| Scalabilité | Gérer la croissance | Passer de 500 à davantage de caméras |
| Autonomie | Fonctionner sans intervention constante | Redémarrage ou configuration automatiques |
| Sécurité | Protéger objets et échanges | Contrôle d'accès et mises à jour |

La mobilité et les arrivées/départs d'objets rendent le système dynamique. Une passerelle peut agréger et traduire certains protocoles pour relier des équipements hétérogènes.

Les limites de CPU, RAM, énergie, débit et coût orientent le design. Elles favorisent protocoles légers, transmissions adaptées et périodes de sommeil. Les valeurs matérielles du cours sont des exemples, pas une définition de tous les objets connectés.

## Chapitre 1 — M2M et domaines d'application

### M2M ou IoT ?

Le **M2M** désigne des échanges entre machines, souvent organisés autour d'un service dédié. Dans la comparaison pédagogique du cours, l'IoT étend cette logique à un écosystème de services et de données réutilisées.

| Critère | M2M classique du cours | IoT |
| --- | --- | --- |
| Organisation | Solution verticale dédiée | Plateforme partageant des données et services |
| Interconnexion | Souvent propriétaire | Combinaison de réseaux et d'interfaces |
| Exploitation des données | Usage ciblé | Plusieurs applications et analyses |
| Exemple | Compteur vers serveur de facturation | Compteur vers plateforme et applications multiples |

Il s'agit de tendances d'architecture : les catégories peuvent se recouvrir. La présence d'une liaison cellulaire ne suffit pas à trancher ; examiner qui échange, avec quelle plateforme et pour quels usages.

### Domaines et contraintes dominantes

| Domaine | Scénario | Contrainte à justifier |
| --- | --- | --- |
| Maison | Présence → éclairage automatisé | Vie privée et compatibilité |
| Ville | Capteurs → disponibilité du stationnement | Déploiement à grande échelle |
| Santé connectée | Mesure → alerte et suivi | Fiabilité, confidentialité et délai |
| Agriculture | Humidité → irrigation | Portée radio et autonomie |
| Industrie | Vibrations → maintenance prédictive | Robustesse, continuité et temps de réponse |
| Transport / énergie | Suivi de flotte ou compteurs | Couverture, mobilité et volumes de données |

La même architecture ne convient pas à tous les domaines. Un dispositif sur batterie privilégie l'autonomie ; une commande industrielle peut d'abord exiger un délai maîtrisé.

## Chapitre 1 — WSN, cloud, edge et analyse

### Réseaux de capteurs sans fil

Un **WSN** regroupe des nœuds capteurs qui mesurent, traitent et transmettent. Un nœud peut aussi relayer les messages de ses voisins vers un collecteur, le **sink**, puis une passerelle vers d'autres services.

```text
Capteur → traitement local → un ou plusieurs sauts radio → sink → passerelle
```

| Topologie | Avantage | Limite |
| --- | --- | --- |
| Étoile | Simple, collecte directe | Dépendance au centre et à sa portée |
| Arbre | Organisation hiérarchique | Dépendance aux branches et relais |
| Maillage | Chemins alternatifs possibles | Routage et gestion énergétique plus complexes |

### IaaS, PaaS et SaaS

**IaaS** fournit des ressources d'infrastructure ; le client gère notamment OS et applications. **PaaS** fournit une plateforme pour le code ; **SaaS** fournit une application utilisable. Pour l'IoT, ces services peuvent faciliter stockage, calcul et tableaux de bord. Le choix ne supprime pas la responsabilité sur les accès et les données.

### Edge, fog et cloud

L'edge traite sur l'objet ou à proximité ; le fog organise des traitements intermédiaires ; le cloud apporte stockage et analyse globale. Traiter localement réduit certaines transmissions et peut permettre un service en cas de coupure. Cela demande aussi ressources locales, maintenance et cohérence de données.

### Big Data : les cinq V

| V | Sens | Exemple IoT |
| --- | --- | --- |
| Volume | Quantité | Historique de milliers de capteurs |
| Velocity | Vitesse d'arrivée | Flux continus de mesures |
| Variety | Diversité | Images, positions, températures et événements |
| Veracity | Fiabilité | Capteur mal calibré ou mesure manquante |
| Value | Utilité | Réduction d'une panne ou d'une consommation |

Les analyses sont **descriptives** (ce qui s'est passé), **diagnostiques** (pourquoi), **prédictives** (ce qui pourrait se passer) ou **prescriptives** (quelle action choisir).

## Chapitre 1 — Protocoles et conception embarquée

### Choisir une communication

Le choix combine portée, débit, énergie, mobilité, topologie et environnement. Les noms de technologies ne suffisent pas à déterminer la performance d'une installation.

| Besoin | Technologie évoquée par le cours |
| --- | --- |
| Proximité et basse consommation | Bluetooth LE |
| Débit élevé, alimentation adaptée | Wi-Fi ou Ethernet |
| Réseau domestique maillé | Zigbee ou Thread |
| Faible débit, longue portée, autonomie | LoRaWAN |
| Mobilité et couverture opérateur | Technologies cellulaires selon le besoin |

Le NFC correspond à une très courte portée. Toutes les communications BLE ne sont pas des réseaux maillés. Le choix d'une radio et celui du protocole applicatif sont deux décisions différentes.

Pile simplifiée : application **HTTP / MQTT / CoAP** → transport **TCP / UDP** → réseau **IP et adaptations** → liaison / support physique. Le support cite IPv6 et 6LoWPAN ; les détails des protocoles sont annoncés pour la suite, sans être développés ici.

### Système embarqué et temps réel

Un système embarqué réalise une fonction dédiée avec des contraintes de mémoire, calcul, énergie, taille ou délai. Il peut être bare metal ou utiliser un RTOS. Une exigence **temps réel dur** traite le retard comme une défaillance ; en **temps réel souple**, le retard dégrade le service. Temps réel ne veut pas seulement dire « rapide ».

### Top-down, bottom-up et codesign

Top-down part des besoins pour choisir architecture et composants ; bottom-up construit à partir de composants disponibles ; une approche mixte fait converger les deux. Le **codesign matériel/logiciel** partitionne les fonctions puis les développe et les intègre avec des itérations.

Pour un bracelet connecté : capteur et conversion en matériel ; filtrage, règles et protocole en logiciel ; accélération cryptographique matérielle si les contraintes le justifient. La répartition cherche un compromis de performance, consommation, coût et évolutivité ; elle n'impose pas toute fonction rapide en matériel.

## Chapitre 1 — Défis, fiabilité et protection

| Défi | Conséquence d'une mauvaise prise en compte | Réponse de conception évoquée |
| --- | --- | --- |
| Sécurité | Contrôle non autorisé ou compromission | Authentification, protection des échanges et mises à jour |
| Vie privée | Déduction d'habitudes ou exposition de données | Limiter la collecte et les accès |
| Interopérabilité | Silos et intégration difficile | Interfaces et sémantique partagées |
| Énergie | Batterie épuisée trop tôt | Veille et transmissions adaptées |
| Scalabilité | Saturation réseau, calcul ou stockage | Architecture et traitement de proximité |
| Fiabilité | Pertes de données ou d'actions | Reconnexion, surveillance et reprise |

Le cours utilise **Mirai, 2016**, comme exemple d'appareils insuffisamment protégés enrôlés pour un déni de service distribué. La leçon est de gérer les identifiants, les accès et la durée de maintenance du firmware ; le chiffrement seul ne corrige pas une authentification faible.

La fiabilité et la confidentialité doivent être examinées à chaque niveau : objet, liaison, passerelle, plateforme et application. Une passerelle commune peut aussi devenir une dépendance critique.

## Chapitre 2 — Architecture d'un nœud IoT

### Blocs matériels


![Chaîne d'un nœud IoT, du capteur au cloud](figures/iot-noeud.png)

| Bloc | Rôle | Exemples |
| --- | --- | --- |
| Capteurs | Mesurer l'environnement | Température, humidité, lumière, mouvement |
| Microcontrôleur | Lire, traiter, décider | CPU, Flash, RAM, GPIO, ADC |
| Actionneurs (via driver) | Agir sur le monde physique | Moteur, relais, pompe, buzzer |
| Connectivité | Relier à la passerelle et au cloud | Wi-Fi, BLE, LoRa, Zigbee |
| Alimentation | Alimenter tous les blocs | Batterie, secteur, solaire |

Modèle à retenir : **SENSE → PROCESS → COMMUNICATE → ACT**. Les données montent vers le cloud ; les commandes redescendent vers les actionneurs.

### Capteurs

Chaîne : grandeur physique → transducteur → conditionnement → ADC → valeur numérique.

| Analogique | Numérique |
| --- | --- |
| Tension continue (ex. 0–3,3 V), ADC nécessaire | Données discrètes, traitement interne |
| LM35, LDR, humidité du sol, MQ-2 | DHT22, BME280, DS18B20 (I²C, SPI, UART, 1-Wire) |

Caractéristiques : étendue, sensibilité, exactitude, résolution, temps de réponse, consommation. **Exactitude ≠ fidélité** : un capteur répétable peut rester faux et demander un étalonnage.

### Actionneurs

Ils convertissent une commande en effet physique : LED (lumière), moteur (rotation), relais (commutation), buzzer (son), pompe, vanne. Ne jamais piloter un moteur ou un relais directement par une broche GPIO : utiliser un driver et une diode de roue libre.

## Chapitre 2 — Microcontrôleurs et connectivité

| Carte | Cœur | Connectivité | Usage |
| --- | --- | --- | --- |
| Arduino Uno | ATmega328P, 8 bits, 16 MHz | Aucune | Apprentissage |
| ESP32 | Double cœur 32 bits, 240 MHz | Wi-Fi + Bluetooth | La plupart des projets IoT |
| Raspberry Pi Pico W | RP2040, 133 MHz | Wi-Fi | Bas coût, MicroPython |
| STM32 | ARM Cortex-M 32 bits | Par modules | Industriel, basse consommation |
| Raspberry Pi 4 | Microprocesseur, Linux | Wi-Fi, Ethernet, BT | Passerelle, vision, IA en périphérie |

Interfaces : **GPIO** (entrée/sortie numérique), **ADC** (tension → nombre), **PWM** (puissance moyenne : luminosité, vitesse moteur), **I²C** (SDA + SCL, bus partagé), **SPI** (MOSI, MISO, SCLK, CS, rapide), **UART** (TX/RX, point à point : GPS, GSM).

| Technologie | Profil | Cas typique |
| --- | --- | --- |
| Wi-Fi | Débit élevé, portée locale | Maison, caméra |
| BLE | Courte portée, très basse consommation | Montre, bracelet |
| Zigbee | Maillage basse consommation | Maison connectée, nombreux capteurs |
| LoRa / LoRaWAN | Longue portée, faible débit | Capteur agricole à plusieurs km |
| NB-IoT | Cellulaire basse consommation | Compteurs |
| 4G / 5G | Grande zone, débit élevé | Véhicules, vidéo |

Exemple fil rouge : capteur d'humidité du sol + ESP32 ; si humidité < 30 % alors relais → pompe ON, sinon OFF ; mesures envoyées par MQTT vers un tableau de bord. Le simulateur Wokwi permet de tester ESP32, Arduino et STM32 sans matériel.

## Chapitre 3 — Architecture d'un système IoT

### Pourquoi une architecture

L'architecture décrit **comment la solution est conçue et comment les composants coopèrent**, comme le plan d'un bâtiment : le chemin complet de la donnée (le capteur mesure, le réseau transporte, le système collecte et traite, puis une action ou une information est produite). Elle est indispensable à cause de contraintes fortes : très grand nombre d'objets, sécurité, matériel contraint, volumes de données, analyse, équipements anciens (*legacy*).

| Notion | Définition |
| --- | --- |
| Vertical | un secteur d'application avec ses objets, logiciels et protocoles propres : maison, ville, santé, automobile, énergie, industrie |
| Cadre horizontal | plateforme commune de services partagés (gestion des appareils, communication, sécurité, échange de données, API) ; exemple : le service commun **oneM2M** |

Le marché est fragmenté : chaque vertical a ses technologies, sans interopérabilité, d'où la recherche d'une architecture standard.

### Architecture en couches

Une architecture en couches apporte : **séparation** (chaque couche a un rôle précis), **modularité** (on remplace une couche sans tout refaire), **interopérabilité** (interfaces standard) et **évolutivité**. Il n'existe pas d'architecture IoT unique : les modèles à 3 et 5 couches sont les références.

![Architectures IoT à 3 et à 5 couches, avec le flux de données](figures/iot-couches.png)

| Couche (5 couches) | Rôle | Exemple (bâtiment intelligent) | Équivalent à 3 couches |
| --- | --- | --- | --- |
| Perception | mesurer, agir, identifier | capteurs de température, présence, CO₂ ; actionneur de climatisation | Perception |
| Transport | transmettre et router | Wi-Fi local, MQTT vers le serveur, passerelle | Réseau |
| Traitement (middleware) | stocker, analyser | base de données, analyse de la consommation, règles | Application (en partie) |
| Application | rendre le service | tableau de bord web, alertes mobiles | Application |
| Métier (Business) | décider et créer de la valeur | réduire la facture d'énergie | Application (en partie) |

| Critère | 3 couches | 5 couches |
| --- | --- | --- |
| Couches | Perception, Réseau, Application | + Traitement et Métier |
| Précision | vue simple | vue détaillée |
| Traitement des données | non explicite | couche dédiée |
| Usage | introduction, petits projets | projets industriels et Big Data |

Limites du modèle à 3 couches : sans stockage ni analyse explicites, et l'application mélange traitement et interface. Les **commandes suivent le chemin inverse**, de l'application vers les actionneurs. Un courtier MQTT se place en couche réseau ou application, selon son rôle.

### Cloud, fog et edge

![Le continuum edge, fog et cloud](figures/iot-edge-fog-cloud.png)

| Critère | Edge | Fog | Cloud |
| --- | --- | --- | --- |
| Distance | très proche | proche | éloigné |
| Latence | très faible | faible | élevée |
| Puissance | limitée | moyenne | très élevée |
| Exemple | caméra qui détecte | passerelle de bâtiment | entraînement d'un modèle d'IA |

Une architecture **tout cloud** apporte puissance élastique, gestion centralisée et analyse globale, mais souffre de latence, de consommation de bande passante, de dépendance à la connexion et de coût : insuffisante pour le temps réel ou le fonctionnement hors ligne. **Règle : traiter localement ce qui est urgent, envoyer au cloud ce qui est global.**

## Chapitre 3 — Connectivité et protocoles

### Connectivité et défis

La **connectivité IoT** regroupe toutes les technologies par lesquelles les objets échangent des données avec les autres capteurs, applications et plateformes cloud. Chaque réseau a sa portée, sa consommation, sa sécurité et ses limites. Défis : ressources limitées (mémoire, processeur, batterie), réseaux à pertes et faible débit, très grand nombre d'objets, hétérogénéité des constructeurs et des normes, sécurité et vie privée. Le compromis porte sur **portée, débit et consommation**.

### Classification des protocoles

Les protocoles IoT adaptent les couches classiques pour réduire l'en-tête de plusieurs centaines d'octets à quelques octets.

| Couche | Rôle | Exemples |
| --- | --- | --- |
| Physique / liaison | accès au support radio | BLE, Zigbee, LoRa, Wi-Fi |
| Réseau | adressage et routage | IPv6, 6LoWPAN, RPL |
| Transport | acheminement | UDP, TCP, DTLS, TLS |
| Application | échange de messages | MQTT, CoAP, AMQP, HTTP |

| Protocole | Objectif principal |
| --- | --- |
| MQTT | messagerie légère entre objets et serveurs (publication et abonnement via un courtier) |
| CoAP | communication pour objets contraints, au-dessus d'UDP |
| HTTP/HTTPS | échanges avec des services web |
| BLE | courte portée, basse consommation |
| Zigbee | basse consommation entre plusieurs appareils |
| LoRaWAN | longue portée, basse consommation |
| Wi-Fi | débit relativement élevé |

### Cinq familles de connectivité

![Les cinq familles de connectivité IoT : portée, débit et consommation](figures/iot-connectivite.png)

| Famille | Technologies | Convient à |
| --- | --- | --- |
| Cellulaire | 2G à 5G, NB-IoT, LTE-M, LTE Cat-1 | déploiements à grande échelle, grande couverture |
| Courte portée | Wi-Fi, BLE, Zigbee, Thread, NFC, RFID | maison connectée, objets portés |
| LPWAN | LoRaWAN, Sigfox, Wi-SUN | longue portée, très basse consommation, faible débit |
| Satellite | NB-IoT/NR par satellite, LoRaWAN par satellite | zones isolées ou maritimes |
| Filaire | Ethernet, RS-485 | industrie stable |

| Type | Portée | Débit | Consommation |
| --- | --- | --- | --- |
| Cellulaire | haute | haute | haute |
| Satellite | haute | haute | haute |
| Wi-Fi | faible | haut | faible |
| Bluetooth | faible | haut | faible |
| Ethernet | faible | haut | faible |
| LPWAN | haute | **faible** | faible |

Aucune technologie ne maximise à la fois portée, débit et économie d'énergie : c'est le compromis fondamental.

### Choisir la bonne connectivité

Il n'existe pas d'algorithme universel. Facteurs à examiner :

| Facteur | Critères et exemples |
| --- | --- |
| Portée | courte (< 30 à 50 m en intérieur) : BLE, Zigbee, Z-Wave, Thread ; moyenne (50 à 500 m) : Wi-Fi, Ethernet, TSCH industriel, LTE/5G privé ; longue (dizaines de km) : LoRaWAN, Wi-SUN FAN, cellulaire IoT ; mondiale : satellite |
| Débit et latence | petites charges rares : LoRaWAN, BLE ; petites mais fréquentes : Zigbee, Thread ; volumes moyens : Wi-Fi, LTE-M, Cat-1 ; flux continus : Ethernet, Wi-Fi, 4G/5G. Latence très faible : Ethernet, 5G privé ; élevée (> 1 s) : LoRaWAN ; très élevée : satellite |
| Énergie | objets sur batterie pendant des années : LPWAN, NB-IoT, LTE-M |
| Coût | **CAPEX** (modules, passerelles, installation) et **OPEX** (trafic, licences, maintenance) ; LoRaWAN privé : CAPEX élevé, OPEX faible ; satellite : OPEX le plus élevé |
| Sécurité et fiabilité | SIM ou eSIM pour le cellulaire ; pour plus de 99,9 % de disponibilité, une connectivité **hybride** (cellulaire plus Ethernet ou Wi-Fi) |
| Autres | environnement, densité d'objets, mobilité, réglementation |

| Cas d'usage | Connectivité | Protocole |
| --- | --- | --- |
| Maison connectée | Zigbee, Thread, Wi-Fi | MQTT, Matter |
| Agriculture, compteurs | LoRaWAN, NB-IoT | MQTT, CoAP |
| Industrie 4.0 | 5G, Ethernet | OPC UA, MQTT, DDS |
| Santé, objets portés | BLE | GATT, MQTT via passerelle |

### Cinq défis de déploiement

1. **Compatibilité matérielle.** 2. **Gestion d'un très grand parc d'appareils.** 3. **Compromis débit contre durée de la batterie.** 4. **Couverture multirégion**, spectre et normes variables. 5. **Dépendance au fournisseur** (*vendor lock-in*) et fragmentation. Tendances : IA et 5G, 5G privé, edge computing et IA en périphérie, optimisation de bande passante par IA, maintenance prédictive.

**À retenir :** le succès d'un projet IoT repose sur le meilleur compromis entre **portée radio, débit, consommation et sécurité**.

## Chapitre 4 — Les composants d'un système IoT

### Sept composants logiques

Un système IoT est un ensemble d'objets physiques connectés, de composants logiciels et de services qui collectent, transmettent, stockent et utilisent des données de l'environnement : surveillance à distance, collecte automatique, analyse et décision, commande d'équipements. Le cours le décompose en sept responsabilités logiques, qui ne correspondent pas forcément à sept machines.

| Composant | Responsabilité |
| --- | --- |
| Objets IoT | Mesurer et agir sur le monde physique |
| Ressources | Exposer les fonctions d'un objet |
| Contrôleur de services | Coordonner l'exécution des services |
| Base de données | Stocker l'information |
| Service web | Exposer données et opérations |
| Composant d'analyse | Traiter les données et décider |
| Applications IoT | Permettre l'interaction avec l'utilisateur |

Fil rouge du cours, l'**irrigation intelligente** : un capteur d'humidité du sol mesure, les mesures partent vers un serveur, une application les analyse, une électrovanne peut s'ouvrir automatiquement.

### Objets, ressources et contrôleur

Un **objet IoT** réunit un capteur (mesure), un actionneur (action), un microcontrôleur (traitement) et un module de communication (émission et réception). Exemple : capteur d'humidité, ESP32, Wi-Fi, électrovanne.

Une **ressource** est la représentation logicielle d'une fonction ou d'une donnée d'un objet : lire une mesure, modifier un paramètre, lire l'état d'un actionneur, envoyer une commande. La ressource `/soil/moisture` expose la valeur mesurée, par exemple en JSON avec `device_id`, `resource`, `value`, `unit` et `timestamp`.

Le **contrôleur de services** reçoit les requêtes des applications, accède aux ressources des objets, distribue les données, coordonne les commandes et gère les interactions entre composants.

### Base de données, service web, analyse, application

| Type de base | Caractéristique | Exemples |
| --- | --- | --- |
| Relationnelle (SQL) | Données structurées en tables | PostgreSQL, MySQL |
| NoSQL | Données souples, souvent semi-structurées | MongoDB |
| Séries temporelles | Mesures indexées par date et heure | InfluxDB |

Critères de choix : volume, vitesse d'écriture, fréquence et complexité des requêtes, gestion des séries temporelles.

| REST | WebSocket |
| --- | --- |
| Ressources désignées par des URL | Canal bidirectionnel |
| Méthodes HTTP GET, POST, PUT, DELETE | Échange en temps réel sans renvoyer de requêtes |
| JSON, communication sans état | Adapté aux tableaux de bord temps réel |
| Échanges requête et réponse | Communication continue et interactive |

Exemples : `GET /api/fields/A1/moisture` renvoie la mesure ; `POST /api/irrigation` avec `field`, `action` et `duration` commande la vanne.

Le **composant d'analyse** nettoie, agrège, filtre, calcule des statistiques, détecte des anomalies et des tendances, applique des règles (éventuellement un modèle d'IA), génère des alertes et envoie des commandes. Règle simple : humidité 28 % sous un seuil de 35 % donc irrigation. Les **applications** (web, mobile, tableau de bord) affichent mesures et historique, montrent l'état des équipements, envoient des commandes et reçoivent des alertes.

## Chapitre 4 — Méthodologie de conception en dix étapes

| Étape | Activité | Objectif |
| --- | --- | --- |
| 1 | Objectifs et exigences | Définir les besoins |
| 2 | Modèle de processus | Acteurs et cas d'utilisation |
| 3 | Modèle de domaine | Entités du système |
| 4 | Modèle d'information | Structures de données |
| 5 | Spécification des services | Opérations du système |
| 6 | Composants IoT | Identifier les composants techniques |
| 7 | Vue fonctionnelle | Organiser les blocs fonctionnels |
| 8 | Vue opérationnelle | Choisir les technologies |
| 9 | Intégration | Connecter et tester |
| 10 | Développement de l'application | Construire l'application finale |

Quatre phases : **exigences** (étapes 1 et 2), **modélisation** (3 à 5), **architecture** (6 à 8), **mise en œuvre** (9 et 10). Principe clé : ne pas choisir le matériel avant d'avoir compris le problème et défini les exigences.

### Exigences, processus, domaine, information, services

- **Exigences** : fonctionnelles (ce que le système doit faire, par exemple mesurer l'humidité), non fonctionnelles (la qualité, par exemple une autonomie d'un an), contraintes (budget, portée de 500 m) et sécurité (accès protégé par mot de passe).
- **Modèle de processus** : acteurs, interactions, fonctions principales, représentés par un diagramme de cas d'utilisation UML. Exemple : l'agriculteur consulte l'humidité, lance l'irrigation, voit l'historique, reçoit des alertes ; le système détecte le sol sec et déclenche ou arrête l'irrigation.
- **Modèle de domaine** : entité physique (sol, champ), entité virtuelle (sa représentation numérique), dispositif (capteur, ESP32, vanne), ressource et service (lire l'humidité, activer l'irrigation).
- **Modèle d'information** : attributs, types, relations, formats, horodatage et unités. Une mesure contient `measurement_id` (entier), `field_id` (chaîne), `humidity` (décimal), `unit` (chaîne) et `timestamp` (date et heure).
- **Spécification des services** : entrées, sorties et comportement attendu. Lire l'humidité (identifiant du champ vers valeur en %), commander la vanne (champ et durée vers confirmation), décider l'irrigation (mesure et seuil vers commande), générer une alerte (événement vers notification).

### Composants, vues et réalisation

| Composant | Choix dans l'exemple | Rôle |
| --- | --- | --- |
| Objet IoT | ESP32, capteur, vanne | Mesurer et commander |
| Contrôleur | Serveur ou passerelle | Coordonner |
| Base de données | SQL | Stocker les mesures |
| Service web | API REST | Exposer les opérations |
| Analyse | Règles Python | Décider quand irriguer |
| Application | Tableau de bord web | Interaction |

La **vue fonctionnelle** organise quatre groupes indépendamment des technologies : application (interface, tableau de bord, notifications), services et analyse (traitement, décision, API), communication (MQTT, HTTP, transmission), dispositifs et gestion (capteurs, actionneurs, gestion des appareils, sécurité). La **vue opérationnelle** choisit les technologies : ESP32, capteur capacitif d'humidité, électrovanne, Wi-Fi ou LoRaWAN, MQTT avec le courtier Mosquitto, serveur Python, base SQL, Django ou Flask. Wi-Fi convient si la couverture locale suffit ; LoRaWAN si les champs sont dispersés et demandent longue portée et faible consommation.

**Intégration** : assembler l'ESP32 et le capteur, programmer la lecture, connecter au réseau, publier en MQTT, configurer le serveur pour recevoir, relier base et application. **Développement** : interface, backend (logique, API REST, base), tests (unitaires, d'intégration, de bout en bout) et déploiement (serveur, services, conteneurs Docker si utile). Tests de la chaîne : capteur, MQTT, serveur, base, application, actionneur.

### Étude de cas : irrigation intelligente

Problème : irrigation manuelle coûteuse en travail, consommation d'eau excessive, sol non surveillé en continu, décisions imprécises. Contraintes : grande portée, batterie limitée, coût faible, mesures fiables, maintenance simple. Exigences retenues : mesure toutes les 15 minutes, autonomie visée d'un an, portée jusqu'à 500 m, accès authentifié. Résultats attendus : moins de gaspillage, moins de travail manuel, surveillance continue, alertes en cas de panne, ajout facile de champs. Indicateurs : nombre de champs, humidité moyenne, consommation d'eau, nombre d'irrigations, disponibilité de la communication.

## Chapitre 4 — Développer un système IoT en Python

### Python dans l'architecture IoT

Python sert à programmer des passerelles, lire et traiter des mesures, communiquer en MQTT et HTTP, développer des serveurs et des API, stocker et analyser les données. Ses atouts : simplicité, riche écosystème, multiplateforme, grande communauté. MicroPython est une version légère pour microcontrôleurs comme l'ESP32 et le Raspberry Pi Pico.

| Critère | Python et MicroPython | C et C++ |
| --- | --- | --- |
| Rapidité de développement | Rapide | Plus lente |
| Performance | Modérée | Élevée |
| Mémoire | Consommation plus haute | Plus basse |
| Usage | Prototypes, passerelles, serveurs | Appareils très contraints |

| Couche | Outils |
| --- | --- |
| Objet | ESP32 avec MicroPython, `machine`, `gpiozero`, `dht` |
| Communication | `paho-mqtt`, `requests` |
| Serveur | Django, Flask, DRF |
| Analyse | `pandas`, `matplotlib` |

Préparer l'environnement : `python -m venv iot_env`, l'activer, puis `pip install paho-mqtt requests`.

### Cartes et GPIO

| Carte | Programmation | Connectivité | Usage |
| --- | --- | --- | --- |
| Raspberry Pi | Python | Wi-Fi, Ethernet, BLE | Passerelle, prototype |
| ESP32 | MicroPython ou C++ | Wi-Fi, BLE | Capteur connecté |
| Pico W | MicroPython ou C++ | Wi-Fi | Petits projets |
| Arduino Uno | C et C++ | Pas de Wi-Fi intégré | Projets embarqués simples |

Critères de choix : puissance de calcul, mémoire, interfaces, consommation, environnement de programmation, coût et disponibilité.

Une broche **GPIO** est une interface programmable, en entrée (lire un capteur ou un bouton) ou en sortie (LED, relais). Une LED sur GPIO 17 clignote avec `gpiozero` (`LED(17)`, `on()`, `sleep(1)`, `off()`) ; elle se branche avec une résistance de 330 Ω. Le capteur DHT22 mesure température et humidité relative : broches VCC, DATA, GND, DATA sur GPIO 4 de l'ESP32, avec une résistance de rappel (pull-up) d'environ 10 kΩ si le module n'en a pas. En MicroPython : `dht.DHT22(machine.Pin(4))`, `measure()`, puis `temperature()` et `humidity()`.

### Wi-Fi, MQTT et commandes

En **mode station** (`network.STA_IF`), l'ESP32 se connecte à un routeur comme client : `active(True)`, `connect(ssid, mot_de_passe)`, attente avec `isconnected()`, puis `ifconfig()` donne adresse IP, masque, passerelle et DNS.

**MQTT** est un protocole léger en publication et abonnement : éditeur, abonné, courtier (broker) et topic. Sur l'ESP32 (`umqtt.simple`) : `MQTTClient`, `connect()`, `json.dumps()` pour transformer un dictionnaire en JSON, `publish(topic, message)` vers un topic comme `farm/A1/humidity`. Sur un serveur, `paho-mqtt` fait de même avec `loop_start()` et `qos=1` (au moins une livraison).

Un objet reçoit aussi des commandes : configurer GPIO 5 en sortie pour un relais, définir un `callback` qui met la valeur à 1 sur `ON` et à 0 sur `OFF`, se connecter, s'abonner au topic de commande et attendre avec `wait_msg()`.

Cycle de vie d'un objet : **initialiser**, **mesurer**, **transmettre**, **dormir** pour économiser l'énergie, **répéter**. Bonnes pratiques : gérer les reconnexions Wi-Fi et courtier, traiter les erreurs avec `try` et `except` (lecture de capteur, coupures), limiter les transmissions et utiliser les modes veille, protéger les identifiants et utiliser des communications authentifiées et chiffrées si possible.

## Chapitre 4 — Serveurs, cloud et études de cas

### Serveur IoT et stockage

Un serveur IoT reçoit, traite, stocke et distribue les données : objets, courtier MQTT (réception et distribution), service d'ingestion (validation et traitement), base de données, API REST et applications. Modèles de stockage cloud : objets pour les fichiers (images de caméra), SQL pour les enregistrements structurés (informations d'appareils), NoSQL pour les documents souples (configurations), séries temporelles pour les mesures datées (historique de température).

| API ou protocole | Modèle | Usage |
| --- | --- | --- |
| REST et HTTP | Requête et réponse | Lire et écrire des ressources |
| MQTT | Publication et abonnement | Transmission de mesures |
| WebSocket | Bidirectionnel | Tableaux de bord temps réel |
| WAMP | RPC et publication et abonnement | Opérations distantes et événements |

### WAMP

WAMP (Web Application Messaging Protocol) offre deux mécanismes, la publication et l'abonnement et les appels de procédure distants (RPC), au-dessus de WebSocket et autour d'un **routeur** central. Publication et abonnement : un abonné s'inscrit à un topic (`com.farm.soil.humidity`), un éditeur publie, le routeur distribue aux abonnés. RPC : le *callee* enregistre une procédure, le *caller* l'appelle (`open_irrigation_valve("A1", 10)`), le routeur transmet, le résultat revient. En Python, la bibliothèque Autobahn fournit `ApplicationSession`, `onJoin()`, `publish()` et `ApplicationRunner` avec un *realm*.

### Plateformes cloud

Une plateforme organise ses données en trois niveaux : **appareil** (identifiant, nom, identifiants d'API), **canal ou datastream** (nom, unité, étiquettes) et **point de données** (horodatage, valeur).

| Plateforme | Particularité |
| --- | --- |
| ThingSpeak | Simple, collecte et graphiques intégrés, adaptée à l'enseignement |
| AWS IoT Core | Connectivité gérée, MQTT, intégration AWS, passage à l'échelle |
| Azure IoT Hub | Communication appareil vers cloud, gestion des appareils, Azure |
| ThingsBoard | Open source, gestion d'appareils, tableaux de bord personnalisables |

Avec ThingSpeak : créer un canal et ses champs, récupérer la clé d'API en écriture, puis `requests.get("https://api.thingspeak.com/update", params={"api_key": …, "field1": 22.5}, timeout=10)`. Une réponse de numéro d'entrée confirme la mise à jour ; `0` signifie que la mise à jour n'a pas été acceptée. Ne pas publier la clé d'API.

### Django et REST

Django est un framework web Python avec ORM, gestion de base, authentification, interface d'administration, routage et gabarits. Son architecture est **MVT** : Model (données), View (logique), Template (présentation). Cycle d'une requête : le navigateur envoie la requête HTTP, `urls.py` choisit le motif, la vue s'exécute, elle interroge le modèle si besoin, le template produit le HTML, Django renvoie la réponse. Une vue peut aussi renvoyer du JSON directement, utile pour une API REST.

REST repose sur quatre principes : ressources identifiées par URL (`/api/measurements/`), méthodes HTTP (GET lire, POST créer, PUT modifier, DELETE supprimer), communication sans état et représentations en JSON. Un `POST /api/measurements/` avec `{"sensor": "A1", "value": 32.0}` renvoie `201 Created`.

| Code | Sens |
| --- | --- |
| 200 | OK |
| 201 | Créé |
| 400 | Requête incorrecte |
| 401 | Non autorisé |
| 404 | Introuvable |
| 500 | Erreur interne du serveur |

### Cas 1 : station météo

Chaîne : DHT22 mesure, ESP32 lit, MQTT transmet, Mosquitto distribue, un abonné Python (`paho-mqtt`) reçoit, Django traite et stocke, un tableau de bord affiche. Parcours d'une mesure : l'ESP32 lit le capteur, la convertit en JSON (`id`, `temperature`, `humidity`), la publie ; le courtier la reçoit ; l'abonné Python la reçoit, envoie un `POST` HTTP à Django ; Django la stocke et répond `201 Created`. L'abonné s'inscrit à un topic avec joker (`station/+/temperature`), décode le JSON avec `json.loads()`, poste avec `requests.post()` et boucle avec `loop_forever()`. Les graphiques sur 24 heures montrent les tendances, comparent des périodes et révèlent des mesures inhabituelles.

### Cas 2 : éclairage commandé à distance

Interface utilisateur, application Django, point d'accès REST, courtier MQTT, ESP32 et relais. Le clic sur ON envoie une requête à Django, qui la valide, publie `ON` sur `home/livingroom/light` ; le courtier la distribue, l'ESP32 la reçoit, active le relais et la lumière s'allume ; la réponse est `{"status":"success","light":"ON"}`. La vue Django n'accepte que POST (`@require_POST`), refuse tout état hors `ON` et `OFF` avec le code 400 et publie avec `publish.single(…)`.

## Révision active — Cours

1. **Pourquoi le modèle à 5 couches est-il plus précis que celui à 3 couches ?** Il isole le traitement (stockage, analyse) et la couche métier (décision, valeur), que le modèle à 3 couches mélange dans l'application.
2. **Qu'est-ce qu'un vertical, qu'est-ce qu'un cadre horizontal ?** Un vertical est un secteur d'application (santé, énergie, ville) ; un cadre horizontal (oneM2M) fournit des services communs à tous les verticaux.
3. **Où traiter une alerte urgente, où entraîner un modèle d'IA ?** L'alerte à l'edge ou au fog (latence, fonctionnement hors ligne) ; l'entraînement au cloud (puissance, historique).
4. **Citer les cinq familles de connectivité.** Cellulaire, courte portée, LPWAN, satellite, filaire.
5. **Pourquoi aucune technologie n'est-elle parfaite ?** Portée, débit et consommation se contredisent : le LPWAN a portée et économie mais un faible débit, le Wi-Fi a du débit mais une faible portée.
6. **Différence entre CAPEX et OPEX ?** CAPEX : investissement initial (modules, passerelles, installation) ; OPEX : coûts d'exploitation (trafic, licences, maintenance).
7. **Quels sont les cinq défis de déploiement ?** Compatibilité matérielle, gestion d'un grand parc, compromis débit et batterie, couverture multirégion et réglementations, dépendance au fournisseur.
8. **Quels sont les sept composants logiques d'un système IoT ?** Objets, ressources, contrôleur de services, base de données, service web, composant d'analyse, applications ; ce sont des responsabilités, pas forcément sept machines.
9. **Pourquoi ne pas choisir le matériel en premier ?** Le matériel découle des exigences : on comprend le problème, on modélise, puis on choisit les technologies.
10. **REST ou WebSocket pour un tableau de bord qui doit se mettre à jour à chaque mesure ?** WebSocket : canal bidirectionnel sans nouvelles requêtes ; REST convient aux échanges requête et réponse.
11. **Que fait MQTT dans l'exemple de la station météo ?** Il transporte la mesure de l'ESP32 au courtier, qui la distribue à l'abonné Python, lequel la transmet à l'API Django.
12. **Que signifie `qos=1` ?** Livraison au moins une fois, donc un doublon est possible.
