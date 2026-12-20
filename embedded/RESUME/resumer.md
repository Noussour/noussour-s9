# Logiciels embarqués — Résumé des cours

Mise à jour du 20 décembre 2026. Définitions, raisonnements et exemples des cours. Les exercices, commandes et comptes rendus pratiques sont réunis dans [le résumé TD/TP](resumer-tp.md).

## Cours 1 — Systèmes embarqués, architecture et contraintes

### Définition et exemples

Un **système embarqué** est un système informatique intégré à un produit pour réaliser une ou plusieurs fonctions déterminées. Il associe matériel, logiciel, alimentation et, selon le besoin, capteurs, actionneurs et interfaces de communication.

Exemples : commande d'un moteur, lave-linge, robot, système de navigation, dispositif de mesure ou objet connecté. Un ordinateur généraliste accueille de nombreuses applications ; un système embarqué est d'abord conçu autour de fonctions et de contraintes du produit. La frontière n'est pas absolue : certains systèmes embarqués exécutent Linux et des applications complexes.

Chaîne fonctionnelle : **mesurer → traiter → décider → agir**, avec communication et stockage éventuels. Tout système embarqué n'est pas connecté à Internet, ni nécessairement soumis à du temps réel dur.

### MCU, MPU et SoC

| Élément | Caractérisation | Exemple du cours |
| --- | --- | --- |
| MCU, microcontrôleur | CPU, mémoires et périphériques largement intégrés | STM32F411 |
| MPU, microprocesseur | Calcul central nécessitant souvent davantage de composants externes | Processeur Cortex-A dans un système complexe |
| SoC | Intégration de plusieurs fonctions d'un système sur une puce | Calcul, interfaces et accélérateurs selon la puce |

La distinction est fonctionnelle et dépend du composant. Le MCU est adapté au contrôle, à l'acquisition et à la basse consommation ; un MPU vise souvent des besoins logiciels et mémoires plus importants.

### Contraintes et qualité

| Contrainte | Conséquence logicielle |
| --- | --- |
| RAM et Flash limitées | Suivre allocations, taille du programme et pile |
| CPU limité | Maîtriser le temps de traitement |
| Énergie | Veille, réveils planifiés et communications économes |
| Taille et coût | Compromis sur composants, interfaces et performances |
| Fiabilité | Détection d'erreur, surveillance, reprise et état sûr |
| Délai | Produire le bon résultat dans le temps autorisé |

Un **watchdog** déclenche une action de récupération si le logiciel ne le rafraîchit plus comme prévu. Il aide à détecter un blocage ; il ne prouve pas la correction des calculs. Le duty cycling alterne activité et sommeil pour économiser l'énergie.

## Cours 1 — Temps réel, acquisition et action

### Temps réel dur et souple

En temps réel, la correction dépend du résultat et de son instant de production. « Rapide en moyenne » ne suffit pas à garantir une échéance.

- **Hard real-time** : manquer une échéance constitue une défaillance du système considéré.
- **Soft real-time** : un retard dégrade la qualité sans être nécessairement une défaillance totale.

Exemple du cours : période et échéance de 10 ms, calcul de 3 ms. L'exécution peut respecter ce budget ; une durée de 12 ms dépasse l'échéance. Pour un système réel, il faut aussi compter attente, interruptions et autres tâches : ce simple exemple n'est pas une preuve d'ordonnançabilité générale.

### Capteur et actionneur

Un capteur transforme une grandeur physique en signal mesurable ; un actionneur transforme une commande en effet physique. Une boucle de contrôle acquiert la mesure, la compare au besoin et ajuste l'action.

```text
Grandeur physique → conditionnement → ADC ou interface numérique
                 → microcontrôleur → traitement → commande → actionneur
```

Un capteur analogique demande souvent une conversion ADC. Un capteur numérique peut convertir en interne puis transmettre par I²C ou SPI. La nature de son interface ne change pas son rôle de mesure.

### Échantillonnage

```text
fréquence_echantillonnage = 1 / période_echantillonnage
10 ms = 0,010 s → f = 100 Hz → 100 mesures par seconde
```

Augmenter la fréquence augmente les traitements et données à gérer ; choisir selon le phénomène et les contraintes. Le support introduit l'échantillonnage sans développer ici une théorie complète de reconstruction des signaux.

## Cours 1 — Périphériques et communications

| Périphérique | Fonction |
| --- | --- |
| GPIO | Lire ou écrire des signaux numériques |
| Timer | Mesurer le temps ou produire des événements |
| ADC | Convertir un signal analogique en valeur numérique |
| PWM | Produire une commande modulée, par exemple pour luminosité ou moteur |
| Contrôleur d'interruptions | Organiser les événements et leurs priorités |

### Comparaison des liaisons

| Interface | Principe | Usage / vigilance |
| --- | --- | --- |
| UART | Liaison série asynchrone, TX/RX | GPS, console, modules ; paramètres de communication compatibles |
| SPI | Horloge SCK, MOSI, MISO et sélection CS | Capteurs, mémoire, radio ; davantage de fils et sélection des périphériques |
| I²C | Bus SDA/SCL, appareils adressés | Plusieurs capteurs sur un bus ; vérifier adresses et configuration électrique |
| CAN | Bus multi-nœud à messages | Automobile et industrie, robustesse et gestion d'erreurs |

Les nombres de fils du tableau du cours sont des simplifications : compter aussi la masse et les sélections nécessaires. UART et SPI peuvent être full duplex ; I²C utilise une ligne de données partagée.

Un GPS reçoit des informations de positionnement ; le logiciel lit, valide et extrait les données, par exemple depuis des phrases NMEA. Un module cellulaire permet des échanges sur le réseau mobile. **Se localiser et transmettre une position sont deux fonctions distinctes.**

### Logiciel embarqué

Il peut inclure code de démarrage, pilotes, abstraction matérielle, gestionnaires d'interruptions, logique métier et protocoles. Un système bare metal peut se passer d'OS ; un RTOS gère notamment les tâches ; un système plus puissant peut exécuter un Linux embarqué. Toutes les couches présentées dans une architecture ne sont pas obligatoires.

## Cours 2 — ARM, Cortex et registres

### Du cœur à la carte

Il faut distinguer la conception du cœur ARM, son intégration dans une puce par un fabricant et la carte de développement qui associe cette puce à une alimentation, des connecteurs et d'autres composants. Le STM32F411 intègre un cœur Cortex-M4.

| Famille / élément | Rôle principal dans le cours |
| --- | --- |
| Cortex-M | Microcontrôleurs, événements, contrôle, bare metal ou RTOS |
| Cortex-R | Applications temps réel et exigences de fiabilité, dans la classification simplifiée du support |
| Cortex-A | Applications complexes et OS comme Linux ou Android |
| ALU | Opérations arithmétiques et logiques |
| Registres du CPU | Données, adresses, état et contrôle de l'exécution |

Ne pas confondre famille de cœur, référence du MCU et nom commercial d'une carte. La liste d'acteurs industriels de la diapositive 7 ne constitue pas une chaîne de fabrication précise de chaque carte.

### Registres à mémoriser

| Registre | Fonction |
| --- | --- |
| R0 à R12 | Registres généraux : valeurs, arguments, adresses et résultats |
| R13 / SP | Pointeur de pile |
| R14 / LR | Informations de retour d'appel |
| R15 / PC | Contrôle de la position d'exécution du programme |
| Registre d'état | Indicateurs et état du processeur |

La pile sert notamment aux appels, données temporaires et sauvegardes de contexte. Une pile trop petite peut provoquer une corruption ou une panne. Parmi les indicateurs arithmétiques : zéro, signe négatif, retenue et dépassement ; ils interviennent dans les comparaisons et branchements.

Les registres CPU sont à distinguer des **registres de périphériques**. Par exemple, MODER configure un mode GPIO, IDR lit un état d'entrée et ODR décrit un état de sortie. Les périphériques sont accessibles par des adresses mémoire dédiées : c'est l'accès mémoire mappé aux E/S.

### Flash et RAM

La Flash conserve notamment le programme hors tension ; la RAM contient les données d'exécution et perd son contenu à l'arrêt. Certaines zones d'adressage correspondent aux périphériques plutôt qu'à de la RAM. Lire ou écrire une adresse peut donc piloter du matériel.

## Cours 2 — Exécution, interruptions et démarrage

### Cycle et pipeline

Le cycle simplifié est **fetch → decode → execute**. Un pipeline fait progresser plusieurs instructions à des étapes différentes ; il améliore le débit sans garantir que chaque instruction individuelle soit plus courte. Les adresses incrémentées de quatre octets du support sont illustratives : il ne faut pas en déduire que toute instruction Cortex-M occupe toujours quatre octets.

### Polling ou interruption

| Polling | Interruption |
| --- | --- |
| Le programme vérifie régulièrement une condition | Le matériel signale un événement |
| Simple à suivre dans une petite boucle | Nécessite gestionnaire, priorités et partage correct des données |
| Le délai dépend de la fréquence des vérifications | Le délai dépend du masquage, des priorités et du traitement en cours |

Déroulement : événement → sauvegarde du contexte nécessaire → gestionnaire ISR → retour à l'exécution. Une ISR courte peut signaler un travail à effectuer ensuite. Une interruption ne supprime pas tout risque de retard.

La **table des vecteurs** contient notamment le SP initial et l'entrée du gestionnaire Reset, puis les entrées d'exceptions et d'interruptions. Au démarrage, le processeur utilise ces informations pour commencer l'exécution correctement.

| Événement | Idée essentielle |
| --- | --- |
| Reset | Démarrage ou redémarrage |
| NMI | Interruption non masquable par les mécanismes ordinaires |
| HardFault | Défaut sérieux du processeur |
| SysTick | Événement périodique d'un timer système |
| IRQ périphérique | Événement d'un timer, UART, GPIO, etc. |

Les types de faute et détails disponibles dépendent du cœur. Une interruption prioritaire peut préempter une autre selon les règles configurées. Un timer peut déclencher une acquisition toutes les 10 ms, mais le respect de cette période doit être vérifié au niveau système.

## Cours 2 — Chaîne de développement et outils

```text
Source C → prétraitement → compilation → objets → édition de liens
         → image exécutable → HEX/BIN → programmation Flash → exécution
```

Le compilateur et l'éditeur de liens ont des rôles différents. Les bibliothèques HAL simplifient l'accès aux périphériques ; CMSIS fournit des interfaces standardisées dans l'écosystème Cortex. Le code applicatif peut employer une bibliothèque ou manipuler des registres selon le niveau d'abstraction choisi.

Le débogage utilise traces série, LED, points d'arrêt, observation des variables et registres, analyseur logique ou oscilloscope. **ST-LINK** est une sonde ; **SWD/JTAG** sont des interfaces de communication/debug. Les confondre empêche de comprendre la chaîne outil → sonde → cible.

Le complément de deux pages présente l'ajout du support STM32 dans l'IDE Arduino : installer le paquet de cartes, choisir la carte et vérifier sa présence. Ce n'est pas un chapitre supplémentaire d'architecture. Le lien du document semble avoir perdu des caractères dans sa mise en forme ; utiliser l'URL publiée officiellement par le projet pour une installation effective.

## Cours 3 — GPIO, entrées et configuration électrique

### Du processeur au monde physique

Le CPU traite des nombres et des instructions ; GPIO, ADC et bus relient ces traitements aux capteurs et actionneurs. La chaîne complète est : grandeur physique → capteur → signal/interface → MCU → décision → commande → driver → actionneur. Exemple du cours : mesurer une température puis commander un ventilateur.

Un signal numérique présente des états logiques discrets LOW/HIGH. Pour un système à 3,3 V, le support illustre environ 0 V et 3,3 V ; les seuils électriques effectifs dépendent du composant. **Bouton pressé ne signifie pas nécessairement HIGH** : cela dépend du câblage.

### Entrée flottante, pull-up et pull-down

Une entrée non reliée à un potentiel défini peut capter du bruit et changer d'état sans action réelle. Une résistance de rappel impose un niveau au repos.

| Montage du bouton | Bouton relâché | Bouton pressé | Logique |
| --- | --- | --- | --- |
| Pull-up et bouton vers GND | HIGH | LOW | Active à l'état bas |
| Pull-down et bouton vers l'alimentation | LOW | HIGH | Active à l'état haut |

Des résistances internes peuvent être configurables en logiciel. Leur disponibilité et leur valeur dépendent de la broche et du MCU. Une résistance de rappel définit le repos ; elle ne supprime pas à elle seule les rebonds mécaniques.

### Paramètres d'une broche

| Paramètre | Question à résoudre |
| --- | --- |
| Mode | Entrée, sortie, fonction alternative ou analogique ? |
| Pull | Aucun rappel, pull-up ou pull-down ? |
| Type de sortie | Push-pull ou open-drain ? |
| Vitesse de sortie | Quels fronts/configuration électrique sont nécessaires ? |

Une sortie **push-pull** commande activement le niveau haut et le niveau bas. Une sortie **open-drain** impose le niveau bas ou se met en haute impédance ; un pull-up est normalement nécessaire pour obtenir le niveau haut. Le transistor coupé ne produit donc pas activement un HIGH. Ne pas confondre le type de sortie, le rappel d'entrée et la fréquence d'un signal PWM.

### Rebond et anti-rebond

Un seul appui mécanique peut produire plusieurs transitions électriques. Sans filtrage, un compteur peut incrémenter plusieurs fois pour un appui.

Le support propose de relire l'entrée après un délai illustratif de 10 à 50 ms. Une meilleure stratégie mémorise le changement, démarre une temporisation, puis confirme seulement un état resté stable suffisamment longtemps. Ce filtrage peut fonctionner sans immobiliser toute la boucle. Le délai doit être choisi selon le bouton et l'application.

## Cours 3 — Acquisition analogique, ADC et DAC

### Types d'interface

Un capteur numérique peut fournir un état binaire ou une mesure codée via I²C, SPI, UART ou un autre bus. Un capteur analogique fournit une tension variable, généralement convertie par un ADC. La conversion peut aussi se faire dans le capteur lui-même avant transmission numérique.

| Conversion | Sens | Usage |
| --- | --- | --- |
| ADC | Tension analogique → nombre | Acquisition d'une mesure |
| DAC | Nombre → tension analogique | Génération de signal ou commande analogique |

### Nombre de codes et conversion approximative

```text
ADC sur N bits : 2^N codes, de 0 à 2^N − 1
Code ≈ (Vin / Vref) × (2^N − 1)
Vin ≈ Code × Vref / (2^N − 1)
Pas idéal de quantification ≈ Vref / 2^N
```

La formule du code est l'approximation par les extrémités utilisée dans le cours. Un ADC réel quantifie selon sa fonction de transfert ; la valeur entière dépend des seuils et de la convention d'arrondi. Pour 12 bits et Vref = 3,3 V, les codes sont 0 à 4095 et le pas idéal vaut environ **0,806 mV**.

| Vin | Calcul approché du support | Code arrondi pour l'exercice |
| --- | --- | --- |
| 1,65 V | 1,65 / 3,3 × 4095 = 2047,5 | Environ 2048 |
| 1,70 V | 1,70 / 3,3 × 4095 ≈ 2109,55 | 2110 |
| 1,80 V | 1,80 / 3,3 × 4095 ≈ 2233,64 | 2234 |
| 2,20 V | 2,20 / 3,3 × 4095 = 2730 | 2730 |

**Résolution et précision diffèrent.** Davantage de bits donne des niveaux plus fins ; l'erreur finale dépend aussi du capteur, de la référence, du bruit, du câblage et de la calibration. Une formule idéale ne garantit pas la précision réelle du montage.

## Cours 3 — Actionneurs, PWM et temporisation

### Driver et commande de puissance

Un GPIO ne fournit qu'un courant et une tension limités. Pour un moteur ou une charge nécessitant davantage de puissance, la commande passe par un driver, transistor, relais ou ESC adapté à la charge. Le GPIO transmet la consigne ; l'alimentation de puissance fournit l'énergie.

### PWM et rapport cyclique


![PWM : rapport cyclique et valeur moyenne](figures/embedded-pwm.png)

Une PWM commute rapidement entre LOW et HIGH. Son rapport cyclique décrit la fraction de la période passée au niveau haut.

```text
D = temps_HIGH / période
D_pourcentage = 100 × temps_HIGH / période
f = 1 / période
```

Exemple : période de 2 ms et temps haut de 0,5 ms → D = 25 % et f = 500 Hz. À période identique, 25 %, 50 % et 90 % correspondent à des durées hautes différentes. La PWM ne transforme pas directement la broche en une source analogique intermédiaire ; la charge et éventuellement un filtrage déterminent l'effet obtenu. Applications du cours : luminosité, commande moteur, chauffage et commande adaptée de servomoteur.

### Timers, PSC et ARR

Un timer matériel compte des impulsions pour mesurer des durées, produire des événements, de la PWM ou des timeouts. Avec une horloge de 1 MHz, un tick sans division dure 1 microseconde ; 1000 ticks représentent 1 ms.

Dans le mode simple de comptage croissant présenté pour STM32 :

```text
f_compteur = f_timer / (PSC + 1)
T_evenement = (PSC + 1) × (ARR + 1) / f_timer
f_evenement = f_timer / ((PSC + 1) × (ARR + 1))
```

Le compteur parcourt 0 à ARR inclus : les **+1** sont indispensables. Pour f_timer = 1 MHz, PSC = 0 et ARR = 999 donnent T = 1 ms. Avec PSC = 9, f_compteur = 100 kHz : chaque tick dure 10 microsecondes. Ces calculs partent de l'horloge du timer indiquée ; il faut vérifier sa configuration effective sur la carte.

### Temporisation bloquante ou non bloquante

`HAL_Delay(1000)` bloque le flot d'exécution appelant pendant l'attente ; les autres actions de la même boucle sont retardées. Cela ne signifie pas que toutes les interruptions du processeur sont nécessairement arrêtées.

Pour faire avancer la boucle, mémoriser un instant et comparer le temps écoulé :

```c
uint32_t now = HAL_GetTick();
if ((uint32_t)(now - last) >= 1000U) {
    last = now;
    toggle_led();
}
```

`last` doit être un compteur non signé de même type, initialisé avant la boucle. Cet exemple illustre une action périodique sans attente bloquante. La boucle peut encore lire un capteur et traiter des communications entre deux actions. Le respect d'une échéance dépend toujours du temps des autres traitements.

## Cours 3 — Boucle de contrôle et hystérésis

La boucle de base lit les capteurs, traite les données, commande les actionneurs, communique puis recommence. Avec un ventilateur, le seuil simple « température > 30 °C » peut provoquer des commutations fréquentes lorsque la mesure oscille autour de 30 °C.

L'**hystérésis** emploie deux seuils :

| Température | Décision |
| --- | --- |
| Supérieure à 30 °C | Ventilateur ON |
| Inférieure à 28 °C | Ventilateur OFF |
| Entre 28 et 30 °C, bornes comprises pour ces gardes strictes | Conserver l'état précédent |

La mémoire de l'état est essentielle ; l'état initial doit être défini. Le système évite ainsi de basculer à chaque petite variation autour d'un unique seuil. L'anti-rebond stabilise l'interprétation d'un contact ; l'hystérésis stabilise une décision à seuil : les deux répondent à des situations différentes.

## Cours 4 — Interruptions et interfaces de communication

![Événement, NVIC, ISR courte et traitement](figures/embedded-interruptions.png)

### Du polling à l'ISR

En polling, le programme vérifie périodiquement un périphérique : cette approche reste simple et adaptée si le contrôle périodique est déjà nécessaire, mais peut occuper le CPU ou manquer un événement entre deux lectures. Une interruption signale plutôt un événement, par exemple front GPIO, fin de timer, réception UART ou conversion ADC. Le NVIC Cortex-M gère activation, priorité et état pending et permet la préemption suivant la configuration.

```text
Événement → drapeau / requête → vecteur → ISR courte → retour au programme
                                         ↓
                                 déposer un événement
                                         ↓
                                  traitement principal
```

La table des vecteurs associe les exceptions et interruptions à leurs handlers. La latence entre l'événement et le début de l'ISR est une contrainte temps réel ; une priorité ne rend pas la réponse instantanée. Garder l'ISR courte, prévisible et sans attente ni affichage long. Acquitter le drapeau si le périphérique le demande, enregistrer les données minimales ou publier un événement, puis laisser la boucle principale faire le traitement lourd. Une donnée partagée entre ISR et programme principal doit respecter les règles de concurrence du langage et du microcontrôleur.

### UART, SPI et I²C

La communication série transmet les bits l'un après l'autre, avec moins de fils qu'une liaison parallèle. UART est asynchrone : TX rejoint RX à l'autre extrémité, les lignes TX/RX sont croisées et la masse est commune. Les deux côtés doivent s'accorder sur le débit et le format (bits, parité et stop) ; les trames utilisent des bits de start/stop, sans horloge partagée.

SPI est synchrone et emploie typiquement SCLK, MOSI, MISO et une sélection de périphérique (CS). Il permet des transferts rapides au prix de plus de broches. I²C partage SDA et SCL, avec adressage des périphériques et résistances de tirage ; il permet plusieurs composants sur deux lignes de signal.

| Interface | Synchronisation | Lignes usuelles | Compromis |
| --- | --- | --- | --- |
| UART | Asynchrone | TX, RX, GND | Simple pour point à point ; format et débit configurés aux deux bouts |
| SPI | Horloge partagée | SCLK, MOSI, MISO, CS | Rapide et simultané ; davantage de lignes |
| I²C | Horloge partagée | SDA, SCL, GND | Plusieurs appareils adressés sur deux signaux |

Le choix dépend du débit, de la distance, du nombre de périphériques, des broches, du câblage et de la robustesse. Ces interfaces de carte ne sont pas un réseau complet.

## Cours 5 — SPI et I²C : transactions complètes

La communication série envoie les bits l'un après l'autre. Un **contrôleur** (ici le STM32) démarre et gère l'échange avec un **périphérique** (capteur, radio) par un **bus** de signaux, une **horloge** qui rythme les bits, des **commandes**, des **registres** (petites mémoires internes du périphérique) et des **données**. Le protocole fixe les règles de transport ; le logiciel décide de l'opération et le périphérique de la signification des octets.

### SPI

SPI est synchrone : le contrôleur fournit l'horloge. Il emploie quatre signaux : **MOSI** (contrôleur vers périphérique), **MISO** (périphérique vers contrôleur), **SCLK** (horloge) et **CS/CSN** (sélection, souvent active à l'état bas). Il est full duplex : pendant les huit cycles d'horloge d'un octet, le STM32 émet un octet et en reçoit un autre. SPI ne définit pas le sens de l'octet reçu, qui dépend du périphérique et de son état.

| Mode | CPOL (niveau de repos de l'horloge) | CPHA (front d'échantillonnage) |
| --- | --- | --- |
| 0 | 0 | 0 |
| 1 | 0 | 1 |
| 2 | 1 | 0 |
| 3 | 1 | 1 |

Contrôleur et périphérique doivent employer des réglages compatibles. Une lecture type : CSN bas, envoi de la commande de lecture de registre, envoi d'un octet factice pour générer les impulsions d'horloge et récupérer la valeur, CSN haut. Pour lire `0x52`, le STM32 envoie `0xFF` (octet factice, ignoré par le périphérique) et reçoit sur MISO `01010010` = `0x52`. En HAL, `HAL_SPI_TransmitReceive(&hspi1, tx, rx, 1, 100)` échange un élément de données (un octet en mode 8 bits) avec un délai maximal de 100 ms.

**Durée idéale** : `t = nombre de bits / fréquence d'horloge`, hors délais logiciels et temps de chip select.

| Bits transférés | 1 MHz | 2 MHz | 4 MHz |
| --- | --- | --- | --- |
| 8 | 8 µs | 4 µs | 2 µs |
| 16 | 16 µs | 8 µs | 4 µs |
| 48 | 48 µs | 24 µs | 12 µs |

### Exemple SPI : radio nRF24L01+

L'émetteur-récepteur 2,4 GHz nRF24L01+ a deux interfaces : SPI entre le STM32 et la puce, et une liaison radio entre deux puces. SPI configure la radio et déplace des données vers ou depuis ses tampons ; il ne transporte pas le paquet dans l'air, et la durée SPI n'est pas la durée de transmission radio. Le registre STATUS revient pendant le premier octet de commande.

| Commande | Valeur | Rôle |
| --- | --- | --- |
| `R_REGISTER` | `0x00` | Lire un registre |
| `W_REGISTER` | `0x20` | Écrire un registre |
| `R_RX_PAYLOAD` | `0x61` | Lire les données reçues |
| `W_TX_PAYLOAD` | `0xA0` | Charger des données à émettre |
| `FLUSH_TX` / `FLUSH_RX` | `0xE1` / `0xE2` | Vider les files d'émission et de réception (FIFO) |
| `NOP` | `0xFF` | Aucune opération, permet de lire STATUS |

L'octet de commande combine par OU binaire le code de commande et l'adresse du registre : lecture `0x00 | adresse`, écriture `0x20 | adresse`. Le registre CONFIG est à l'adresse `0x00`, donc lire CONFIG envoie `0x00` et l'écrire envoie `0x20`.

**Lire CONFIG** (STATUS = `0x0E`, CONFIG = `0x0B`) : CSN bas, envoi de `0x00`, envoi de `0xFF` pour générer huit impulsions de plus, conservation du second octet reçu (`0x0B`), CSN haut. À 2 MHz, 16 cycles durent environ 8 µs. Décodage de `0x0B` = `00001011` :

| Bit | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Rôle | Réservé | Masque RX | Masque TX | Masque retries | CRC actif | Longueur CRC | Power up | Récepteur |
| Valeur | 0 | 0 | 0 | 0 | 1 | 0 | 1 | 1 |

CRC activé sur un octet, radio sous tension, configurée en récepteur. **Écrire** `0x0B` dans CONFIG : CSN bas, `0x20`, `0x0B`, CSN haut. **Charger une charge utile** de cinq octets (`19 64 00 FA 2C`) avec `0xA0` : 1 octet de commande plus 5 de données = 6 octets = 48 cycles, soit 12 µs à 4 MHz ; la radio doit ensuite encore émettre.

### I²C

I²C est synchrone sur deux lignes, **SCL** (horloge) et **SDA** (données). Plusieurs périphériques partagent le bus et sont choisis par leur **adresse** ; les données passent par octets suivis d'un bit d'acquittement. Les sorties sont **open-drain** : un appareil tire la ligne vers le bas ou la libère, et une résistance de pull-up la ramène à l'état haut. Une transaction commence par **START** (SDA passe de haut à bas pendant que SCL est haut) et se termine par **STOP** (SDA passe de bas à haut pendant que SCL est haut).

L'adresse standard est sur 7 bits, suivie d'un bit R/W (0 écriture, 1 lecture). Pour l'AHT20 à l'adresse `0x38` (`0111000`), l'octet envoyé vaut `0x70` en écriture et `0x71` en lecture. La HAL STM32 demande souvent l'adresse décalée d'un bit vers la gauche, ce qui explique `0x38` dans la fiche technique et `0x70` sur le bus.

Après chaque groupe de huit bits, le récepteur répond par un bit : **ACK** (SDA tiré à 0 au neuvième cycle) ou **NACK** (SDA laissé à 1). En lecture, le contrôleur acquitte les octets qu'il veut encore recevoir et envoie NACK sur le dernier avant STOP.

**Écrire un octet** (`0xAC` vers l'AHT20) : START, `0x70`, ACK, `0xAC`, ACK, STOP, soit 9 + 9 = 18 cycles, 180 µs à 100 kHz. Vitesses courantes : mode standard 100 kHz, rapide 400 kHz, rapide plus 1 MHz, haute vitesse 3,4 MHz, selon contrôleur, périphérique et câblage. Ces durées excluent START/STOP, le logiciel et l'éventuel étirement d'horloge.

### Exemple I²C : capteur AHT20

L'AHT20 mesure humidité relative et température et renvoie des valeurs numériques (adresse `0x38`, réponse de 7 octets). Commande de mesure : `AC 33 00`. La transaction compte 4 octets émis (adresse plus 3 de commande) : 4 × 9 = 36 cycles, soit 360 µs à 100 kHz. Après l'attente de fin de mesure, le STM32 lit 7 octets avec `0x71` : 9 + 7 × 9 = 72 cycles, soit 720 µs. Il acquitte les six premiers octets et envoie NACK sur le dernier, puis STOP.

| Octet | Contenu |
| --- | --- |
| `data[0]` | État |
| `data[1]`, `data[2]` | Humidité, bits 19 à 12 puis 11 à 4 |
| `data[3]` | Humidité bits 3 à 0 puis température bits 19 à 16 |
| `data[4]`, `data[5]` | Température bits 15 à 8 puis 7 à 0 |
| `data[6]` | Somme de contrôle CRC |

Les valeurs brutes sont des entiers de 20 bits convertis par les formules du constructeur en humidité (%RH) et température (°C). Il faut valider l'état et la somme de contrôle avant de faire confiance à la mesure.

### Gestion des erreurs

Une communication réelle peut perdre ou corrompre des données, dépasser un délai, viser une adresse invalide, présenter une mauvaise somme de contrôle, voir un périphérique se déconnecter ou déborder un tampon. Attendre sans fin gèle l'application si le périphérique est absent : chaque requête reçoit un **timeout** et un chemin d'erreur. Un **checksum** ou CRC détecte la corruption : l'émetteur le calcule, le récepteur le recalcule et compare ; en cas de différence, la donnée est invalide.

## Cours 5 — Actionneurs : moteurs et pilotes

Un **actionneur** convertit une commande électrique en action physique : moteur DC (rotation continue), servomoteur (position angulaire), moteur BLDC (rotation rapide), pas à pas, actionneur linéaire. Une broche GPIO fournit un signal logique, pas le courant d'un moteur : sans pilote, elle peut être endommagée, le moteur mal alimenté et le microcontrôleur perturbé par les courants. Le STM32 envoie des commandes au pilote, qui gère la puissance.

### Moteur DC et L298N

Le moteur DC se commande par la **direction** (polarité appliquée par le pilote) et la **vitesse** (rapport cyclique PWM, 0 % arrêt, 100 % commande maximale ; la vitesse réelle dépend aussi du moteur, de la charge et de l'alimentation). Le **L298N** est un double pont en H pour deux moteurs à balais : `ENA` active le moteur A et reçoit le PWM de vitesse, `IN1` et `IN2` donnent la direction, `OUT1`/`OUT2` vont au moteur, `VS` est l'alimentation moteur.

| Broche STM32F411 (BlackPill) | L298N |
| --- | --- |
| PB6 (TIM4_CH1, PWM) | ENA |
| PB12 (sortie GPIO) | IN1 |
| PB13 (sortie GPIO) | IN2 |
| GND | GND |

Règles : relier les masses du STM32 et du pilote, ne jamais alimenter le moteur par une broche GPIO, utiliser une alimentation externe adaptée sur `VS`, retirer le cavalier ENA si l'on veut du PWM.

| IN1 | IN2 | Moteur A |
| --- | --- | --- |
| LOW | LOW | Roue libre, désactivé |
| HIGH | LOW | Sens 1 |
| LOW | HIGH | Sens 2 |
| HIGH | HIGH | Freinage |

Le PWM se règle dans CubeMX (PB6 en TIM4_CH1) avec une cible de 20 kHz et `ARR = 9999`, puis la vitesse s'écrit dans le registre de comparaison du timer après démarrage du PWM. Remarque de vérification : la fréquence vaut `f_timer / ((PSC + 1)(ARR + 1))` ; avec 100 MHz et `ARR = 9999`, `PSC = 0` donne 10 kHz et non 20 kHz, et 20 kHz demanderait `ARR = 4999`. Le PSC de la diapositive est laissé à trouver ; le calcul se refait donc avec la formule.

### Servomoteur

Un servomoteur reçoit un signal qui fixe une position cible : environ 50 Hz, impulsion de 1 ms (une extrémité), 1,5 ms (centre) à 2 ms (l'autre extrémité). Fils usuels : masse, +5 V, signal PWM. Branchement : signal sur PB0 (TIM3_CH3), alimentation 5 V externe régulée (jamais la broche 3,3 V de la BlackPill), masses reliées. Avec une horloge timer de 100 MHz : `PSC = 99`, `ARR = 19999`, un tick de 1 µs et une période de 20 ms. La correspondance angle et impulsion est un exemple à calibrer selon la plage réelle du servo.

### Moteur BLDC et ESC

Un moteur sans balais (drones, robots, véhicules électriques, ventilateurs) commute électroniquement ; il exige un **variateur ESC**. Le STM32 génère la commande, l'ESC pilote les trois phases, le moteur tourne. L'ESC reçoit sa puissance de sa batterie, la masse de signal doit rejoindre celle du STM32, et la sortie BEC de l'ESC ne se branche à la BlackPill qu'après vérification de tension. Commande type en PWM de style servo : 1000 µs (gaz minimum), 1500 µs (intermédiaire), 2000 µs (gaz maximum) ; la plage, la séquence d'armement et la fréquence dépendent du micrologiciel de l'ESC. **PWM** est simple et convient aux projets d'initiation ; **DShot** est numérique, envoie une trame avec somme de contrôle et des valeurs de gaz définies, mais demande un timer et un DMA précis.

Côté logiciel, il faut séparer la logique applicative du code propre au matériel (par exemple une couche pilote moteur appelée par l'application).

## Révision active — Cours

1. **Pourquoi un résultat exact peut-il rester incorrect ?** Il arrive après l'échéance d'un système temps réel.
2. **Qui mesure, qui agit ?** Le capteur mesure ; l'actionneur produit l'effet physique.
3. **Que vaut la fréquence pour une période de 5 ms ?** 200 Hz.
4. **SP et PC sont-ils interchangeables ?** Non : pile et exécution sont deux fonctions distinctes.
5. **Une interruption garantit-elle une réaction immédiate ?** Non ; analyser masquage, priorités et latence.
6. **Pourquoi une écriture mémoire peut-elle allumer une LED ?** L'adresse peut désigner un registre GPIO.
7. **Quel intérêt du pipeline ?** Augmenter le débit de traitement d'instructions.
8. **Un pull-up donne quel niveau lors d'un appui vers GND ?** LOW, donc logique active à l'état bas.
9. **Un open-drain produit-il activement HIGH ?** Non, il libère la ligne ; le pull-up fournit le niveau haut.
10. **Combien de codes pour 12 bits ?** 4096, numérotés 0 à 4095.
11. **Pourquoi ajouter 1 à PSC et ARR ?** Le diviseur et le comptage représentés incluent zéro dans le mode étudié.
12. **Pourquoi utiliser deux seuils pour le ventilateur ?** Conserver l'état dans une bande intermédiaire et éviter les commutations répétées.
13. **Pourquoi envoyer `0xFF` pour lire un octet en SPI ?** Pour générer les huit impulsions d'horloge qui font sortir l'octet du périphérique.
14. **Que valent les commandes de lecture et d'écriture du registre CONFIG du nRF24L01+ ?** `0x00` et `0x20`.
15. **Pourquoi `0x38` devient-il `0x70` sur le bus I²C ?** L'adresse 7 bits est suivie du bit R/W : `0x38` décalé donne `0x70` en écriture et `0x71` en lecture.
16. **Combien de cycles pour écrire `0xAC` à l'AHT20, et quelle durée à 100 kHz ?** 18 cycles, soit 180 µs.
17. **Qui envoie le dernier NACK d'une lecture I²C ?** Le contrôleur, pour signaler la fin de la lecture avant STOP.
18. **Pourquoi un pilote entre le STM32 et un moteur ?** Une broche GPIO ne fournit pas le courant du moteur et risque d'être endommagée.
19. **Quelle largeur d'impulsion pour un servo centré ?** Environ 1,5 ms à 50 Hz.
