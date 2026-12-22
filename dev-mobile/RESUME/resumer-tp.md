# Développement mobile — Résumé des TD et TP

Mise à jour du 22 décembre 2026. Méthodes de résolution, étapes pratiques et pièges des travaux dirigés et pratiques. Le [résumé des cours](resumer.md) conserve les chapitres théoriques. Les ajouts pédagogiques sont distingués des observations présentes dans les supports.

## TD1 — Méthode de résolution des exercices

### Procédure

1. Identifier les données : résolution, diagonale, dimensions physiques ou densité.
2. Garder la même orientation pour largeur et hauteur dans toutes les unités.
3. Calculer la densité manquante, puis convertir chaque dimension.
4. Vérifier les unités et arrondir seulement à la fin.
5. Distinguer une densité exacte calculée d'une classe Android approximative.

### Exemples calculés

| Énoncé | Calcul | Résultat |
| --- | --- | --- |
| 200 px à 320 dpi | 200 × 160 / 320 | 100 dp |
| 120 dp à 240 dpi | 120 × 240 / 160 | 180 px |
| 480 × 800 px et 600 × 1000 dp | 480 × 160 / 600, confirmé par l'autre dimension | 128 dpi |
| dp = 4 × px | 4 = 160 / dpi | 40 dpi, cas théorique |
| 720 × 1280 px et 360 × 640 dp | 720 × 160 / 360 | 320 dpi |
| 1280 × 720 px, diagonale 4 pouces | sqrt(1280² + 720²) / 4 | Environ 367,15 PPI |

Pour le dernier exemple, les dimensions logiques obtenues en assimilant dpi et PPI sont environ **557,81 × 313,77 dp**. Le corrigé local indique une diagonale de 1452,67 px, mais le calcul donne environ **1468,60 px** ; les résultats qui en dépendent ont été rectifiés ici.

Pour une icône de 0,5 pouce dans le modèle de l'exercice : taille_px = 0,5 × dpi. On obtient 60, 80, 120, 160, 240 et 320 px dans l'ordre ldpi à xxxhdpi, soit 80 dp dans ce modèle de référence.

Si les dimensions physiques horizontale et verticale sont données séparément, vérifier la cohérence des rapports pixels/pouces sur les deux axes. Un simple quotient de diagonales peut masquer des données incompatibles. Le corrigé du TD contient aussi une variante d'énoncé et des inversions d'orientation : toujours repartir de la question originale.

## TP1 — Projet Android et cycle de vie

### Organisation du projet

Le TP crée un projet **Empty Views Activity**, en Java ou Kotlin, avec une interface XML. Gradle construit le projet et résout ses dépendances ; le SDK fournit les outils et API Android ciblés.

| Élément | Rôle |
| --- | --- |
| AndroidManifest.xml | Déclarations de l'application et de ses composants, dont les activités |
| MainActivity.java | Comportement de l'activité |
| res/layout | Description XML des vues |
| res/drawable | Images et ressources graphiques |
| res/mipmap | Icônes de lancement |
| res/values | Chaînes, couleurs, styles et autres valeurs |
| res/xml | Configurations XML selon leur usage |

`setContentView(R.layout.activity_main)` associe l'activité à son interface. L'intent-filter avec MAIN et LAUNCHER désigne l'activité de lancement. Les ressources audio ne sont pas toutes à placer dans drawable : des fichiers bruts peuvent relever de res/raw. Référence : [Android — organisation des ressources](https://developer.android.com/guide/topics/resources/providing-resources).

### Cycle de vie à mémoriser


![Cycle de vie d'une activité](figures/mobile-cycle-vie.png)

```text
Premier affichage : onCreate → onStart → onResume
Perte du premier plan : onPause
Activité devenue invisible : onStop
Retour après arrêt : onRestart → onStart → onResume
Destruction normale de l'instance : onDestroy
```

`onCreate` initialise l'activité ; `onStart` correspond à sa visibilité ; `onResume` à son interaction au premier plan. `onPause` et `onStop` permettent d'adapter les traitements au changement d'état. `onDestroy` n'est pas garanti si le processus est tué : ce n'est pas un point fiable unique pour enregistrer des données importantes. Une notification n'entraîne pas systématiquement onPause ; le comportement dépend de l'interaction et de la visibilité. Référence : [Android — cycle de vie](https://developer.android.com/guide/components/activities/activity-lifecycle).

Le TP observe ces transitions via `Log.d` et Logcat. Un émulateur exige une configuration compatible ; un téléphone réel avec débogage USB autorisé constitue une autre voie d'exécution. Les observations d'un appareil ne remplacent pas les règles générales du cycle de vie.

## TP2 — Interface XML et calcul du double

### Éléments d'interface

Le TP construit une application qui lit un nombre et affiche son double. Le layout XML décrit les vues ; l'activité Java définit le comportement.

| Élément | Fonction dans le TP |
| --- | --- |
| LinearLayout / LinearLayoutCompat | Organiser les enfants verticalement ou horizontalement |
| TextView | Afficher titre, libellé ou résultat |
| EditText | Recueillir la saisie |
| Button | Déclencher le calcul |
| Identifiant XML | Relier une vue à `R.id...` dans Java |
| colors.xml | Centraliser une couleur réutilisable par `@color/result` |

`match_parent` occupe l'espace offert par le parent ; `wrap_content` dimensionne selon le contenu. Garder dp pour les dimensions et sp pour le texte. Le champ `inputType="numberDecimal"` oriente la saisie, mais ne remplace pas toutes les validations de la valeur.

### Du clic au résultat

Après `setContentView`, `findViewById` récupère les vues du layout. Le TP associe le clic à `public void computeDouble(View view)` via `android:onClick="computeDouble"`.

```text
Clic → lire getText().toString().trim()
     → refuser une chaîne vide
     → convertir en double
     → calculer 2 × valeur
     → afficher avec TextView.setText
```

Un `Toast` informe l'utilisateur d'une saisie manquante. Le code fourni vérifie le vide ; une conversion peut encore lever `NumberFormatException` pour une chaîne invalide. Une application robuste doit aussi vérifier la conversion et les résultats numériques. Cet ajout est un point de vigilance, pas une fonctionnalité déjà présente dans le PDF.

## TP3 — Deux activités, Intent et transmission de données

### Organisation

L'application d'exercice « My Health Coach » contient une activité de saisie et une activité de résultat. La première lit une masse en kg et une taille en cm ; elle calcule un indice puis le transmet à l'autre activité. Le mot « width » du document doit être compris ici comme **weight**, la masse, et non une largeur.

```text
taille_m = taille_cm / 100
indice = masse_kg / (taille_m × taille_m)
```

Exemple purement numérique : 75 kg et 180 cm donnent 75 / 1,8² ≈ **23,15**. Cet exemple sert à étudier les conversions et le transfert de données dans l'application ; il ne constitue pas une interprétation médicale.

### Écouteur et Intent explicite


![Intent explicite et intent implicite](figures/mobile-intent.png)

Le TP2 reliait le clic dans XML ; le TP3 utilise aussi un écouteur Java : `computeButton.setOnClickListener(this::compute)`. Les vues doivent être initialisées avant l'installation de l'écouteur.

```java
Intent intent = new Intent(this, ResultActivity.class);
intent.putExtra("EXTRA_BMI", indice);
startActivity(intent);
```

`Intent` désigne ici explicitement l'activité à ouvrir. L'extra associe une clé à une valeur ; la même clé et un type compatible doivent être utilisés à la réception.

```java
double indice = getIntent().getDoubleExtra("EXTRA_BMI", 0.0);
```

Le TP lit cet extra dans `onStart`, après l'initialisation des TextView dans `onCreate`, puis formate l'affichage à deux décimales. La valeur par défaut 0,0 ne démontre pas qu'un extra était présent : il faut prévoir le comportement si la donnée manque.

### Validation, suppression et navigation

Le bouton Delete vide les champs avec `setText("")`. Avant de calculer, vérifier des chaînes non vides, une conversion correcte et des valeurs strictement positives, notamment la taille pour éviter une division par zéro.

Le bouton Back du PDF démarre une nouvelle MainActivity. Cela peut empiler une autre instance ; pour simplement revenir à l'activité de saisie déjà présente sous l'activité résultat, `finish()` correspond au comportement de fermeture de l'écran courant.

Le sujet annonce un affichage d'interprétation, mais le code visible de ResultActivity met seulement à jour le texte numérique : `interpretationText` est initialisé sans règle d'interprétation dans l'extrait fourni. Il ne faut pas présenter cette fonctionnalité comme déjà implémentée.

## TP4 — Smart Campus : interfaces XML et deux activités

Le TP4 réalise l'application **Smart Campus** : une page d'accueil étudiante et un écran de modification du profil, d'abord en XML, puis reliés en Java.

### Interface principale

Créer un projet `SmartCampus` (Empty Views Activity, Java ou Kotlin selon l'enseignant), préparer `res/drawable/bg_header.xml` (fond `#4F46E5`, coins de 20 dp) et `bg_card.xml` (fond blanc, coins de 15 dp), ajouter l'image `profile` dans `res/mipmap`. La structure est un `ScrollView` contenant un `LinearLayout` vertical, puis :

| Section | Composants |
| --- | --- |
| En-tête | `FrameLayout` de 190 dp avec `bg_header`, trois `TextView` (SMART CAMPUS, message de bienvenue, texte secondaire), photo en haut à droite avec `layout_gravity` valant `end` et `top` |
| Carte de profil | `LinearLayout` vertical avec `bg_card`, titre « Mon profil », `RelativeLayout` (photo et quatre `TextView` : nom, formation, matricule, e-mail), bouton « Modifier mon profil » |
| Mon activité | `GridLayout` à trois colonnes (`columnCount="3"`), trois cartes valeur et titre : cours, moyenne, absences |
| Mes cours | `GridLayout` à deux colonnes, six boutons de 85 dp avec couleurs différentes, `columnWeight` et `columnSpan`, identifiants `btnRobotique`, `btnIA`, `btnReseaux`, `btnCloud` |
| Notes | Bouton « Consulter mes notes », `match_parent`, 55 dp, `#4F46E5`, texte blanc de 16 sp |

### Écran EditProfile et logique Java

`activity_edit_profile.xml` : `ScrollView` et `LinearLayout` vertical avec une `ImageView` et un bouton pour choisir la photo, trois `EditText` (nom et prénom, matricule, e-mail), un `RadioGroup` de quatre spécialités, un `RadioGroup` de deux niveaux (Licence, Master 2) et un bouton « Enregistrer ».

En Java : `MainActivity` déclare ses vues, les récupère avec `findViewById()`, ouvre `EditProfile` par un Intent explicite en y joignant les valeurs actuelles, puis récupère les informations modifiées au retour. `EditProfile` lit les extras, coche le bon `RadioButton` selon la spécialité et le niveau (`rgSpecialite.check(R.id.rbInfo)` selon la valeur reçue), affiche la photo existante si l'extra `image` n'est pas vide, et lance `ACTION_OPEN_DOCUMENT` avec `CATEGORY_OPENABLE` et le type `image/*` (`startActivityForResult` avec le code 100). Dans `onActivityResult`, il récupère l'URI de l'image et appelle `takePersistableUriPermission` pour garder l'accès en lecture.

Pièges : le profil de départ indique « Ingenieur 2 », mais le formulaire ne propose que Licence et Master 2, donc un choix de niveau est nécessaire avant l'enregistrement. Les boutons de cours et de notes n'ont pas d'action demandée dans l'énoncé.

## TP — Base de données SQLite et opérations CRUD

Ce TP crée une base `Student_db` avec une table `student_table` (`ID` entier clé primaire à incrémentation automatique, `NAME`, `SURNAME`, `NOTE` décimal) et les opérations **CRUD** (Create, Read, Update, Delete) pour gérer des étudiants.

### Classe DatabaseHelper

La classe `DatabaseHelper` hérite de `SQLiteOpenHelper` et déclare le nom de la base, celui de la table et les constantes de colonnes `COL_1` à `COL_4`.

| Méthode | Rôle |
| --- | --- |
| `onCreate(db)` | `CREATE TABLE` avec `db.execSQL` |
| `onUpgrade(db, old, new)` | Supprime l'ancienne table (`DROP TABLE IF EXISTS`) puis la recrée ; utile quand la structure évolue (colonne ajoutée, type changé) |
| `insertData(name, surname, note)` | `ContentValues` puis `db.insert` ; renvoie vrai si le résultat n'est pas `-1` |
| `getAllData()` | `rawQuery("SELECT * FROM …", null)` renvoie un `Cursor` ; `null` signifie aucun filtre |
| `updateData(id, …)` | `db.update` avec la clause `ID = ?` ; renvoie vrai si au moins une ligne est modifiée |
| `deleteData(id)` | `db.delete` avec `ID = ?` ; renvoie le nombre de lignes supprimées |

`ContentValues` stocke les valeurs avant insertion, comme un tableau clé et valeur. Le `?` de la clause `where` avec `new String[]{id}` est indispensable : il évite les **injections SQL**. `rowsAffected` vaut 1 (ou plus) si l'identifiant existe et 0 sinon. Un `Cursor` parcourt les lignes retournées une par une.

Dans le code de l'énoncé, la chaîne de `CREATE TABLE` est mal fermée (`"NAME TEXT …`) ; vérifier les guillemets et les espaces, sinon la table n'est pas créée. Notez aussi que `onUpgrade` supprime les données existantes.

### MainActivity

1. Déclarer `DatabaseHelper myDb`, les `EditText` et les boutons, puis dans `onCreate()` créer `myDb = new DatabaseHelper(this)` et associer les vues avec `findViewById()`.
2. Une méthode `studentHandler(View v)` centralise les clics et choisit selon `v.getId()` :
   - ajout (`butAdd`) : lit nom, prénom et note, appelle `insertData` et affiche un `Toast` de réussite ou d'échec ;
   - consultation (`butAff`) : appelle `getAllData()`, affiche une erreur si `getCount() == 0`, sinon parcourt avec `while (res.moveToNext())` en construisant le texte dans un `StringBuilder` (plus efficace que la concaténation avec `+`), l'affiche avec `showMessage` et ferme le curseur avec `res.close()` ;
   - modification (`butModifier`) : lit l'identifiant et les nouvelles valeurs, appelle `updateData` et informe par `Toast` ;
   - suppression (`butSupp`) : appelle `deleteData` ; plus de 0 ligne supprimée confirme, sinon l'identifiant n'existe probablement pas.
3. `showMessage(title, message)` utilise `AlertDialog.Builder` avec `setCancelable(true)` (fermeture par retour ou clic extérieur), `setTitle`, `setMessage` et `show()`.

## TP — Quiz Sport avec XML et Java

L'application **Quiz Sport** permet de choisir un sport et un niveau, de répondre à trois questions à choix multiples, de suivre la progression, de confirmer et de voir un score. Elle exerce `TextView`, `Button`, `Spinner`, `RadioGroup`, `RadioButton`, `CheckBox`, `ProgressBar` et `AlertDialog`. Les fichiers sont `activity_sport2.xml` et `sport2.java` (paquetage `com.example.compus`), avec `res/drawable/bg_card.xml`. Le document d'interface fourni montre la maquette : titre « QUIZ SPORT », bouton « Commencer le quiz », carte « Personnalisez votre quiz » avec deux listes déroulantes, case « Je confirme mes réponses » et bouton « Valider mes réponses ».

### Interface XML

| Partie | Composants | Rôle |
| --- | --- | --- |
| En-tête | `TextView`, `Button` | Titre et démarrage |
| Sélection | `Spinner` | Sport et niveau |
| Questionnaire | `LinearLayout` | Conteneur des questions |
| Questions | `RadioGroup`, `RadioButton` | Une seule réponse par question |
| Progression | `ProgressBar` | Suivi des réponses |
| Confirmation | `CheckBox` | Confirmation |
| Validation | `Button` | Calcul du score |

`ScrollView` permet le défilement vertical et n'accepte qu'un seul enfant direct, ici un `LinearLayout` vertical. Chaque `RadioGroup` (`quiz1` à `quiz3`) contient des `RadioButton` aux identifiants uniques (`q1foot`, `q1tennis`, `q1basket`…), que le code Java retrouve. La `ProgressBar` horizontale a `android:max="3"` et `android:progress="0"`. `bg_card.xml` donne un fond blanc, des coins de 16 dp et une bordure légère.

### Programmation Java

| Étape | Méthode |
| --- | --- |
| Remplir les listes | `ArrayAdapter<String>` avec `simple_spinner_item`, `setDropDownViewResource(simple_spinner_dropdown_item)` puis `setAdapter()` |
| Progression | `setMax(NOMBRE_QUESTIONS)` et `setProgress(0)` |
| Commencer | Efface les choix (`clearCheck()`), décoche la case, remet la barre à 0, affiche conteneur, case et bouton (`setVisibility(View.VISIBLE)`), désactive le bouton de départ (`setEnabled(false)`) et affiche un `Toast` |
| Mettre à jour la progression | Compte les groupes où `getCheckedRadioButtonId() != -1` |
| Calculer le score | +1 par bonne réponse (Q1 Football, Q2 Tennis, Q3 Athlétisme) |
| Valider | Vérifie, dans l'ordre : quiz démarré, trois réponses, case confirmée ; `return` s'arrête à la première condition non respectée ; puis score, pourcentage (`score * 100 / 3`), sport et niveau lus avec `getSelectedItem()` |
| Résultat | `AlertDialog.Builder` avec titre, message, bouton « Terminer » (`dismiss`) et « Recommencer » |
| Recommencer | Remet tout à zéro, masque (`View.GONE`) conteneur, case et bouton, réactive le bouton de départ |

`getCheckedRadioButtonId()` renvoie `-1` quand rien n'est sélectionné. Les événements passent par `setOnClickListener()` et `OnCheckedChangeListener` (mise à jour de la progression à chaque réponse).

## Projet — Application mobile à thème libre

Groupe de **5 étudiants au maximum**, thème libre (éducation, santé, commerce, tourisme, transport, recrutement, sport, réseaux sociaux, finances, réservation…). Toutes les fonctionnalités suivantes sont obligatoires, quel que soit le thème.

| Fonctionnalité | Contenu exigé |
| --- | --- |
| Comptes | Inscription, connexion et déconnexion, consultation et modification du profil et du mot de passe, suppression du compte, rôles selon le domaine |
| Accès | Authentification, session, contrôle par rôle, fonctions réservées aux utilisateurs connectés, protection des informations personnelles |
| CRUD | Au moins une entité principale : ajouter, lister, détailler, modifier, supprimer |
| Formulaires | Inscription, connexion, profil, données ; champs adaptés, champs obligatoires, formats, messages d'erreur et de confirmation |
| Recherche | Mot-clé, nom, catégorie, lieu, date ou autre critère adapté |
| Filtrage et tri | Par catégorie ou type, statut si applicable, date ; tri selon un champ choisi |
| Interface | Accueil ou démarrage, connexion et inscription, écran principal, navigation, listes et détails, formulaires, profil |

**Technique** : base de données, séparation entre interface, logique métier et données, cohérence et validation des données, gestion des erreurs, navigation intuitive.

**Livrables** : application fonctionnelle, code source organisé et documenté, structure et scripts de la base si applicable, présentation orale avec démonstration. Des écrans statiques ou une simple navigation ne suffisent pas ; les idées originales sont un avantage.

Ordre de travail conseillé (ajout pédagogique) : modèle de données et rôles, puis comptes et session, CRUD, recherche et filtres, finitions d'interface et démonstration. Les TP SQLite et Smart Campus ci-dessus couvrent une partie des techniques utiles.

## Révision active — Pratique

1. **Pourquoi compléter les logs du TP avec la documentation ?** Certaines transitions dépendent du scénario ; onDestroy n'est notamment pas garanti à la mort du processus.
2. **Quand utiliser findViewById ?** Après avoir chargé le layout contenant la vue avec setContentView.
3. **Pourquoi la taille est-elle divisée par 100 dans le TP3 ?** Pour convertir les centimètres en mètres avant le carré.
4. **Le code du TP3 calcule-t-il l'interprétation annoncée ?** Pas dans l'extrait fourni : seul l'indice numérique est affiché.
5. **Pourquoi utiliser `?` dans `db.update` et `db.delete` ?** Les valeurs sont passées séparément de la requête, ce qui évite les injections SQL.
6. **Que signifie `rowsAffected == 0` ?** Aucune ligne ne correspondait à l'identifiant : rien n'a été modifié.
7. **Pourquoi fermer le `Cursor` ?** Pour libérer les ressources une fois les lignes lues.
8. **Que renvoie `getCheckedRadioButtonId()` sans réponse cochée ?** `-1`.
9. **Quelle différence entre `View.GONE` et `View.INVISIBLE` ?** `GONE` retire le composant de la mise en page ; `INVISIBLE` le cache en gardant son emplacement.
10. **Le projet peut-il se limiter à des écrans reliés ?** Non : il doit gérer réellement les données et les interactions.
