#set document(title: "Applications Mobiles — Développement Android", author: "Dr. KOUCHI Sanaa")
#set text(lang: "fr", size: 10.5pt, font: "New Computer Modern")
#set page(paper: "a4", margin: 2cm, numbering: "1 / 1")
#set par(justify: true)
#set heading(numbering: "1.1")
#set list(indent: 0.8em)
#set enum(indent: 0.8em)

#let bleu = rgb("#14365d")
#show heading: set text(fill: bleu)
#show heading: set block(above: 1.2em, below: 0.8em)
#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  block(width: 100%, stroke: (bottom: 1pt + bleu), inset: (bottom: 6pt), text(size: 1.2em, it))
}
#show figure.caption: set text(size: 9pt, fill: luma(80))
#show table.cell.where(y: 0): strong
#show table: set par(justify: false)
#set table(
  stroke: 0.5pt + luma(170),
  inset: 7pt,
  align: left + horizon,
  fill: (_, y) => if y == 0 { rgb("#dbeaf5") },
)
#show figure: set block(breakable: false)

#let encadre(titre, couleur, corps) = block(
  width: 100%,
  breakable: false,
  inset: 10pt,
  fill: couleur.lighten(92%),
  stroke: (left: 3pt + couleur),
)[#text(fill: couleur, weight: "bold")[#titre] \ #corps]
#let definition(titre, corps) = encadre(titre, bleu, corps)
#let exemple(corps) = encadre("Exemple", rgb("#1f6f4a"), corps)
#let precision(corps) = encadre("Précision (hors support)", rgb("#b45309"), corps)

#let couche(corps, couleur) = block(
  width: 100%,
  above: 4pt,
  below: 4pt,
  inset: 9pt,
  radius: 4pt,
  fill: couleur,
  align(center, corps),
)

// Page de titre
#align(center)[
  #v(3cm)
  #text(size: 26pt, weight: "bold", fill: bleu)[Applications Mobiles]
  #v(0.3em)
  #text(size: 15pt)[Développement Android]
  #v(1cm)
  Cours destiné aux étudiants de 5#super[e] année — Filière Informatique \
  Préparé par Dr. KOUCHI Sanaa · Année universitaire 2026-2027
]
#v(2cm)
#outline(title: "Sommaire", depth: 2, indent: auto)

#v(1fr)
#text(size: 9pt, fill: luma(90))[
  Réécriture structurée du
  #link("https://prezi.com/view/JxcDHTUoboVC0lidHzZp/")[support Prezi du cours]
  (consulté le 24 novembre 2026). Les encadrés « Précision » ne font pas partie du support.
]

= Approches de développement mobile

Ce chapitre présente le contexte général, les systèmes d'exploitation mobiles, les
contraintes propres au développement mobile et les différentes approches : Web,
native et multiplateforme (_cross-platform_).

== L'ère des applications mobiles

Les applications mobiles sont devenues essentielles et transforment la manière dont nous
interagissons avec notre environnement. Elles facilitent la communication, le travail, le
divertissement et l'accès à l'information.

== Historique

#table(
  columns: (auto, 1fr),
  table.header[Année][Événement],
  [1992], [Sortie de l'IBM Simon, considéré comme le premier smartphone : calendrier, carnet d'adresses, calculatrice, bloc-notes.],
  [2000], [Essor des assistants personnels et des BlackBerry (messagerie, productivité). Les téléphones basiques intègrent de petits jeux (Snake sur Nokia) et des éditeurs de sonneries.],
  [2003], [Création d'Android par Andy Rubin et ses associés, d'abord pour les appareils photo, puis réorienté vers les smartphones. Google rachète l'entreprise en 2005.],
  [2007], [L'iPhone d'Apple révolutionne l'ergonomie tactile et l'accès au Web mobile.],
  [2010], [Les boutiques App Store et Google Play permettent de télécharger et d'installer facilement des applications.],
  [2015], [Essor des applications de réalité augmentée.],
  [2023], [Émergence des applications fondées sur l'intelligence artificielle.],
)

#precision[
  L'IBM Simon a été présenté en 1992 et commercialisé en 1994. L'App Store a ouvert en 2008,
  comme l'Android Market, renommé Google Play en 2012.
]

== Types d'applications et architectures

On distingue notamment les applications *natives* (performances optimales), les
applications *Web* (accessibles facilement), les applications *hybrides* (combinaison des
deux) et les applications de *réalité augmentée* (expérience enrichie).

=== Architecture client-serveur

Le client et le serveur sont clairement séparés : le client envoie des requêtes, le serveur
les traite et renvoie les réponses. Le contrôle des données et des ressources est
centralisé, mais la scalabilité et la disponibilité peuvent être limitées.

#exemple[Une messagerie dont les messages sont stockés sur un serveur central.]

=== Architecture basée sur le cloud

Les ressources et les données sont accessibles par Internet, souvent hébergées dans des
services comme AWS ou Azure. Ce modèle est flexible et favorise la scalabilité et la
résilience.

#exemple[Une application de streaming qui diffuse du contenu à la demande depuis des serveurs cloud.]

== Systèmes d'exploitation mobiles (OSM)

#definition("Système d'exploitation mobile")[
  Système conçu pour fonctionner sur un dispositif mobile. Il gère la connectivité sans fil,
  les différents types d'interface, la navigation Internet, les appels téléphoniques, la
  mémoire embarquée et les processus.
]

- *iOS* (Apple, pour iPhone, iPad, iPod) : écosystème fermé, réputé pour sa fluidité.
- *Android* (Google) : open source, basé sur le noyau Linux et sur Java ; très fragmenté et personnalisable.
- *Windows Phone* (Microsoft) : interface proche de Windows 8, faible part de marché.
- *Autres* : Symbian (Nokia), BlackBerry OS et Bada (Samsung) ont eu du mal à rivaliser avec iOS et Android.

Android domine le marché mondial avec environ 75 à 80 % des parts, contre 20 à 25 % pour iOS.

#precision[Windows Phone n'est plus pris en charge par Microsoft ; il est cité à titre historique.]

#figure(
  table(
    columns: (1.2fr, 1.5fr, 1fr, 1.4fr, auto),
    table.header[Système][IDE][Langage][Boutique][Open source],
    [Android], [Android Studio], [Java], [Google Play], [Oui],
    [iOS], [Xcode], [Objective-C], [App Store], [Non],
    [Windows Phone], [Visual Studio (.NET Compact Framework)], [C\#], [Windows Phone Store], [Non],
  ),
  caption: [Comparaison des plateformes mobiles présentée dans le support],
)

== Évolution des langages (de 2010 à nos jours)

- *iOS* : développement natif en Objective-C, puis en Swift, introduit par Apple en 2014.
- *Android* : d'abord dominé par Java et C++ ; Google promeut Kotlin comme langage principal à partir de 2017.
- *Hybride et Web* : des frameworks multiplateformes (React Native, Flutter, Ionic) permettent de cibler iOS et Android avec un code unique.

Trois technologies sont mises en avant : *Swift* (iOS), *Kotlin* (langage officiel
d'Android, syntaxe concise) et *React Native* (framework multiplateforme à base de code
unique, qui réduit le temps et les coûts).

== Définition et contraintes d'une application mobile

#definition("Application mobile")[
  Programme conçu pour fonctionner sur des dispositifs mobiles, adapté à leurs
  environnements techniques et ergonomiques.
]

Les applications sont distribuées par des boutiques : App Store, Google Play et Windows
Phone Store.

/ Contraintes des dispositifs: consommation d'énergie, capacité de calcul, bande passante, capacité de stockage, hétérogénéité des systèmes.
/ Contraintes du marché: réduire le _Time to Market_ (TTM), le temps qui sépare la conception d'un produit de sa mise sur le marché.
/ Contraintes techniques: choix de la plateforme selon les caractéristiques de l'application, fragmentation du parc (tailles d'écran, types et versions des systèmes, performances), intégration des fonctionnalités natives.

D'autres questions précisent ces contraintes : quel est le public cible ? À quoi servira
l'application ? Sur quel appareil et quel système ? A-t-elle besoin de fonctionnalités
natives ?

=== Contraintes propres à Android

- Plusieurs versions du système coexistent.
- Les appareils sont très variés (résolutions d'écran, GPS, accéléromètre, appareil photo...). Ces spécificités sont prises en compte au travers d'*API* (_Application Programming Interface_).
- Sur un smartphone, la réception des SMS et des appels est une tâche prioritaire.

== Choisir l'approche de développement

La diversité des systèmes et des appareils rend ce choix essentiel pour toucher un large public.

=== Web mobile (développement générique)

Application écrite en HTML, CSS et JavaScript, consultée dans le navigateur : un site
classique adapté aux écrans mobiles par CSS.

- *Avantages* : portée universelle, adaptation aux écrans mobiles, référencement (SEO, _Search Engine Optimization_), aucune installation.
- *Inconvénients* : ergonomie limitée, mauvaise résolution sur certains mobiles.

#figure(
  table(
    columns: (1fr, 1fr),
    table.header[Application mobile][Application Web],
    [Téléchargée depuis une boutique et installée sur le mobile.], [Consultée depuis un navigateur.],
    [Sans Internet, l'utilisateur peut continuer à l'utiliser, même si les informations ne sont pas à jour.],
    [Sans Internet, l'utilisateur ne peut plus consulter le site.],
  ),
  caption: [Application mobile et application Web],
)

=== Approche native

Le développement utilise les langages propres à chaque système (Java pour Android,
Objective-C ou Swift pour iOS) et exploite pleinement le matériel : mémoire, GPS, appareil
photo, etc. Une application native Android ne fonctionne pas sur iPhone, et inversement.
La distribution passe par la boutique de chaque plateforme.

- *Avantages* : performances élevées, simplicité d'implémentation, flexibilité, accès total aux ressources (GPS, contacts, caméra).
- *Inconvénients* : une version distincte par système, donc un coût de développement et de maintenance plus élevé.

=== Approche multiplateforme (_cross-platform_)

Un seul code source produit des applications pour plusieurs systèmes. On évite de recruter
des spécialistes de chaque système, et la maintenance et les mises à jour sont simplifiées.
Deux types d'applications en résultent.

*Applications hybrides.* Elles combinent environ 80 % de technologies Web (HTML, CSS, JS)
et 20 % de fonctionnalités natives. Elles sont téléchargeables via les boutiques.
Exemples d'outils : Apache Cordova, VoltBuilder.

- *Avantages* : distribution par les boutiques, fonctionnement sur plusieurs systèmes.
- *Inconvénients* : performances et qualité limitées pour les projets complexes.

*Applications natives générées.* Le code source unique est compilé en code natif pour
chaque système (Xamarin, React Native, Flutter).

- *Avantage* : performances proches du natif.
- *Défis* : connaissance approfondie du framework et adaptation aux SDK natifs ; maintenance et évolution complexes à cause des étapes de compilation et d'un code moins natif.

== Questions clés

=== Comment choisir l'approche adaptée à un projet ?

+ *Identifier les besoins* : type d'application (e-commerce, réseau social, banque, IoT...), systèmes visés (Android, iOS ou les deux), fonctionnalités nécessaires (GPS, caméra, Bluetooth, notifications, NFC, capteurs), performances attendues, besoin d'accès aux fonctions natives.
+ *Prendre en compte les contraintes* : budget et délais, compétences de l'équipe, maintenance et évolution, performances, expérience utilisateur (UX) et ergonomie, sécurité, facilité d'accès aux API natives.

#exemple[
  - Réservation avec formulaires, comptes utilisateurs et notifications : approche *cross-platform*.
  - Calculs intensifs, traitement graphique ou accès avancé aux capteurs : approche *native*.
]

=== Pourquoi le _Time to Market_ est-il important ?

Il permet de lancer l'application avant que les besoins ou les tendances ne changent,
d'obtenir rapidement des retours d'utilisateurs, d'accélérer l'amélioration du produit et
de faire face à la concurrence.

=== Pourquoi la conception des applications iPhone est-elle souvent perçue comme meilleure ?

- *Écosystème contrôlé* : Apple maîtrise le matériel et le système ; les configurations matérielles sont peu nombreuses.
- *Cohérence de l'interface* : les recommandations d'Apple harmonisent la navigation, les icônes, les interactions et les composants graphiques.
- *Moins de fragmentation* : Android tourne sur de très nombreux modèles, tailles d'écran et versions.
- *Optimisation* : un nombre limité d'appareils facilite les tests.
- *Perception de marque* : l'image de qualité d'Apple influence aussi les utilisateurs.

= La plateforme Android

Android est une plateforme open source qui prend en charge les technologies récentes de
téléphonie (écran, GPS, appareil photo, etc.).

== Composants et architecture

#figure(
  block(width: 85%)[
    #couche([*Applications* \ Bureau, agenda, téléphone, contacts, navigateur...], rgb("#e4f4c8"))
    #couche([*Framework applicatif* \ Fournisseurs de contenu ; gestionnaires d'activités, de fenêtres, de ressources, de notifications, de téléphonie...], rgb("#e4f4c8"))
    #couche(grid(
      columns: (1fr, 1fr),
      column-gutter: 8pt,
      align: horizon,
      [*Bibliothèques*],
      couche([*Moteur d'exécution* \ Bibliothèques internes \ Dalvik · ART], rgb("#ddd0ef")),
    ), rgb("#e4f4c8"))
    #couche([*Noyau Linux*], rgb("#f4c2c0"))
  ],
  caption: [Architecture de la plateforme Android],
)

- La couche *applications* (implémentées en Java) donne à l'utilisateur accès aux fonctionnalités de base.
- Le *framework* offre les services qui permettent de récupérer des informations des couches inférieures.
- *Dalvik* et *ART* (_Android RunTime_) sont des machines virtuelles : les applications s'exécutent indépendamment des différences matérielles et du modèle.
- Le *noyau Linux* (version 2.6 selon le support) gère les processus, les threads, la mémoire, les pilotes, la sécurité et le réseau. Il forme une couche d'abstraction entre le matériel et la pile logicielle.

== Dalvik et ART

La différence majeure est le moment où le bytecode est traduit. Dalvik le traduit pendant
l'exécution (*JIT*, _Just-In-Time_) ; ART le compile à l'avance, à l'installation
(*AOT*, _Ahead-Of-Time_).

#figure(
  table(
    columns: (1.2fr, 1fr, 1.4fr),
    table.header[Critère][Dalvik][ART],
    [Temps d'installation], [Plus rapide (directe)], [Plus lent (compilation anticipée)],
    [Compilation], [À la volée (JIT)], [À l'installation (AOT)],
    [Temps d'exécution], [Moins performant], [Plus rapide et optimisé],
    [Espace de stockage], [Moins important], [Plus important (fichiers compilés)],
  ),
  caption: [Comparaison entre Dalvik et ART],
)

ART est aujourd'hui le standard, car il offre une meilleure expérience utilisateur.

#precision[
  Depuis Android 7, ART combine interprétation, JIT et AOT guidé par profil au lieu de tout
  compiler à l'installation. Les noyaux Linux des versions actuelles d'Android sont bien
  plus récents que la 2.6.
]

== Outils de développement

=== Environnements (IDE)

Android Studio, IntelliJ IDEA, Eclipse, NetBeans (avec le plugin Android). Le support
cite aussi Flutter.

#precision[Flutter est un framework et un SDK, non un IDE.]

=== Langages

Java est le langage historique d'Android, qui admet aussi HTML, CSS, JavaScript et C/C++
en natif. En 2017, Google annonce que Kotlin devient officiellement le second langage de
programmation.

=== SDK et AVD Manager

/ SDK: (_Software Development Kit_) environnement pour implémenter, tester et déboguer des applications Android.
/ SDK Manager: télécharge les plateformes et les outils, indique la version installée et installe les nouvelles : versions d'Android, API Google, `tools` et `platform-tools`.
/ AVD Manager: crée et gère les terminaux virtuels (_Android Virtual Device_) qui accueillent l'émulateur. Un AVD est configuré avec un nom, une version d'Android, une capacité de carte SD et une résolution d'écran.
/ ADB: (_Android Debug Bridge_) outil en ligne de commande qui fait le pont entre l'IDE et le dispositif mobile.

== De la compilation à l'exécution

#figure(
  image("figures/etape-55-2.png", width: 90%),
  caption: [Étapes de construction et d'exécution d'une application Android (image du support)],
)

Le code source `.java` est compilé en bytecode `.class`, converti en `.dex`, puis assemblé
avec le manifeste et les ressources dans un paquet `.apk`, installé sur le terminal.

= Les composants d'une application Android

#definition("Application Android")[
  Assemblage de composants (activités, vues, ressources) liés par un fichier de
  configuration, le *manifeste*.
]

#figure(
  table(
    columns: (1fr, 1fr),
    table.header[Élément][Traduction],
    [Activity], [Activité],
    [View], [Vue],
    [Service], [Service],
    [Intent], [Intention],
    [Content Provider], [Fournisseur de contenu],
    [Broadcast Receiver], [Récepteur de diffusion],
    [Data Storage], [Données stockées],
  ),
  caption: [Éléments d'une application Android],
)

== L'activité

L'activité est l'unité de base d'une application Android. Elle porte le code (Java ou
Kotlin) et gère l'ensemble des vues et des ressources.

Chaque écran hérite de la classe mère `Activity`
(`import android.app.Activity`). Les activités utilisent des vues (`View`) pour former
l'interface graphique, qui affiche l'information et répond aux actions. Une application
peut contenir plusieurs activités ; selon le support, certaines peuvent ne pas avoir
d'interface.

== Cycle de vie d'une activité

=== Les états

+ *Active* (en cours d'exécution) : elle est au premier plan.
+ *En pause* : elle n'est plus au premier plan mais reste visible (par exemple, un appel reçu pendant une vidéo). Elle est entièrement vivante, mais peut être détruite si le système manque de mémoire.
+ *Arrêtée* : elle est entièrement masquée par une autre activité. Elle conserve ses informations d'état, mais peut être détruite si le système a besoin de mémoire.
+ *Redémarrée* : une activité en pause ou arrêtée doit être relancée et restaurée dans son état précédent pour être de nouveau affichée.

#figure(
  image("figures/etape-61-1.png", width: 68%),
  caption: [Cycle de vie d'une activité (image du support)],
)

=== Les méthodes de rappel (_callbacks_)

Le passage d'un état à l'autre est assuré par les méthodes suivantes.

#table(
  columns: (auto, 1.3fr, 1fr),
  table.header[Méthode][Quand et pourquoi][Exemple],
  [`onCreate()`], [Création de l'activité : associer une vue, initialiser ou récupérer les données persistantes.], [Un clic sur l'icône crée `MainActivity`.],
  [`onStart()`], [L'activité devient visible.], [L'utilisateur ouvre l'application.],
  [`onResume()`], [L'utilisateur peut interagir avec l'activité.], [Cliquer, saisir du texte, faire défiler une liste.],
  [`onPause()`], [Perte temporaire du premier plan ; l'activité peut rester visible.], [Une interruption ou une interface prend le focus.],
  [`onStop()`], [L'activité n'est plus visible.], [Une autre activité la recouvre entièrement.],
  [`onRestart()`], [Retour vers une activité arrêtée, avant `onStart()` ; distingue un relancement du premier lancement.], [L'utilisateur revient sur l'activité.],
  [`onDestroy()`], [Destruction de l'activité : opérations de libération.], [L'activité est terminée explicitement ou détruite par le système.],
)

#exemple[
  Premier lancement : `onCreate()` → `onStart()` → `onResume()`. \
  Activité masquée puis retrouvée : `onPause()` → `onStop()` → `onRestart()` → `onStart()` → `onResume()`.
]
