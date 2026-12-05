#set document(title: "Chapitre 4 — Automates et systèmes de transitions", author: "")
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

= Chapitre 4 — Automates et systèmes de transitions

== Introduction
Lors du développement d’un logiciel, il ne suffit pas de définir les données qu’il manipule et les opérations qu’il réalise. Il faut également comprendre comment son comportement évolue au cours du temps, quelles actions sont autorisées, dans quelles conditions un état peut être atteint et quels comportements doivent être interdits.

Prenons l’exemple d’un système de réservation de places en ligne. ➔ Une demande de réservation peut être en attente, confirmée ou rejetée. ➔ Une demande confirmée ne devrait pas être confirmée une seconde fois ➔ et une demande rejetée ne devrait pas devenir confirmée sans une nouvelle opération explicitement prévue.

Comment représenter ces comportements de manière précise ? Comment vérifier qu’une transition est autorisée ? Comment détecter un état qui ne devrait jamais être atteint ? Les automates finis et les systèmes de transitions permettent de répondre à ces questions en représentant le système à travers ses états et les transitions qui les relient.

Modèles Formels à Base d’automates

== Automate
Un automate est une machine abstraite utilisée dans l’étude des langages formels. Le Terme automate est un terme générique qui désigne de nombreuses variantes : 1- Systèmes de transitions (étiquetées) 2- Structures de Kripke (étiquetés), ....
- Le comportement d’un automate est dirigé par un mot fourni en entrée.
- un mot est une séquence ou suite de symboles appelés alphabet.

Le comportement d’un automate est dirigé par un mot fourni en entrée. un mot est une séquence ou suite de symboles appelés alphabet. L’automate prend un mot en entrée et démarre de son état initial. Il parcourt le mot en utilisant les transitions afin de déterminer, pour chaque lettre, le prochain état à visiter. Si, à la fin de la lecture, la machine est dans un état accepteur ou final, on dit qu’elle accepte l’entrée. Autrement, on dit qu’elle la rejette. L’ensemble des entrées acceptées forme un langage L, qui est le langage accepté par l’automate.

Un automate peut être déterministes ou non déterministes. Dans un automate déterministe, pour chaque état et chaque symbole d'entrée, il existe au maximum un seul état suivant (exactement un si l'automate est complet). Autrement dit, il n'y a aucun choix à faire : le comportement est déterminé.

Dans un automate non déterministe, pour un même état et un même symbole d'entrée, plusieurs transitions peuvent être possibles. L'automate peut donc avoir plusieurs états suivants possibles. L’automate est dit fini s’il possède un nombre fini d’états distincts.

== Qu’est-ce qu’un état ?
Un état décrit une situation possible d’un système à un instant donné. Il caractérise les informations pertinentes pour comprendre le comportement du système et déterminer quelles actions peuvent être exécutées. Un état n’est donc pas nécessairement une seule variable : il peut représenter une combinaison de plusieurs valeurs.

== Un état
Exemple : système de réservation Considérons une demande de réservation. Son état peut être représenté par une variable statut :
- EnAttente : la demande a été reçue, mais elle n’a pas encore été traitée ;
- Confirmee : une place a été attribuée à la demande ;
- Rejetee : la demande n’a pas pu être acceptée Ces états constituent une abstraction : on ne représente pas ici tous les détails techniques du système, comme l’identifiant de l’utilisateur, l’heure de la demande ou les informations de paiement.

== Événement
Un événement est une occurrence qui peut déclencher une évolution du système. Dans notre application, les événements peuvent être :
- soumettre : l’utilisateur envoie une demande ;
- verifierDisponibilite : le système vérifie les places disponibles ;
- confirmer : le système confirme la réservation ;
- rejeter : le système refuse la demande ;
- annuler : une réservation confirmée est annulée, si cette fonctionnalité est prévue. Il faut distinguer l’état de l’événement : l’état décrit une situation, tandis que l’ événement correspond à une action ou à une occurrence susceptible de provoquer un changement. Par exemple, EnAttente est un état, alors que confirmer est un événement

== Transition
Une transition représente le passage d’un état à un autre, éventuellement à la suite d’un événement et sous certaines conditions. On peut la représenter ainsi : Exemple : Cette transition n’est autorisée que si une place est disponible. Une autre transition est possible lorsque toutes les places sont déjà attribuées :

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Notation : État courant — événement → Nouvel état. Exemple : EnAttente — place disponible → Confirmee. La transition de rejet est explicitée à la page 28.
]

#figure(image("figures/chapitre-04-page-13.png"), caption: [Support original — chapitre 4, diapositive 13])

Ainsi, une transition peut être associée à une condition, appelée aussi garde, qui doit être satisfaite pour que le changement d’état puisse avoir lieu

== État, événement et transition
Notion Signification Exemple État Situation du système EnAttente Événement Action ou occurrence confirmer Condition (garde) Condition à satisfaire placesDisponibles \> Transition Changement d’état autorisé EnAttente → Confirmee

== Système de transitions étiquetés (ste)
Un système de transitions étiquetées A est un quadruplet A = \<S; S0; E; R\> où :
- S est un ensemble fini d’états,
- S0 S est l’ensemble des états initiaux,
- E est un ensemble fini d’étiquettes (noms d’actions ou d’événements),
- R S x E x S est l’ensemble de transitions étiquetées,

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  A = ⟨S, S0, E, R⟩ S0 ⊂ S. R ⊂ S × E × S.
]

#block(fill: rgb("#fff4e5"), inset: 10pt, radius: 4pt, width: 100%)[
  *Note :* Le support utilise le signe ⊂ pour exprimer l'inclusion. On rencontre aussi la convention ⊆ ; l'idée essentielle est que les états initiaux sont des états du système et que les transitions sont des triplets état/action/état.
]

#figure(image("figures/chapitre-04-page-16.png"), caption: [Support original — chapitre 4, diapositive 16])

== Automates finis : définition et représentation
Un automate fini est un modèle mathématique qui représente un système possédant un nombre fini d’ états et des transitions entre ces états. Dans sa forme classique, un automate fini déterministe est défini par le tuple :

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Tuple affiché : A = (Q, Σ, δ, q0, F).
]

#figure(image("figures/chapitre-04-page-17.png"), caption: [Support original — chapitre 4, diapositive 17])

où :
- Q : ensemble fini des états ;
- Σ: alphabet des événements ou symboles d’entrée ;
- δ: fonction de transition ;
- q\_0 : état initial ;
- F : ensemble des états finaux. Pour un automate déterministe classique, la fonction de transition est :

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Fonction de transition affichée : δ : Q × Σ → Q.
]

#block(fill: rgb("#fff4e5"), inset: 10pt, radius: 4pt, width: 100%)[
  *Note :* Cette fonction totale correspond au cas déterministe complet. La page 8 distingue justement l'automate déterministe éventuellement incomplet, où au plus une transition est définie par couple état/symbole.
]

#figure(image("figures/chapitre-04-page-18.png"), caption: [Support original — chapitre 4, diapositive 18])

Elle associe à chaque état et à chaque symbole d’entrée un état suivant. Cette définition classique est utile pour comprendre les automates finis. Pour la modélisation de logiciels, on utilise également des automates d’états avec des transitions conditionnelles et des systèmes de transitions plus généraux.

== Représentation graphique
Un automate est généralement représenté par un graphe orienté :
- les sommets représentent les états ;
- les flèches représentent les transitions ;
- les étiquettes des flèches indiquent les événements ou conditions ;
- une flèche entrante sans origine visible désigne l’état initial ;
- les états finaux sont généralement représentés par un double cercle dans les automates classiques.



#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Schéma : une flèche Début entre dans l'état En attente. En attente — Place disponible → Confirmée. En attente — Aucune place → Rejetée. Confirmée et Rejetée sont représentées par des doubles cercles.
]

#figure(image("figures/chapitre-04-page-21.png"), caption: [Support original — chapitre 4, diapositive 21])

== Automate déterministe et non déterministe
Dans un automate déterministe, pour un état donné et un événement donné, il existe au plus une transition possible vers un état suivant. Dans un automate non déterministe, plusieurs transitions peuvent être possibles pour un même état et un même événement. Le modèle peut alors représenter plusieurs évolutions possibles. Il est important de noter que le non-déterminisme ne signifie pas automatiquement qu’il existe des probabilités. Il indique seulement que plusieurs évolutions sont possibles. Pour représenter la probabilité de chaque évolution, il faut utiliser un modèle probabiliste.

== Quand utiliser un automate fini ?
Les automates sont particulièrement utiles pour modéliser :
- le cycle de vie d’une demande ;
- les états d’une commande dans un commerce électronique ;
- l’authentification d’un utilisateur ;
- les états d’un protocole de communication ;
- les phases d’une tâche dans un système logiciel. Ils sont faciles à visualiser et à simuler. Cependant, lorsque le comportement dépend de plusieurs composants qui évoluent simultanément, un modèle plus général peut être nécessaire.

== États initiaux, états terminaux et transitions
L’état initial est l’état dans lequel le système se trouve au début de son exécution. Dans le système de réservation, on peut distinguer deux niveaux :
- l’état initial du système global : aucune demande n’a encore été traitée ;
- l’état initial d’une demande : la demande n’a pas encore été soumise. Pour notre modèle du cycle de vie d’une demande, nous choisissons EnAttente comme état initial, en considérant que la demande vient d’être soumise et enregistrée. Le choix de l’état initial dépend donc de la frontière du système étudié. Si l’on veut modéliser le processus depuis l’action de l’utilisateur, on peut ajouter un état NonSoumise et une transition vers EnAttente.

Un état intermédiaire est un état par lequel le système peut passer sans que le processus soit terminé. Par exemple, une demande peut passer par les états suivants : Soumise → EnAttente → EnCoursDeTraitement → Confirmee L’état EnCoursDeTraitement permet de représenter une étape supplémentaire entre la réception de la demande et la décision finale. Les états intermédiaires sont utiles lorsque le processus contient plusieurs étapes, des validations ou des interactions avec d’autres composants.

Un état terminal représente un état dans lequel le processus étudié est considéré comme terminé. Dans notre exemple, on peut considérer que les états terminaux sont :
- Confirmee ;
- Rejetee. Une fois la demande confirmée ou rejetée, le processus de traitement initial est terminé. Attention : un état terminal n’est pas nécessairement un état sans transition dans tous les types de systèmes. Dans notre modèle simplifié, il n’a pas de transition sortante. Dans un système plus complet, une réservation confirmée pourrait ensuite être annulée, ce qui nécessiterait de représenter un nouveau comportement.

Proposition atomique Proposition atomique est Une proposition atomique est une variable qui prend l’une des valeurs vrai ou faux.

== Conditions de transition
Une transition peut être soumise à une condition logique, appelée garde. Exemple : La transition est autorisée si le nombre de places disponibles est strictement positif. À l’inverse :

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Une transition peut être soumise à une condition logique, appelée garde. EnAttente — \[placesDisponibles \> 0\] → Confirmee. La transition est autorisée si le nombre de places disponibles est strictement positif. À l'inverse : EnAttente — \[placesDisponibles = 0\] → Rejetee.
]

#figure(image("figures/chapitre-04-page-28.png"), caption: [Support original — chapitre 4, diapositive 28])

Dans ce modèle, la disponibilité détermine la décision. Ces deux conditions sont complémentaires si le nombre de places disponibles est toujours un entier positif ou nul. Il faut néanmoins veiller à ce que le modèle soit complet : toute situation pertinente doit avoir une évolution définie, sauf si le blocage est intentionnel.

== Invariants associés aux états
Un invariant est une propriété qui doit rester vraie dans tous les états considérés comme valides du système. Pour la réservation, nous pouvons définir :

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Invariant affiché : 0 ≤ placesDisponibles ≤ capacite.
]

#figure(image("figures/chapitre-04-page-30.png"), caption: [Support original — chapitre 4, diapositive 30])

Si chaque réservation confirmée consomme exactement une place et qu’aucune place n’est réservée autrement, nous pouvons également écrire : Cette propriété doit être adaptée si le système comporte des annulations, des réservations temporaires ou des places bloquées.

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Invariant de conservation affiché : placesDisponibles + reservationsConfirmees = capacite.
]

#figure(image("figures/chapitre-04-page-31.png"), caption: [Support original — chapitre 4, diapositive 31])

Systèmes de Transitions

== Systèmes de transitions et traces d’exécution
Les automates classiques sont utiles pour représenter le cycle de vie d’un processus. Les systèmes de transitions offrent un cadre plus général pour décrire les évolutions possibles d’un système logiciel. Définition formelle: Un système de transitions peut être défini par le triplet :

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Triplet affiché : T = (S, →, S0).
]

#figure(image("figures/chapitre-04-page-33.png"), caption: [Support original — chapitre 4, diapositive 33])

où :
- S: est l’ensemble des états possibles ;
- : est la relation de transition entre les états ;
- S\_0: est l’ensemble des états initiaux. La relation de transition peut être écrite: Cette notation signifie que le système peut passer de l’état s à l’état s'. Contrairement à la définition classique d’un automate fini, un système de transitions n’exige pas nécessairement un alphabet d’entrée explicite ni une fonction de transition déterministe. Les transitions peuvent être décrites par des actions, des événements ou des conditions.

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  → est la relation de transition entre les états. Une transition s'écrit s → s'.
]

#figure(image("figures/chapitre-04-page-34.png"), caption: [Support original — chapitre 4, diapositive 34])

trace d’exécution Qu’est-ce qu’une trace d’exécution ? Une trace d’exécution est une séquence d’états successifs reliés par des transitions autorisées. Par exemple :
== E a c
Cette trace représente une demande qui est en attente, entre en traitement, puis est confirmée. Une autre trace possible est :
== E a r
Elle représente une demande rejetée.

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Traces illustrées : E → A → C et E → A → R. E : demande en attente ; A : demande en traitement ; C : confirmée ; R : rejetée.
]

#figure(image("figures/chapitre-04-page-35.png"), caption: [Support original — chapitre 4, diapositive 35])

trace d’exécution En revanche, la séquence :
== E c
+ n’est pas une trace valide du modèle précédent, car aucune transition directe entre E et C n’a été définie.
+ Une trace peut être finie ou infinie. Dans les systèmes qui modélisent un logiciel en fonctionnement continu, il est souvent utile d’ étudier les traces infinies afin de vérifier des propriétés portant sur toute l’exécution.

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Séquence illustrée comme non valide dans ce modèle : E → C.
]

#block(fill: rgb("#fff4e5"), inset: 10pt, radius: 4pt, width: 100%)[
  *Note :* Cette invalidité dépend du modèle avec l'étape intermédiaire A. Elle ne doit pas être appliquée au modèle simplifié de la page 21, qui comporte justement une transition directe de l'attente vers la confirmation.
]

#figure(image("figures/chapitre-04-page-36.png"), caption: [Support original — chapitre 4, diapositive 36])

Pourquoi les traces sont-elles importantes ? Les traces permettent de :
+ comprendre les scénarios d’exécution possibles ;
+ identifier les transitions manquantes ;
+ repérer les séquences d’événements interdites ;
+ analyser le comportement d’un système avant son implémentation ;
+ comprendre un contre-exemple produit par un outil de vérification. Par exemple, si une réservation est confirmée alors qu’aucune place n’est disponible, la trace qui mène à cette confirmation peut révéler une erreur dans les règles de transition ou dans la gestion de la disponibilité.

== Accessibilité des états
Un état s est dit accessible depuis un état initial si le système peut atteindre (s) en exécutant zéro, une ou plusieurs transitions autorisées. Autrement dit, un état est accessible s’il existe une trace qui relie un état initial à cet état. Si s\_0 est l’état initial, on peut écrire : Le symbole \* désigne une séquence de zéro ou plusieurs transitions.

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Notation affichée : s0 →\* s. →\* représente zéro, une ou plusieurs transitions.
]

#figure(image("figures/chapitre-04-page-38.png"), caption: [Support original — chapitre 4, diapositive 38])

Un état initial est donc accessible depuis lui-même, même si aucune transition n’a encore été exécutée. Pourquoi rechercher les états inaccessibles ? Un état inaccessible peut révéler :
- une erreur dans la définition des transitions ;
- une condition de garde impossible à satisfaire ;
- un état inutile dans le modèle ;
- un comportement qui a été prévu mais qui ne peut jamais se produire.

== Accessibilité et états interdits
L’analyse d’accessibilité permet de vérifier qu’un état interdit ne peut pas être atteint. Par exemple, définissons un état D qui représente une double attribution de la même place. L’objectif est de vérifier :

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Propriété affichée : ∀s ∈ Reach(S0), s ≠ D. Forme équivalente : D ∉ Reach(S0).
]

#figure(image("figures/chapitre-04-page-40.png"), caption: [Support original — chapitre 4, diapositive 40])

où désigne l’ensemble des états accessibles depuis les états initiaux. Si D est accessible, le modèle admet au moins une exécution conduisant à une double attribution. Il faut alors analyser le chemin qui y mène et corriger le modèle ou les règles du système.

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Notation affichée : Reach(S0), ensemble des états accessibles depuis les états initiaux.
]

#figure(image("figures/chapitre-04-page-41.png"), caption: [Support original — chapitre 4, diapositive 41])

Merci ☺ 42,,

