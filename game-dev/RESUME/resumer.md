# Conception de jeux vidéo — Résumé des cours

Mise à jour du 20 décembre 2026. Définitions, raisonnements et exemples des cours. Les exercices, commandes et comptes rendus pratiques sont réunis dans [le résumé TD/TP](resumer-tp.md).

## Chapitre 1 — Game design et expérience du joueur

### Concevoir et développer

Le **game design** définit les règles, actions, objectifs, difficultés et expériences d'un jeu. Le **game development** réalise le jeu avec programmation, ressources visuelles et audio, moteur, intégration et tests.

| Décision de conception | Réalisation correspondante |
| --- | --- |
| Le joueur peut sauter | Implémenter entrée, mouvement et interaction avec le sol |
| Un objet récompense l'exploration | Créer collecte, score et retour visuel |
| La difficulté augmente | Construire niveaux, ennemis et progression |
| Une action doit être compréhensible | Concevoir commandes, animation et feedback |

Le designer travaille sur gameplay, mécaniques, règles, niveaux, personnages, histoire, difficulté et expérience utilisateur. Les graphismes seuls ne déterminent pas la qualité du jeu.

### Gameplay et boucle de jeu

Le **gameplay** décrit les interactions possibles et la manière dont le monde répond aux choix du joueur. Les **3C** sont Camera, Controls et Character : la caméra, les commandes et les capacités du personnage doivent fonctionner ensemble.

La **gameplay loop** est une boucle de motivation : objectif → défi/action → résultat/récompense → nouvel objectif. Elle diffère de la boucle technique update/draw du programme.

Exemple de conception : explorer pour trouver une ressource, surmonter un obstacle, obtenir une capacité, puis accéder à une nouvelle zone. Chaque étape doit donner un objectif compréhensible et un retour cohérent.

### Motivation, attentes et playtesting

Le joueur peut rechercher défi, histoire, découverte, exploration, interaction, coopération, compétition ou émotion. Les récompenses incluent objet, capacité, feedback sonore/visuel ou sentiment d'accomplissement.

Les attentes étudiées sont cohérence, règles compréhensibles, liberté maîtrisée, progression, immersion, difficulté équilibrée et participation active. Une difficulté élevée n'est pas automatiquement injuste ; le joueur doit comprendre ses possibilités et les raisons d'un échec.

Le **playtesting** évalue expérience, difficulté, compréhension et commandes auprès de joueurs variés. Le débogage recherche et corrige les défauts techniques. Les deux activités sont complémentaires. Un retour exploitable décrit précisément le problème observé, le contexte et son effet.

## Chapitre 1 — Idées, GDD et outils

### Brainstorming

Le brainstorming cherche d'abord plusieurs idées : différer le jugement, favoriser la quantité, accueillir les idées inhabituelles et construire à partir des propositions. La sélection vient ensuite selon l'expérience visée et les contraintes de temps, équipe et outils.

### Game Design Document

Le **GDD** est une référence de conception qui précise le jeu et permet à l'équipe de travailler dans une même direction. Sa structure est adaptable ; le cours propose les rubriques suivantes.

| Rubrique | Questions à traiter |
| --- | --- |
| Vue d'ensemble | Titre, genre, public, plateforme, objectif et originalité |
| Mécaniques | Actions, règles, ressources, victoire et défaite |
| Intelligence du jeu | Réactions des ennemis, PNJ et environnement |
| Éléments du jeu | Personnages, objets, niveaux, sons, animations et interface |
| Histoire | Univers, motivations, conflit et événements |
| Progression | Missions, difficulté, récompenses et déblocages |
| Menus et systèmes | Démarrer, pause, reprise, options et sauvegarde selon le jeu |

Un GDD ne doit pas seulement raconter une histoire : il décrit comment le joueur agit et comment le système réagit. La conception et l'implémentation doivent rester cohérentes pendant les itérations.

Les outils sont des catégories complémentaires : moteur de jeu, IDE, dessin et animation, modélisation, audio, gestion de versions, tests et profilage. Le choix dépend du projet ; une liste d'outils ne remplace pas la définition des mécaniques.

## Chapitre 2 — Sprites et animation

### Sprite et sprite sheet

Un **sprite** représente un objet visuel, souvent indépendant de la grille du décor. Une **frame** est une image de son animation ; une **sprite sheet** regroupe plusieurs frames dans une seule image.

Création : choisir les dimensions, dessiner une silhouette lisible, ajouter couleurs et détails, conserver un fond transparent et exporter dans un format adapté comme PNG. Des frames de taille cohérente simplifient le découpage et limitent les sauts visuels.

| Élément | Signification |
| --- | --- |
| Taille de frame | Largeur et hauteur de chaque image découpée |
| Colonne | Position horizontale de la frame dans la feuille |
| Ligne | Séquence ou direction choisie dans l'organisation du cours |
| Durée de frame | Temps pendant lequel l'image reste affichée |

Pour une feuille de 320 × 96 px avec des frames de 32 × 32, il y a 10 colonnes et 3 lignes. La deuxième ligne a l'indice 1 si le comptage commence à zéro.

```text
sourceX = indiceFrame × largeurFrame
sourceY = indiceLigne × hauteurFrame
indiceFrame = (indiceFrame + 1) modulo nombreFrames
```

Avec une frame toutes les 100 ms, l'animation avance à 10 frames/s ; ce rythme est indépendant du nombre de rafraîchissements de l'écran. Il faut gérer le temps, pas seulement incrémenter l'image à chaque appel de rendu.

### Dessiner un fragment dans Canvas


![Découpage d'une feuille de sprites avec drawImage](figures/game-spritesheet.png)

```javascript
ctx.drawImage(image,
  sourceX, sourceY, frameWidth, frameHeight,
  screenX, screenY, frameWidth, frameHeight);
```

Les coordonnées source choisissent le fragment de la feuille ; les coordonnées destination placent et dimensionnent ce fragment à l'écran. Attendre le chargement de l'image avant de l'utiliser.

## Chapitre 2 — Tiles, scène et caméra

### Construire un monde avec une grille

Une **tile** est une petite image réutilisable du décor. Un **tileset** réunit ces images ; une **tilemap** organise leurs identifiants dans une grille. Contrairement au sprite indépendant, une tile appartient souvent à la structure répétée d'un environnement.

Une scène définit dimensions des tiles, tileset, taille de la carte, grille visuelle et grille logique. La **grille visuelle** détermine le dessin ; la **grille logique** décrit obstacle, passage, danger ou autre propriété. Une apparence seule ne doit pas servir d'unique règle de collision.

### Défilement et coordonnées

La carte peut dépasser l'écran. La caméra définit le viewport visible et se déplace dans le monde. On conserve les positions du monde, puis on calcule leur représentation à l'écran.

```text
x_ecran = x_monde − x_camera
y_ecran = y_monde − y_camera
```

Exemple du cours : objet en (96,64), caméra en (64,32), donc affichage en (32,32). Déplacer la caméra change la vue, pas la position réelle de l'objet dans le monde.

Pour une tile de largeur tw et hauteur th, la cellule (colonne, ligne) a pour origine orthogonale (colonne × tw, ligne × th). Dessiner seulement les cellules qui rencontrent le viewport réduit le travail de rendu ; les bords partiellement visibles doivent rester inclus.

### Projection isométrique


![Projection isométrique : de la grille (i, j) à l'écran](figures/game-isometrique.png)

Des tiles en losange donnent une impression de profondeur dans un rendu 2D. Pour les indices de grille (i,j) et une tile de largeur w, hauteur h :

```text
x = (i − j) × w / 2
y = (i + j) × h / 2
```

Ajouter ensuite l'origine de scène et retirer le décalage de caméra. Exemple : i=2, j=1, w=64, h=32 donne (32,48) avant ces décalages. Une projection isométrique ne transforme pas automatiquement le modèle en véritable scène 3D.

## Chapitre 3 — Physique des corps rigides

### Corps rigide et mouvement

Un corps rigide garde forme et taille sous l'effet des forces. Il se déplace par **translation** et **rotation**. Propriétés : dimensions, masse, position, vitesse, accélération, gravité, élasticité.

```text
p_new = p + v · Δt        F = m · a        F_g = m · g
```

En jeu, la gravité est souvent ajustée pour le gameplay plutôt que fixée à sa valeur réelle.

| Type de corps | Comportement | Usage |
| --- | --- | --- |
| Statique | Ne bouge pas sous la simulation | Sol, murs, plateformes fixes |
| Dynamique | Réagit aux forces, à la gravité et aux collisions | Caisses, balles |
| Cinématique | Mouvement piloté par le code, pas par les forces | Plateformes mobiles |

### Moteur physique

Bibliothèque qui simule la mécanique classique. 2D : Box2D, Box2DWeb, Matter.js. 3D : PhysX, Bullet. Cycle à chaque pas : **appliquer les forces → détecter les collisions → résoudre les collisions → mettre à jour position, vitesse, rotation**.

## Chapitre 3 — Détection de collisions

Tester toutes les paires de n objets coûte **O(n²)**. Approche en deux phases :

| Phase | Méthode | Résultat |
| --- | --- | --- |
| Large (broad) | Volumes englobants simples (AABB, OBB, cercle, sphère) ; grilles, quadtrees, BVH, Sweep and Prune | Paires candidates |
| Étroite (narrow) | Tests géométriques précis : SAT, GJK | Contact, normale, profondeur de pénétration |

La phase large réduit beaucoup de tests en pratique, mais le pire cas reste O(n²). **SAT** : deux objets convexes disjoints admettent un axe sur lequel leurs projections ne se chevauchent pas.

**Tunneling** : un objet rapide traverse un mur entre deux pas de simulation. La détection **continue** (CCD) analyse la trajectoire entre deux pas, au lieu des seules positions discrètes.

## Chapitre 3 — Box2DWeb


![Hiérarchie Box2DWeb et cycle d'une étape de simulation](figures/game-box2d.png)

Hiérarchie : **World → Body → Fixture → Shape**.

| Élément | Rôle |
| --- | --- |
| Shape | Géométrie de collision (cercle, rectangle, polygone), sans propriétés physiques |
| Fixture | Lie la forme au corps : densité, friction, restitution, filtrage |
| Body | Position, rotation, vitesse ; type statique, dynamique ou cinématique |
| World | Gravité, collisions, mise à jour des corps |

```js
var world = new b2World(new b2Vec2(0, 9), true);
var fixDef = new b2FixtureDef();
fixDef.density = 1; fixDef.friction = 0.4; fixDef.restitution = 0.2;
var groundDef = new b2BodyDef();
groundDef.type = b2Body.b2_staticBody;
groundDef.position.Set(400 / scale, 280 / scale);
var shape = new b2PolygonShape();
shape.SetAsBox(200 / scale, 20 / scale);   // demi-largeur, demi-hauteur
fixDef.shape = shape;
world.CreateBody(groundDef).CreateFixture(fixDef);
```

Points pièges : Box2D travaille en unités **MKS** (mètres, kilogrammes, secondes) ; `scale` = pixels par mètre, choisi par le programmeur. La position désigne le **centre** du corps. `SetAsBox` prend les **demi**-dimensions. Une boucle de jeu reste nécessaire pour animer ; `b2DebugDraw` dessine les corps sur le canvas.

Un `b2ContactListener` déclenche du code sur `BeginContact`, `EndContact`, `PreSolve`, `PostSolve` (score, son, changement de couleur), puis s'enregistre par `world.SetContactListener(listener)`. Exemples dans `COURS/Chapter3-Demo/`.

## Chapitre 4 — WebGL et jeux 3D dans le navigateur

![Pipeline scène, caméra et rendu](figures/game-webgl-pipeline.png)

WebGL est une API JavaScript du navigateur, accessible via le contexte graphique d'un `canvas`, pour dessiner en utilisant le GPU. Un rendu bas niveau prépare les sommets dans des buffers, les transformations dans des matrices et le programme de dessin dans des shaders GLSL ES. Un mesh rassemble sommets et polygones ; matériaux, textures et lumières définissent son apparence.

La caméra choisit le point de vue. La matrice de vue décrit la caméra dans la scène et la matrice de projection transforme le volume 3D vers le viewport 2D. La perspective réduit l'apparence des objets lointains ; la projection orthographique conserve leur taille. Les plans near et far bornent le frustum visible.

Three.js est une bibliothèque de plus haut niveau au-dessus de WebGL : `Scene`, `Camera`, `Renderer`, `Geometry` et `Material` aident à organiser le rendu et masquent plusieurs tâches de bas niveau. Un jeu complète ce rendu par entrées, règles, animation, physique et interface. La boucle planifiée avec `requestAnimationFrame` recueille l'entrée, met à jour l'état, puis rend la scène. WebGL fait le rendu ; il ne simule pas la physique.

Des modèles et animations peuvent être chargés depuis des formats comme GLTF/GLB, OBJ ou FBX selon les outils. Pour maintenir une cadence stable, réduire les géométries et textures inutiles, réutiliser les ressources, limiter les appels de rendu et ombres coûteuses, puis libérer les ressources inutilisées.

## Chapitre 5 — Moteurs de jeu et Unity

Un moteur regroupe des systèmes réutilisables pour le rendu, la physique, l'audio, l'animation, les entrées, le scripting et les ressources. Il évite de reconstruire toutes ces fonctions, tout en apportant ses propres outils et contraintes.

Unity est un environnement de développement temps réel 2D/3D dont les scripts utilisent principalement C#. Un projet organise scènes, `GameObject`, composants, scripts et assets. L'éditeur sert à créer et configurer ; le runtime charge les scènes et exécute les comportements ; le build prépare l'application pour une plateforme cible.

Le rendu comprend matériaux, textures, éclairage, caméras et pipelines (Built-in, URP, HDRP). En physique, un `Rigidbody` participe à la simulation, un `Collider` définit une forme de contact et un trigger détecte un chevauchement sans réponse physique. Les systèmes 2D et 3D sont distincts. Les scripts définissent les règles et réactions ; les systèmes d'animation, audio et effets complètent l'expérience.

## Chapitre 5 — Guides Unity 0 à 6

Les sept guides du Dr Delloul accompagnent le chapitre 5 et les travaux pratiques d'Unity (PW). Ils avancent de l'éditeur aux effets spéciaux.

### Guide 0 — Prise en main de l'éditeur

Créer un projet dans **Unity Hub** (modèle 3D standard ou Universal 3D), puis enregistrer la scène (`MainScene`) dans un dossier `Scenes`. Fenêtres de l'éditeur :

| Fenêtre | Rôle |
| --- | --- |
| Scene | Voir et modifier l'environnement |
| Game | Prévisualiser avec la caméra du joueur |
| Hierarchy | Lister les `GameObject` de la scène |
| Inspector | Voir et modifier propriétés et composants |
| Project | Parcourir fichiers et ressources |
| Console | Erreurs, avertissements et messages |

La vue Scène sert à éditer et se parcourt librement ; la vue Jeu montre ce que voit la caméra active. Navigation : clic droit maintenu et déplacement pour tourner, clic droit avec W, A, S, D, Q, E pour se déplacer, clic milieu pour faire glisser la vue, molette pour zoomer, `F` pour centrer sur l'objet sélectionné. Un `GameObject` est l'élément de base (personnage, caméra, lumière, sol, solide 3D). Tout objet a un composant `Transform` (position, rotation, échelle) manipulé par les outils Déplacer (W), Tourner (E) et Redimensionner (R). Un cube a aussi `Mesh Filter` (la géométrie) et `Mesh Renderer` (l'affichage : matériaux, ombres, visibilité). L'Inspector montre `Tag` (étiquette comme `Player`), `Layer` (groupes pour le rendu et le filtrage physique) et `Static` (objet considéré immobile pour l'éclairage et la navigation) ; la case à cocher active ou désactive l'objet.

### Guide 1 — Importer des ressources

Les ressources (modèles 3D FBX ou OBJ, images PNG, JPG, TGA, sons, polices) sont stockées dans `Assets/`, que l'on organise en dossiers (`Scenes`, `Models`, `Textures`, `Materials`). Sources citées : Unity Asset Store (via le Package Manager), Sketchfab, Poly Haven, CGTrader. Trois façons d'importer : glisser-déposer dans le dossier, menu `Assets > Import New Asset`, Package Manager pour l'Asset Store. Importer ne place pas l'objet dans le jeu : il faut le glisser dans la scène puis régler son Transform.

Une **texture** est une image 2D qui donne couleurs et détails à une surface ; un **matériau** définit comment elle est rendue (shader, Base Map, Metallic, Smoothness). Créer un matériau (`Create > Material`), glisser l'image dans le champ Base Map, puis l'appliquer en le déposant sur l'objet ou dans le `Mesh Renderer` (Materials, Element 0). Les matériaux d'un modèle importé ne sont pas toujours assignés automatiquement ; certains modèles ont plusieurs parties et plusieurs emplacements de matériau à remplir.

### Guide 2 — Terrain

Créer un terrain avec `3D Object > Terrain`. Réglages : largeur, longueur, hauteur maximale, résolution de la carte de hauteur. Sculpter avec Paint Terrain (Raise or Lower Terrain), en jouant sur la taille, l'opacité et la forme du pinceau. Peindre des textures : Paint Texture, Edit Terrain Layers, Create Layer (herbe, sable, roche, terre, neige). Ajouter des arbres : Paint Trees, Edit Trees, Add Tree avec un prefab, puis peindre en réglant densité et variations de hauteur et de largeur (forêt dense, petit bosquet, zone ouverte).

### Guide 3 — Physique et collisions

Un **Rigidbody** soumet un objet à la physique (gravité, forces) : `Mass`, `Use Gravity`, `Is Kinematic` (la physique ne commande plus son mouvement) et `Constraints` (blocage d'axes de déplacement ou de rotation). Un **Collider** donne la forme de contact : Box, Sphere, Capsule, Mesh. Une collision bloque physiquement deux objets ; un **trigger** (`Is Trigger`) détecte l'entrée ou la sortie d'une zone sans blocage (entrer dans une porte, ramasser un objet).

Exercice du guide : un cube avec Rigidbody et une sphère avec seulement un Collider, tous deux placés en hauteur. Seul le cube tombe : sans Rigidbody, la sphère n'est pas simulée par la physique et reste immobile. Les **matériaux physiques** (`Create > Physics Material`, déposés sur un Collider) règlent le frottement dynamique, le frottement statique et le rebond (`Bounciness`).

### Guide 4 — Scripts C#

Les scripts héritent de `MonoBehaviour`. `Start()` s'exécute une fois à l'initialisation, `Update()` à chaque image tant que le script est actif ; `Debug.Log()` écrit dans la Console. On crée un script dans `Assets/Scripts` puis on l'attache à un objet.

Déplacement d'une capsule `Player` avec les touches fléchées : `PlayerMovement` lit `Keyboard.current` (nouveau système d'entrée, `UnityEngine.InputSystem`), construit un `Vector3 movement` et appelle `transform.Translate(movement * speed * Time.deltaTime)` ; multiplier par `Time.deltaTime` rend la vitesse indépendante du nombre d'images par seconde.

Objet à ramasser : une sphère ou un cube nommé `Collectible` avec `Is Trigger` activé et le script `Collectible` qui, dans `OnTriggerEnter(Collider other)`, teste `other.CompareTag("Player")`, écrit un message et appelle `Destroy(gameObject)`. Le joueur doit avoir le tag `Player`, un Collider et un Rigidbody (en mode `Is Kinematic`) pour que le trigger se déclenche.

### Guide 5 — Squelette et animations

Le **rigging** crée le squelette d'un personnage 3D : un maillage visible (mesh), un squelette d'os hiérarchisés (tête, colonne, bras, jambes) et le **skinning**, qui relie le maillage aux os. Les animations sont des **Animation Clips** (idle, walk, run, jump). Importer un personnage FBX déjà riggé, régler le type d'animation du Rig sur **Humanoid** avec l'Avatar créé depuis ce modèle, activer `Loop Time` dans l'onglet Animation et valider avec Apply.

Un **Animator Controller** (`AC_Player`) gère les états et leurs transitions : états Idle (par défaut) et Walk, paramètre flottant `Speed`, transition Idle vers Walk (`Has Exit Time` désactivé, condition `Speed > 0.1`) et Walk vers Idle (`Speed < 0.1`). Montage : un `GameObject` vide `Player` porte le script, le personnage est son enfant avec l'Animator et le contrôleur, `Apply Root Motion` est désactivé (le script déplace l'objet, l'Animator ne gère que l'animation). Le script cherche l'Animator avec `GetComponentInChildren<Animator>()`, déplace le joueur avec les touches W, A, S, D, l'oriente avec `Quaternion.LookRotation`, et envoie `animator.SetFloat("Speed", …)`.

### Guide 6 — Effets spéciaux et particules

Les effets (feu, fumée, pluie, étincelles, poussière, magie) rendent l'environnement plus crédible et donnent un retour visuel au joueur. Le **Particle System** (`Effects > Particle System`) gère un grand nombre de petites particules (position, couleur, transparence, taille, durée de vie, rotation, vitesse) via des modules :

| Module | Rôle et paramètres |
| --- | --- |
| Main | `Duration`, `Looping`, `Start Lifetime`, `Start Speed`, `Start Size`, `Start Color`, `Gravity Modifier`, `Simulation Space` |
| Emission | `Rate over Time`, `Rate over Distance`, `Bursts` |
| Shape | Zone ou volume d'émission (cône par exemple) |
| Color over Lifetime, Size over Lifetime | Évolution de la couleur (jaune, orange, rouge, transparence croissante) et de la taille (qui diminue) |

Effet de feu : boucle activée, vitesse de départ 1, couleur orange, forme en cône, dégradé de couleur et taille décroissante. Avec une texture : importer le sprite de feu, créer un matériau avec le shader **Alpha Blended**, l'affecter dans le module Renderer, puis animer avec **Texture Sheet Animation** en mode Grid (nombre de colonnes et de lignes de la feuille de sprites, par exemple 5 par 5).

## Révision active — Cours

1. **Gameplay loop ou game loop ?** Motivation et progression pour la première ; mise à jour et rendu pour la seconde.
2. **Combien de frames dans une ligne de 320 px avec des frames de 32 px ?** 10.
3. **Pourquoi séparer grille visuelle et logique ?** Changer une texture ne doit pas modifier involontairement les règles du monde.
4. **Pourquoi soustraire la caméra ?** Pour convertir une position du monde dans le repère de l'écran.
6. **Que mesure le playtesting ?** La qualité de l'expérience et sa compréhension, en complément de la recherche de bugs.
7. **Pourquoi la sphère sans Rigidbody ne tombe-t-elle pas ?** Un Collider seul définit une forme de contact mais ne soumet pas l'objet à la gravité.
8. **Collision ou trigger ?** La collision bloque physiquement ; le trigger détecte un chevauchement sans blocage.
9. **Pourquoi multiplier le déplacement par `Time.deltaTime` ?** Pour que la vitesse ne dépende pas du nombre d'images par seconde.
10. **Quel paramètre pilote la transition entre Idle et Walk ?** Le paramètre flottant `Speed`, avec des seuils de 0,1 et `Has Exit Time` désactivé.
