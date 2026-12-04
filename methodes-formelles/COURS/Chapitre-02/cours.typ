#set document(title: "Chapitre 2 — Les principales familles de méthodes formelles", author: "")
#set text(lang: "fr", size: 11pt, font: "New Computer Modern")
#set page(paper: "a4", margin: (x: 2.2cm, y: 2.2cm), numbering: "1")
#set par(justify: true, leading: 0.75em, spacing: 1.2em)
#set heading(numbering: "1.1")
#show heading.where(level: 1): it => {
  set text(size: 1.6em, weight: "bold")
  v(0.2em)
  it
  v(0.4em)
  line(length: 100%, stroke: 0.6pt + luma(180))
  v(0.4em)
}
#show heading.where(level: 2): it => {
  set text(size: 1.15em, weight: "bold", fill: rgb("#1a4a7a"))
  v(0.6em)
  block(above: 0.8em, below: 0.5em)[#it]
}
#set list(indent: 1em, body-indent: 0.5em, spacing: 0.8em)
#set enum(indent: 1em, body-indent: 0.5em, spacing: 0.8em)
#set image(width: 100%)
#show figure: it => {
  v(0.5em)
  it
  v(0.5em)
}
#show figure.caption: set text(size: 9pt, fill: luma(80))

= Chapitre 2 — Les principales familles de méthodes formelles

Les principales familles de méthodes formelles

== Introduction
Il existe plusieurs méthodes formelles parce que les problèmes à étudier sont différents.
Un programme séquentiel, un protocole réseau, un système embarqué, un système de contrôle, un système IOT et une application probabiliste ne se décrivent pas nécessairement de la même manière.
L'objectif n'est donc pas d'appliquer toutes les méthodes à tous les problèmes, mais de choisir celle qui correspond à la nature du système et à la propriété recherchée.

== Automates et systèmes de transitions
- Un système de transitions représente :
- les états possibles du système ;
- les transitions entre ces états ;
- les actions qui provoquent les changements. Exemple : réservation DISPONIBLE ── réserver ──→ RÉSERVÉ RÉSERVÉ ───── annuler ───→ DISPONIBLE
- Ce modèle permet de comprendre les changements d'état autorisés.

Quand l'utiliser ?
- système de contrôle ;
- protocole à états ;
- interface réactive ;
- système dont le comportement dépend d'un état courant. Limite : si le système contient beaucoup de variables et de composants, le nombre d'états peut devenir très élevé.

== Automates communicants
Les automates communicants représentent plusieurs composants possédants chacun leurs états et interagissant par des communications ou des synchronisations. Exemple :
Client ←── requête / réponse ──→ Serveur
On peut étudier si le client attend correctement une réponse, si le serveur peut recevoir les requêtes et si certaines interactions conduisent à un blocage.

Quand les utiliser ?
- protocoles de communication ;
- systèmes distribués ;
- composants concurrents ;
- systèmes client-serveur.

== Réseaux de petri
Les réseaux de Petri permettent de représenter la concurrence, la synchronisation et le partage de ressources.
Ils utilisent notamment des places, des transitions et des jetons.
Dans un modèle de réservation, un jeton peut représenter la disponibilité d'un billet. Une réservation consomme cette disponibilité et empêche une seconde réservation tant que le billet n'a pas été libéré.

Quand les utiliser ?
- gestion de ressources ;
- synchronisation ;
- systèmes concurrents ;
- workflows ;
- processus industriels.

== Algèbres de processus
Les algèbres de processus offrent des notations mathématiques pour décrire et composer les comportements de processus concurrents.
Elles permettent notamment de raisonner sur la manière dont les processus interagissent et sur les différences ou similitudes entre leurs comportements.

Quand les utiliser ?
- description de systèmes concurrents ;
- composition de composants ;
- communication et synchronisation ;
- comparaison de comportements. 10,,

== Logique de hoare
- La logique de Hoare permet de raisonner sur les programmes à partir de préconditions et de postconditions.
- Sa notation fondamentale est :
- \[ {P}\\ programme\\ {Q} \]
- où :
- (P) est la précondition ;
- (C) est une commande ou un programme ;
- (Q) est la postcondition. 11,,

Exemple :
- \[ {x=5} x:=x+1 {x=6} \] Lecture :
- Si (x=5) avant l'exécution de l'instruction, alors (x=6) après cette instruction.
- Cette logique sera particulièrement utile pour vérifier des programmes séquentiels.
- Elle ne suffit toutefois pas, à elle seule, à traiter toutes les propriétés de concurrence et de comportement temporel. 12,,

== Logiques temporelles : LTL et CTL
- Les logiques temporelles permettent d'exprimer des propriétés qui portent sur l'évolution du système. Par exemple :
- une situation dangereuse ne se produit jamais ;
- une demande finit par être satisfaite ;
- une ressource n'est jamais attribuée simultanément à deux processus.
- cette logique permet d’exprimer propriétés sur séquences d’observations 13,,

- Utilisation de connecteurs temporels et de quantificateurs sur les chemins
- Pas de variable (instants implicites), mais modalités.
- Temporel ≠ temporisé : logiques temporelles ne quantifient pas écoulement du temps.
- les deux logiques (approches) importantes sont :
- LTL (Linear Temporal Logic) : propriétés des séquences d’exécutions (futur déterminé)
- CTL (Computation Tree Logic): propriétés de l’arbre d’exécutions (tous les futurs possibles) 14,,

== Model checking
- Le model checking est une technique de vérification automatique d'un modèle par rapport à une propriété formelle. Le principe général est :
- Modèle du système +
- Propriété à vérifier ↓
- Model checker ↓
- La propriété est-elle satisfaite ? ↓
- Résultat et, si possible, contre-exemple 15,,

Un contre-exemple est une séquence de transitions montrant comment la propriété est violée.
Le model checking permet de vérifier systématiquement les comportements représentés par le modèle, dans les limites de la technique et de l'outil employés.
Il ne signifie pas que l'on peut automatiquement vérifier n'importe quel programme réel sans abstraction ni hypothèses. 16,,

Un contre-exemple est une séquence de transitions montrant comment la propriété est violée.
Le model checking permet de vérifier systématiquement les comportements représentés par le modèle, dans les limites de la technique et de l'outil employés.
Il ne signifie pas que l'on peut automatiquement vérifier n'importe quel programme réel sans abstraction ni hypothèses. 17,,

== Types abstraits de données et langage Z
Les types abstraits de données permettent de décrire les opérations d'une structure de données et les propriétés qu'elles doivent respecter, indépendamment de leur implémentation.
Le langage Z permet de spécifier formellement des états, des opérations et des invariants à l'aide de la théorie des ensembles et de la logique des prédicats.
Exemple : pour un compte bancaire, on peut définir un état représentant le solde et un invariant exigeant que ce solde reste non négatif.
Ces approches sont particulièrement utiles pour préciser les données et les contraintes structurelles. 18,,

== Modèles probabilistes
Certaines propriétés portent non seulement sur les comportements possibles, mais aussi sur leurs probabilités. Par exemple :
quelle est la probabilité qu'une requête soit traitée en moins d'un certain délai ?
quelle est la probabilité qu'un système subisse une défaillance ?
quelle est la probabilité d'atteindre un état indésirable ?
Les chaînes de Markov et le model checking probabiliste permettent d'étudier certains de ces problèmes.
Ces méthodes sont utiles lorsque les probabilités, la fiabilité ou l'évaluation des performances font partie des objectifs. 19,,

== Comment choisir une méthode formelle ?
Partir du problème, et non du formalisme
ON ne doit pas choisir une méthode simplement parce qu'il nous la connaît. Main plutôt, on doit d'abord identifier ce qu'il faut représenter et vérifier.
Une démarche simple comporte quatre étapes.
Étape 1 : Identifier la nature du système
Est-ce un programme séquentiel, un système à états, un système concurrent, un protocole distribué ou un système probabiliste ? 20,,

Étape 2 : Identifier la propriété
Veut-on vérifier une précondition et une postcondition, un invariant, une propriété temporelle, une absence de blocage ou une probabilité ? Étape 3 : Choisir un modèle adapté
Par exemple, un automate peut convenir pour décrire les états d'un feu de circulation, alors qu'un réseau de Petri peut mieux représenter des processus concurrents qui se partagent des ressources. Étape 4 : Choisir une technique de vérification
Une propriété peut être étudiée par raisonnement logique, preuve, analyse d'un modèle ou model checking. 21,,

22,, Si le problème porte principalement sur... On peut envisager... Préconditions et postconditions d'un programme Logique de Hoare États et transitions Automates / systèmes de transitions Communication entre composants Automates communicants Concurrence et synchronisation Réseaux de Petri Composition de processus Algèbres de processus Propriétés sur l'évolution dans le temps LTL / CTL Vérification automatique d'un modèle Model checking Données et invariants Types abstraits / Z Probabilités et fiabilité Chaînes de Markov et méthodes probabilistes

== Comment intégrer les méthodes formelles dans le cycle de vie ?
Le cycle classique reste présent
Il serait incorrect de présenter les méthodes formelles comme un nouveau cycle qui supprimerait les tests.
Le cycle de développement conserve ses activités habituelles : besoins, exigences, conception, implémentation, tests, validation, déploiement et maintenance.
Ce qui change, c'est que certaines activités de spécification et de vérification peuvent être réalisées de manière plus rigoureuse, à différents moments du développement. 23,,

- Besoins ↓
- Exigences ↓
- Spécification ↓
- Modélisation formelle ↓
- Vérification du modèle ↓
- Conception et implémentation ↓
- Vérification de l'implémentation + Tests ↓
- Validation ↓
- Déploiement ↓
- Maintenance 24,,

== Que vérifie-t-on à chaque niveau ?
- Au niveau des exigences : cherche-t-on à éliminer les ambiguïtés et les contradictions ?
- Au niveau de la spécification : les règles sont- elles cohérentes et suffisamment précises ?
- Au niveau du modèle : le comportement représenté respecte-t-il les propriétés attendues ? 25,,

- Au niveau du programme : l'implémentation respecte-t-elle la spécification ou les propriétés établies ?
- Au niveau des tests : le système réel se comporte-t-il comme prévu sur les scénarios sélectionnés ?
- Ces activités se complètent, mais elles ne donnent pas automatiquement les mêmes garanties. 26,,

Exemple complet : feu de circulation
- Le besoin est de contrôler deux directions routières.
- Une exigence est : « Les deux directions ne doivent jamais être simultanément au vert. »
- On construit ensuite un modèle avec des états et des transitions.
- On exprime la propriété de sécurité.
- On vérifie le modèle. 27,,

- On implémente le contrôleur.
- On réalise des tests sur le logiciel et, selon le contexte, sur le système matériel.
- Enfin, on valide que le système répond au besoin opérationnel.
- La méthode formelle apporte une analyse rigoureuse du modèle. Les tests permettent également d'observer l'implémentation et son comportement dans son environnement. 28,,

== Avantages et limites des méthodes formelles
Réduire les ambiguïtés Une spécification formelle oblige à préciser les règles.
Détecter les erreurs plus tôt Une contradiction dans une spécification ou une transition incorrecte peut être identifiée avant que le logiciel soit complètement développé.
Raisonner sur les propriétés On peut exprimer des invariants, des propriétés de sécurité, des propriétés de vivacité et d'autres contraintes. 29,,

Étudier les systèmes concurrents Les automates communicants, les réseaux de Petri et d'autres modèles permettent d'étudier les interactions entre processus.
Renforcer la confiance Les méthodes formelles peuvent fournir des garanties précises sur le modèle ou le programme étudié. 30,,

Les méthodes formelles présentent aussi des difficultés.
- Elles demandent un effort de modélisation.
- Certains formalismes nécessitent des connaissances mathématiques.
- Un modèle incorrect peut conduire à une conclusion inadaptée au système réel.
- Le nombre d'états peut devenir trop grand.
- Certaines preuves demandent du temps et des compétences spécialisées. 31,,

Merci ☺ 32,,

