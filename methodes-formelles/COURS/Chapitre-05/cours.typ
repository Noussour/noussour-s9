#set document(title: "Chapitre 5 — Réseaux de Petri", author: "")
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

= Chapitre 5 — Réseaux de Petri

#figure(image("figures/page-01.png"), caption: [Diapositive 1])

== Introduction
Le modèle de réseaux de Petri (RdP) a été crée en 1962, par C. A. Petri, afin de modéliser la composition et la communication entre les processus d'un système.
L'idée essentielle : le réseau de Petri ne représente pas uniquement les états successifs d'un système. Il permet également de représenter les ressources disponibles, les conditions nécessaires à l'exécution des opérations et les interactions entre plusieurs activités.

#figure(image("figures/page-02.png"), caption: [Diapositive 2])

A l'aide des réseaux de Petri on peut représenter les concepts de:
+ Le parallélisme: Le parallélisme signifie que plusieurs activités peuvent être exécutées indépendamment les unes des autres, sans qu'une activité ait besoin d'attendre la fin de l'autre.
+ La synchronisation: La synchronisation signifie que plusieurs activités doivent se coordonner pour qu'une opération puisse être exécutée.
+ Le choix non déterministe: Le choix non déterministe signifie que plusieurs transitions peuvent être possibles à partir d'un même état, sans que le modèle impose laquelle sera choisie et le choix dépendra de l'exécution du système. .4. Le partage de ressources: Le partage de ressources signifie que plusieurs processus utilisent une même ressource, qui peut être limitée ou disponible en quantité déterminée.

#figure(image("figures/page-03.png"), caption: [Diapositive 3])

+ La communication: La communication représente l'échange d'informations ou de messages entre plusieurs processus.
+ La causalité: La causalité représente la relation entre un événement et les événements qu'il rend possibles. Autrement dit, un événement peut être la cause d'un autre événement.

#figure(image("figures/page-04.png"), caption: [Diapositive 4])

Les réseaux de Petri présentent plusieurs avantages :
- Une représentation graphique intuitive : ils permettent de visualiser les différents composants d'un système ainsi que son fonctionnement et leurs interactions.
- La vérification de propriétés structurelles et comportementales : ils permettent notamment de vérifier : 1- l'absence de blocage du système. 2- la possibilité de ramener le système à son état initial. 3- la disponibilité permanente des fonctionnalités du système.
- L'utilisation de différentes approches mathématiques : la vérification de ces propriétés peut s'appuyer sur plusieurs outils théoriques, notamment la théorie des graphes, la théorie des langages et l'algèbre linéaire.

#figure(image("figures/page-05.png"), caption: [Diapositive 5])

== Syntaxe des réseaux de petri
Définition formelle Un réseau de Petri classique est un graphe biparti orienté. Il est défini par le quadruplet : RN=(P,T,Pre,Post). où :
- P : ensemble fini des places. P={P1, P2, ... , Pn}
- T : ensemble fini des transitions. T={T1, T2, ..., Tn}
- Pre : fonction de précondition qui définit les arcs entrants: TxP
- Post : fonction de postcondition qui définit les arcs sortants: TxP Les places et les transitions sont deux ensembles disjoints : Les arcs relient uniquement une place à une transition ou une transition à une place. Il n'existe pas d'arc direct entre deux places ou entre deux transitions dans un réseau de Petri classique. Les arcs qui relient les places aux transitions (conditions nécessaires: sont les préconditions) et les transitions aux places (résultats produits: sont les post conditions).

#figure(image("figures/page-06.png"), caption: [Diapositive 6])

il convient aussi qu'un arc possède un poids avec la valeur entière 1; de façon générale, le poids peut être supérieur à 1, mais dans ce cas le poids devra être explicitement indiqué sur l'arc.

#figure(image("figures/page-07.png"), caption: [Diapositive 7])

#figure(image("figures/page-08.png"), caption: [Diapositive 8])

== Les éléments constitutifs d'un réseau de petri
1-Les places: Une place est représentée par un cercle. Elle représente une condition, une situation ou une ressource du système. Exemples dans notre projet :
- PlacesDisponibles
- DemandesEnAttente
- ReservationsConfirmees
- DemandesRejetees Une place peut contenir zéro, un ou plusieurs jetons.

#figure(image("figures/page-09.png"), caption: [Diapositive 9])

2- Les transitions: Une transition est représentée par un rectangle ou une barre. Elle représente un événement ou une opération qui modifie le marquage du réseau. Exemples :
- ConfirmerReservation
- RejeterDemande
- AnnulerReservation
- SoumettreDemande

#figure(image("figures/page-10.png"), caption: [Diapositive 10])

3- Les arcs (Arcs): Les arcs sont des flèches orientées qui relient les places et les transitions. Il existe deux types d'arcs : Arc entrant : place vers transition. Il indique une condition ou une ressource nécessaire à l'exécution de la transition. Arc sortant : transition vers place. Il indique où les jetons sont produits après le franchissement.

#figure(image("figures/page-11.png"), caption: [Diapositive 11])

4- Les jetons (Tokens): Un jeton est représenté par un point dans une place. Il représente une ressource ou une condition disponible. Dans notre projet :
- Un jeton dans PlacesDisponibles représente une place libre.
- Un jeton dans DemandesEnAttente représente une demande à traiter.
- Un jeton dans ReservationsConfirmees représente une réservation confirmée. Attention : dans ce modèle, les jetons représentent des unités de réservation et non directement des identifiants d'utilisateurs.

#figure(image("figures/page-12.png"), caption: [Diapositive 12])

5- Le marquage (Marking): Le marquage représente la distribution des jetons dans les différentes places à un instant donné. On le note : où M( P) représente le nombre de jetons présents dans la place p. Le marquage initial est noté Le marquage peut être représenté par un vecteur:

#figure(image("figures/page-13.png"), caption: [Diapositive 13])

Pour une place p, M(p) représente le nombre de marques ou de jetons dans la place p, Le marquage est représenté par des points noirs à l'intérieur de la place. Une place contient n jetons cela signifie par exemple la disponibilité de n ressources, n processus attendent d'entrer en section critique, ...

#figure(image("figures/page-14.png"), caption: [Diapositive 14])

Exemple : Considérons un événement avec trois places disponibles et deux demandes en attente. L'ordre des composantes est :

#figure(image("figures/page-15.png"), caption: [Diapositive 15])

== Modélisation par réseau de petri
- Un réseau de Petri utilise des places et des jetons pour représenter les conditions et les ressources. Dans notre projet, on peut représenter :
- Une place contenant les jetons des places disponibles.
- Une place contenant les demandes en attente.
- Une place contenant les réservations confirmées.
- Une transition qui consomme une demande et une place disponible pour produire une réservation confirmée.

#figure(image("figures/page-16.png"), caption: [Diapositive 16])

Le réseau répond à des questions supplémentaires :
- Combien de places sont disponibles ?
- Combien de demandes sont en attente ?
- Une opération dispose-t-elle des ressources nécessaires ?
- Deux opérations peuvent-elles être exécutées simultanément ?
- Une ressource peut-elle être consommée deux fois ?

#figure(image("figures/page-17.png"), caption: [Diapositive 17])

== Règle de franchissement d'une transition
Une transition est franchissable ou sensibilisée lorsque toutes les conditions nécessaires sont satisfaites. Dans un réseau de Petri classique, une transition t est franchissable si : Autrement dit, chaque place d'entrée doit contenir suffisamment de jetons pour permettre le déclenchement.

#figure(image("figures/page-18.png"), caption: [Diapositive 18])

Que se passe-t-il lors du franchissement ? Le franchissement d'une transition entraîne deux opérations :
+ Les jetons nécessaires sont retirés des places d'entrée.
+ Les jetons produits sont ajoutés aux places de sortie. La règle de calcul du nouveau marquage est : Le franchissement de la transition t est noté :

#figure(image("figures/page-19.png"), caption: [Diapositive 19])

Exemple : confirmation d'une réservation Supposons :
- Une place disponible.
- Une demande en attente.
- Aucune réservation confirmée. Le marquage initial est :

#figure(image("figures/page-20.png"), caption: [Diapositive 20])

La transition t2: ConfirmerReservation :
- Consomme un jeton de PlacesDisponibles.
- Consomme un jeton de DemandesEnAttente.
- Produit un jeton dans ReservationsConfirmees.

#figure(image("figures/page-21.png"), caption: [Diapositive 21])

- Après le franchissement : Interprétation :
- Il ne reste aucune place disponible.
- Il ne reste aucune demande en attente.
- Une réservation est confirmée.

#figure(image("figures/page-22.png"), caption: [Diapositive 22])

Exemple : transition non franchissable Supposons maintenant : Il n'existe aucune place disponible. La transition ConfirmerReservation nécessite un jeton dans PlacesDisponibles. Elle ne peut donc pas être franchie. C'est le réseau lui-même qui empêche la consommation d'une ressource inexistante. C'est l'un des intérêts majeurs des réseaux de Petri : les conditions d'exécution sont représentées graphiquement et leur respect est lié à la règle de franchissement.

#figure(image("figures/page-23.png"), caption: [Diapositive 23])

== Matrices d’incidence avant et arrière
La fonction Pre peut être définie par une matrice n × m, appelée matrice d'incidence avant, comme suit: Pre(i, j) = Pre(pi,tj)
La fonction Post peut être définie par une matrice n × m, appelée matrice d'incidence arrière, comme suit: Post(i, j) = Post(pi ,tj)
La Matrice d'incidence C est alors définie par : C = Post − Pre

#figure(image("figures/page-24.png"), caption: [Diapositive 24])

#figure(image("figures/page-25.png"), caption: [Diapositive 25])

#figure(image("figures/page-26.png"), caption: [Diapositive 26])

C = Post − Pre

#figure(image("figures/page-27.png"), caption: [Diapositive 27])

== Séquence de franchissement
Soit σ = t1 t2 . . .tp une séquence de transitions, si on a: M0\[t1\>M1, M1\[t2\>M2, . . . , Mp−1\[tp\>Mp alors : t1t2 . . .tp est appelée séquence de franchissement, qu'on note par M0\[σ\>Mp.

#figure(image("figures/page-28.png"), caption: [Diapositive 28])

== Vecteur caractéristique
Soit une séquence σ de franchissements réalisable à partir d'un marquage Mi, le vecteur caractéristique S est le vecteur colonne de dimension m (m étant le nombre de transitions du RdP), dont la composante i correspond au nombre de franchissements de la transition ti dans la séquence σ. Pour une séquence donnée, la connaissance du vecteur caractéristique et de la matrice d'incidence permet de déterminer l'évolution du marquage du RdP. Pour la séquence de transition σ = t1t2t1 dont le vecteur caractéristique est S = (2, 1, 0) on aura:

#figure(image("figures/page-29.png"), caption: [Diapositive 29])

#figure(image("figures/page-30.png"), caption: [Diapositive 30])

Un Marquage est dit marquage accessible s'il existe une séquence de franchissement σ tel que M0\[σ\>M. L'ensemble des marquages accessibles à partir du marquage M0 est Noté M0\[\> Dans l'exemple précédent, le marquage initial est M0 = (1, 0, 0, 1). La transition t1 est sensibilisée, les transitions t2 et t3 ne sont pas franchissables. Le tir de la transition t1 consomme le jeton de p1 et produira un jeton qui sera déposé dans p2. On obtient donc le marquage M0 = (0, 1, 0, 1).

#figure(image("figures/page-31.png"), caption: [Diapositive 31])

== Graphe de marquages
Le graphe de marquages permet de représenter les différentes configurations possibles d'un réseau de Petri et leur évolution. Il est construit à partir du marquage initial M0. Il s'agit d'un graphe orienté dans lequel :
- Chaque sommet représente un marquage possible.
- Chaque arc représente le franchissement d'une transition.
- Les arcs sont étiquetés par les transitions qui provoquent les changements de marquage. On peut le noter : Avec :
- V : ensemble des marquages accessibles.
- E : ensemble des franchissements possibles entre ces marquages.

#figure(image("figures/page-32.png"), caption: [Diapositive 32])

Pourquoi construire ce graphe ? Il permet de répondre à des questions importantes :
- Quels sont les états possibles du système ?
- Une situation incorrecte peut-elle être atteinte ?
- Le système peut-il se bloquer ?
- Une ressource peut-elle être consommée plusieurs fois ?
- Toutes les opérations nécessaires peuvent-elles être exécutées ?

#figure(image("figures/page-33.png"), caption: [Diapositive 33])

=

#figure(image("figures/page-34.png"), caption: [Diapositive 34])

== Graphe de marquages: les principales propriétés des graphes de marquages
L'analyse du graphe permet de vérifier plusieurs propriétés importantes: 1- Accessibilité (Reachability): Un marquage M est accessible à partir de M) s'il existe une séquence de franchissements permettant d'atteindre ce marquage. On note : Intérêt : vérifier si une situation particulière, notamment une situation incorrecte, peut se produire.

#figure(image("figures/page-35.png"), caption: [Diapositive 35])

2- Bornitude (Boundedness) : Un réseau est borné si le nombre de jetons dans chaque place reste limité pour tous les marquages accessibles. Un réseau est k-borné si : pour toute place p. Intérêt : garantir qu'une quantité de ressources ne peut pas augmenter indéfiniment.

#figure(image("figures/page-36.png"), caption: [Diapositive 36])

3- Sûreté (Safeness) Un réseau est sûr si chaque place contient au maximum un jeton dans tous les marquages accessibles. La sûreté correspond à un réseau 1-borné. Ce modèle permet de représenter l'exclusion mutuelle : une seule activité peut posséder le verrou à un instant donné.

#figure(image("figures/page-37.png"), caption: [Diapositive 37])

4- Conservation La conservation signifie qu'une quantité totale de jetons reste constante pendant les franchissements. Dans notre projet, les places disponibles et les réservations confirmées représentent deux catégories complémentaires d'une même capacité. On définit :

#figure(image("figures/page-38.png"), caption: [Diapositive 38])

5- Vivacité (Liveness): La vivacité permet d'étudier si les transitions du réseau peuvent continuer à être exécutées. Un réseau est vivant si, à partir de tout marquage accessible, chaque transition peut redevenir franchissable après une certaine séquence de franchissements. i.e: elle correspond à vérier qu'à tout instant le système conserve la possibilité de reproduire toutes les actions. Exemple : Dans un système de gestion de ressources, une transition peut rester définitivement bloquée si une ressource n'est jamais libérée. Cela peut indiquer un problème de synchronisation ou un blocage.

#figure(image("figures/page-39.png"), caption: [Diapositive 39])

6- Blocage (Deadlock) Un blocage correspond à un marquage dans lequel aucune transition n'est franchissable. Formellement : où Enabled(M,t) signifie que la transition t est franchissable dans le marquage M.

#figure(image("figures/page-40.png"), caption: [Diapositive 40])

7- Réversibilité Un réseau est réversible si, à partir de chaque marquage accessible, il est possible de revenir au marquage initial.

#figure(image("figures/page-41.png"), caption: [Diapositive 41])

== Extensions des réseaux de petri
Les réseaux de Petri classiques permettent de modéliser de nombreux systèmes concurrents grâce aux places, aux transitions et aux jetons. Cependant, ils présentent certaines limites : certaines propriétés ou opérations ne peuvent pas être représentées directement, ou nécessitent des modèles complexes. Pour dépasser ces limites, plusieurs extensions ont été proposées afin de :
- Augmenter le pouvoir d'expression des réseaux de Petri.
- Représenter des comportements plus complexes.
- Simplifier et réduire la taille des modèles.
- Prendre en compte de nouvelles caractéristiques, comme les données, le temps et les probabilités.

#figure(image("figures/page-42.png"), caption: [Diapositive 42])

Exemple : Dans notre système de réservation, nous voulons réaliser deux opérations :
- Confirmer une réservation lorsqu'une place est disponible.
- Rejeter une réservation lorsqu'il ne reste aucune place. Le réseau de Petri classique permet facilement de représenter la consommation d'un jeton lorsqu'une place est disponible. Mais une difficulté apparaît : comment représenter la condition « il ne reste aucune place disponible » ? C'est ici qu'intervient une première extension : l'arc inhibiteur.

#figure(image("figures/page-43.png"), caption: [Diapositive 43])

Question : Dans notre système de réservation, nous avons deux transitions :
- ConfirmerReservation : consomme un jeton de la place PlacesDisponibles.
- RejeterReservation : doit être exécutée uniquement lorsqu'il ne reste aucune place disponible. Peut-on représenter directement cette deuxième condition avec un réseau de Petri classique ?

#figure(image("figures/page-44.png"), caption: [Diapositive 44])

== Extensions des réseaux de petri: les arcs inhibiteurs
Dans un réseau de Petri classique, une transition est franchissable lorsque toutes ses places d'entrée contiennent suffisamment de jetons. Autrement dit, le réseau permet de tester la présence d'un certain nombre de jetons dans une place. En revanche, il ne permet pas de tester directement leur absence. Cette opération est appelée test à zéro. Le test à zéro consiste à vérifier qu'une place ne contient aucun jeton.

#figure(image("figures/page-45.png"), caption: [Diapositive 45])

== Vérifier le cas de réservation simultanée de la dernière place
Le réseau de Petri classique permet de modéliser et de vérifier l'exclusion mutuelle lors de réservations simultanées grâce au partage d'une ressource. Cependant, il ne permet pas de tester directement l'absence de jetons dans une place pour déclencher explicitement une action de refus. Cette fonctionnalité peut être représentée à l'aide des arcs inhibiteurs. l'absence de double réservation est une propriété de sécurité que le RdP classique peut vérifier. Le test explicite de disponibilité nulle est une fonctionnalité supplémentaire apportée par les arcs inhibiteurs.

#figure(image("figures/page-46.png"), caption: [Diapositive 46])

== Principe de l'arc inhibiteur
Dans un réseau classique, un arc entrant exige la présence de jetons. Un arc inhibiteur permet au contraire de représenter une condition d'absence de jetons. Il empêche le franchissement d'une transition lorsque la place associée contient un nombre de jetons supérieur ou égal au seuil défini, généralement un. Ainsi :
- Si la place contient au moins un jeton : la transition est bloquée.
- Si la place ne contient aucun jeton : la condition de l'arc inhibiteur est satisfaite.

#figure(image("figures/page-47.png"), caption: [Diapositive 47])

#figure(image("figures/page-48.png"), caption: [Diapositive 48])

Exemple : Considérons une place PlacesDisponibles qui représente le nombre de places encore disponibles pour un événement. Supposons que la capacité de l'événement soit de deux places. Situation 1 : une place est encore disponible Places disponibles —----------------------\> 1 jeton Confirmer (Possible) Situation 2 : aucune place n'est disponible Places disponibles —----------------------\> 0 jeton Rejeter (Possible)

#figure(image("figures/page-49.png"), caption: [Diapositive 49])

Un arc inhibiteur est représenté graphiquement par une flèche terminée par un petit cercle. Il permet d'activer une transition lorsque la place d'origine ne contient aucun jeton. Il permet de représenter une condition d’absence de jetons dans une place. Il offre une capacité de modélisation supplémentaire par rapport aux arcs classiques

#figure(image("figures/page-50.png"), caption: [Diapositive 50])

il autorise le franchissement d’une transition uniquement si la place d’origine ne contient aucun jeton (ou, plus généralement, si son marquage est inférieur à un seuil donné). Il permet donc de modéliser des conditions qui dépendent de l’absence d’un événement, d’une ressource ou d’un état. Attention : l’arc inhibiteur ne consomme aucun jeton. Il vérifie simplement une condition qui détermine si le franchissement de la transition concernée est autorisé ou bloqué.

#figure(image("figures/page-51.png"), caption: [Diapositive 51])

Comparaison entre réseau classique et réseau avec arc inhibiteur : Réseau classique Réseau avec arc inhibiteur Teste la présence de jetons. Teste l'absence de jetons. Une transition peut être activée si les conditions d'entrée sont satisfaites. Une transition peut être activée si la place reliée par l'arc inhibiteur est vide. Ne permet pas directement le test à zéro. Permet le test à zéro.

#figure(image("figures/page-52.png"), caption: [Diapositive 52])

Besoins qui ne peuvent pas être vérifiés par réseaux de Petri classiques. Limitation du réseau classique Extension Rejeter une réservation si aucune place n'est disponible. Impossible de tester directement l'absence de jetons. Arcs inhibiteurs Identifier les utilisateurs et les réservations. Les jetons sont indistinguables dans le modèle classique. Réseaux colorés Délai maximal de paiement. Le modèle classique ne représente pas directement les délais. Réseaux temporisés Étudier les délais et les échecs de traitement. Le modèle classique ne représente pas directement les durées probabilistes. Réseaux stochastiques Séparer réservation, paiement et gestion des places. Un modèle complexe peut devenir difficile à lire et à maintenir Réseaux hiérarchiques

#figure(image("figures/page-53.png"), caption: [Diapositive 53])

== Son rôle
Critères RDP classique RDP avec arcs inhibiteurs Vérifier la présence de jetons. oui oui Vérifier l’absence de jetons. Pas directement oui Tester si une place est vide. Pas directement oui Modéliser une condition négative. Plus complexe Plus simple Exprimer une condition de blocage. Avec des mécanismes supplémentaires. Directement

#figure(image("figures/page-54.png"), caption: [Diapositive 54])

== Réseaux de petri colorés (colored petri nets)
Dans les réseaux colorés, les jetons peuvent transporter des informations : identifiants, valeurs, types ou données. Exemple : Les jetons peuvent représenter les demandes des utilisateurs :
- Demande de l'utilisateur A.
- Demande de l'utilisateur B.
- Demande de l'utilisateur C. On peut ainsi représenter plusieurs demandes dans une même place sans créer une place distincte pour chaque utilisateur.

#figure(image("figures/page-55.png"), caption: [Diapositive 55])

Application : représenter les identifiants des utilisateurs et suivre les demandes individuellement. Cette extension est particulièrement utile si l'on veut aller au-delà du modèle simplifié où les jetons représentent uniquement des quantités.

#figure(image("figures/page-56.png"), caption: [Diapositive 56])

== Réseaux de petri temporels (timed petri nets)
Les réseaux temporels ajoutent une dimension temporelle. Ils permettent de représenter :
- Les délais d'attente.
- La durée d'une opération.
- Les échéances.
- Les temporisations.

#figure(image("figures/page-57.png"), caption: [Diapositive 57])

Exemple :
- Une place peut être temporairement réservée pendant dix minutes.
- Si l'utilisateur ne confirme pas sa demande dans ce délai, la réservation temporaire expire et la place est libérée. Application : systèmes temps réel, gestion des délais et réservations temporaires.

#figure(image("figures/page-58.png"), caption: [Diapositive 58])

== Réseaux de petri stochastiques
Les réseaux stochastiques introduisent des durées ou des événements aléatoires. Ils permettent d'étudier :
- Le temps moyen de traitement d'une demande.
- La probabilité qu'une demande soit abandonnée.
- La probabilité d'une surcharge du système.
- Les performances et la disponibilité du service. Application : évaluation des performances et analyse de fiabilité.

#figure(image("figures/page-59.png"), caption: [Diapositive 59])

== Réseaux de petri hiérarchiques
Les réseaux hiérarchiques permettent de décomposer un grand réseau en plusieurs sous-réseaux. Dans notre projet, on peut distinguer :
+ Gestion des demandes.
+ Gestion des places disponibles.
+ Gestion des confirmations.
+ Gestion des annulations. Cette décomposition permet de mieux organiser la modélisation d'un système complexe.

#figure(image("figures/page-60.png"), caption: [Diapositive 60])

== Références
BOUKALA, Mohand Cherif. Vérification formelle, support de cours, 9 février 2024.
Winskel, G., & Nielsen, M. (1995). Models for Concurrency. In S. Abramsky, D. M. Gabbay, & T. S. E. Maibaum (Eds.), Handbook of Logic in Computer Science, Volume 4: Semantic Modelling. Oxford University Press.

#figure(image("figures/page-61.png"), caption: [Diapositive 61])

Merci 62,,

#figure(image("figures/page-62.png"), caption: [Diapositive 62])

