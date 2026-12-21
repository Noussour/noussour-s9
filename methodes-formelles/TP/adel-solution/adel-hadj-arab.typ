#set document(title: "Réseaux de Petri : arcs inhibiteurs, concurrence, annulation, retour et priorité", author: "Adel HADJ ARAB")
#set page(
  paper: "a4",
  margin: (x: 2cm, y: 2.2cm),
  footer: context [
    #set text(8.5pt, fill: gray)
    Adel HADJ ARAB · Méthodes formelles #h(1fr) page #counter(page).display("1 / 1", both: true)
  ],
)
#set text(lang: "fr", size: 10.5pt)
#set par(justify: true, leading: 0.62em)
#set heading(numbering: "1.1")
#show heading.where(level: 1): it => block(above: 1.4em, below: 0.8em)[
  #set text(14pt, fill: rgb("#1e3a8a"))
  #it
]
#show heading.where(level: 2): it => block(above: 1.1em, below: 0.6em)[
  #set text(11.5pt, fill: rgb("#1e40af"))
  #it
]
#show raw: set text(font: "Menlo", size: 9pt)
#set table(stroke: 0.5pt + rgb("#cbd5e1"), inset: 5pt)
#show table.cell.where(y: 0): set text(weight: "bold")
#show figure.caption: set text(9pt, style: "italic")

#let note(body) = block(
  fill: rgb("#eff6ff"), stroke: (left: 3pt + rgb("#3b82f6")),
  inset: 8pt, width: 100%, radius: 2pt, body,
)
#let q(body) = block(above: 0.9em, below: 0.4em, text(weight: "bold", fill: rgb("#0f172a"), body))

// ---------------------------------------------------------------- Page de garde
#align(center)[
  #v(1.5cm)
  #text(11pt, fill: gray)[Méthodes formelles · Travail pratique]
  #v(0.4cm)
  #text(20pt, weight: "bold")[Réseaux de Petri : arcs inhibiteurs, concurrence,\ annulation, retour et priorité]
  #v(0.3cm)
  #text(12pt)[Modélisation d'un système de réservation d'une place]
  #v(0.8cm)
  #table(
    columns: 2, align: left, stroke: none,
    [*Étudiant*], [Adel HADJ ARAB],
    [*Matricule*], [222231482117],
    [*Module*], [Méthodes formelles],
    [*Date*], [Décembre 2026],
  )
]

#v(0.6cm)
#outline(title: [Sommaire], depth: 2, indent: auto)

#pagebreak()

// ---------------------------------------------------------------- 1
= Modèle commun aux trois réseaux

Le système étudié gère *une seule place* demandée par *deux utilisateurs* `U1` et `U2`. Les trois réseaux partagent la même base : chaque utilisateur possède son propre cycle de vie, et la place libre est un jeton unique partagé entre eux.

#table(
  columns: (auto, 1fr, auto),
  [Place], [Ce qu'elle représente], [Marquage initial],
  [`Repos_Ui`], [l'utilisateur `Ui` n'a pas encore fait de demande], [1],
  [`Demande_Ui`], [la demande de `Ui` est déposée et attend une réponse], [0],
  [`Reservee_Ui`], [la place est attribuée à `Ui`], [0],
  [`Annulee_Ui`], [`Ui` a annulé sa réservation (réseau 3)], [0],
  [`Disponible`], [nombre de places libres], [1],
)

#table(
  columns: (auto, 1fr),
  [Transition], [Événement modélisé],
  [`demander_Ui`], [`Ui` soumet une demande de réservation],
  [`accorder_Ui`], [le système accepte la demande et attribue la place],
  [`annuler_Ui`], [`Ui` annule sa réservation (réseau 3)],
)

*Arc inhibiteur.* Un arc inhibiteur d'une place `p` vers une transition `t` autorise le franchissement de `t` uniquement lorsque `p` est *vide*. Il ne consomme aucun jeton : il teste seulement l'absence de jeton.

*Outil.* Les réseaux ont été construits et simulés avec PIPE 5 (fichiers `.pnml`). Les graphes d'accessibilité ont été calculés à partir des mêmes réseaux.

#note[
  *Comment lire les captures.* Transition orange : elle vient d'être franchie. Transition verte : franchissable. Transition grise : bloquée. Arc rouge terminé par un petit cercle : arc inhibiteur. Dans les graphes d'accessibilité, un état s'écrit « état de U1, état de U2 | jetons dans `Disponible` » avec R = repos, D = demande, S = réservée, A = annulée ; les arcs sont étiquetés d = demander, a = accorder, x = annuler. Un cadre rouge marque un état mort (aucune transition franchissable).
]

// ---------------------------------------------------------------- 2
= Partie 1

== Réseau 1 : une seule demande en attente (arcs inhibiteurs)

*Exigences et traduction dans le réseau.*

- _Un nouvel utilisateur ne peut pas être accepté si un autre est déjà en attente_ : on place un arc inhibiteur de `Demande_U2` vers `demander_U1`, et un autre de `Demande_U1` vers `demander_U2`. Tant qu'un utilisateur attend, l'autre ne peut pas déposer sa demande.
- _L'attribution respecte la disponibilité réelle_ : `accorder_Ui` consomme, par des arcs ordinaires, un jeton de `Demande_Ui` *et* le jeton de `Disponible`. Sans jeton dans `Disponible`, aucune attribution n'est possible.

#table(
  columns: (auto, 1fr, auto, auto),
  [Transition], [Entrées (arcs ordinaires)], [Sortie], [Inhibée par],
  [`demander_U1`], [`Repos_U1`], [`Demande_U1`], [`Demande_U2`],
  [`demander_U2`], [`Repos_U2`], [`Demande_U2`], [`Demande_U1`],
  [`accorder_U1`], [`Demande_U1`, `Disponible`], [`Reservee_U1`], [—],
  [`accorder_U2`], [`Demande_U2`, `Disponible`], [`Reservee_U2`], [—],
)

#figure(image("figures/r1_reseau.png", width: 75%), caption: [Réseau 1 au marquage initial : `Repos_U1` = `Repos_U2` = `Disponible` = 1. Les deux transitions `demander` sont vertes, car aucune demande n'est encore en attente.])

#figure(image("figures/r1_simulation.png", width: 100%), caption: [Simulation du réseau 1, étape par étape.])

*Commentaire des étapes de la simulation.*

+ *`demander_U1` est franchie.* Le jeton passe de `Repos_U1` à `Demande_U1`. Comme `Demande_U1` n'est plus vide, l'arc inhibiteur rend `demander_U2` grise : U2 n'a plus le droit de demander. C'est exactement la règle « pas de nouvel utilisateur pendant qu'un autre attend ».
+ *`accorder_U1` est franchie.* Elle consomme le jeton de `Demande_U1` et celui de `Disponible` (qui tombe à 0) et produit un jeton dans `Reservee_U1`. `Demande_U1` est de nouveau vide : l'inhibition est levée et `demander_U2` redevient verte.
+ *`demander_U2` est franchie.* U2 dépose sa demande, mais `accorder_U2` reste grise : il lui manque le jeton de `Disponible`. Plus aucune transition n'est franchissable : le réseau est dans un *état mort*.

#figure(image("figures/r1_accessibilite.png", width: 60%), caption: [Graphe d'accessibilité du réseau 1 : 7 états et 6 arcs, dont 2 états morts.])

Le graphe confirme que l'état « D, D » (deux utilisateurs en attente en même temps) n'est *jamais atteint*. Les deux états morts sont symétriques : un utilisateur a la place, l'autre attend avec `Disponible` = 0.

== Réseau 2 : demandes concurrentes

*Exigences et traduction dans le réseau.*

- _Un utilisateur peut demander même si un autre attend_ : on retire les deux arcs inhibiteurs. `demander_Ui` dépend uniquement de `Repos_Ui`.
- _Acceptation seulement si une place est disponible_ : `accorder_Ui` garde son arc d'entrée depuis `Disponible`.
- _Une place attribuée ne peut plus être attribuée à un autre_ : `Disponible` ne contient qu'un jeton ; dès qu'une transition `accorder` le consomme, l'autre est désactivée.

Le réseau compte donc les mêmes 4 transitions que le réseau 1, mais seulement des arcs ordinaires (10 arcs au lieu de 12).

#figure(image("figures/r2_simulation.png", width: 100%), caption: [Simulation du réseau 2 : deux demandes en attente puis conflit sur la place.])

*Commentaire des étapes de la simulation.*

+ *`demander_U1` est franchie.* Contrairement au réseau 1, `demander_U2` reste verte : la demande de U1 n'empêche pas U2 de demander.
+ *`demander_U2` est franchie.* Les deux utilisateurs sont en attente. `accorder_U1` et `accorder_U2` sont vertes toutes les deux, mais elles ont besoin du *même* jeton de `Disponible` : c'est une situation de *conflit*.
+ *`accorder_U2` est franchie.* Le jeton de `Disponible` est consommé ; `accorder_U1` devient immédiatement grise. La place ne peut donc pas être donnée deux fois. U1 reste en attente sans aucune transition possible.

#figure(image("figures/r2_accessibilite.png", width: 80%), caption: [Graphe d'accessibilité du réseau 2 : 8 états et 10 arcs, dont 2 états morts.])

Par rapport au réseau 1, un état apparaît : « D, D | 1 », où les deux demandes coexistent. Deux arcs en sortent (un par gagnant possible) : c'est le point de conflit. Les états morts restent les mêmes.

== Comparaison des deux versions

#table(
  columns: (auto, 1fr, 1fr),
  [Critère], [Réseau 1 (arcs inhibiteurs)], [Réseau 2 (concurrent)],
  [Traitement des demandes], [Séquentiel : une demande en attente au maximum ; les autres sont refusées à l'entrée.], [Libre : toutes les demandes sont enregistrées et attendent ensemble.],
  [Conditions d'acceptation], [Demande déposée et `Disponible` ≥ 1.], [Identiques : demande déposée et `Disponible` ≥ 1.],
  [Rôle des arcs inhibiteurs], [Contrôler l'*entrée* : empêcher qu'une deuxième demande soit déposée.], [Aucun arc inhibiteur.],
  [Conflit sur la place], [Impossible.], [Oui, quand deux demandes attendent.],
  [Blocage / attente], [2 états morts : le perdant attend indéfiniment. Un utilisateur en attente bloque aussi l'entrée des autres.], [2 états morts : le perdant attend indéfiniment.],
  [Transitions / arcs], [4 / 12 (dont 2 inhibiteurs)], [4 / 10],
  [États accessibles], [7 (6 arcs)], [8 (10 arcs)],
  [Double attribution], [Impossible.], [Impossible.],
  [Avantages], [Pas de conflit, moins d'états, ordre de traitement clair.], [Plus réaliste, aucune demande refusée à l'entrée, modèle plus simple (pas d'extension).],
  [Inconvénients], [Restrictif, peu réaliste ; inhibiteurs = analyse plus difficile.], [Gagnant choisi de façon non déterministe, pas d'équité.],
)

*Interprétation.* Le point essentiel est que la *garantie « une place, un seul bénéficiaire » ne vient pas de l'arc inhibiteur* : elle vient du jeton unique de `Disponible`, présent dans les deux réseaux. L'arc inhibiteur agit seulement sur l'admission des demandes ; il réduit le nombre d'états (7 contre 8) en supprimant l'entrelacement où les deux demandes sont déposées. Il ne résout pas le blocage : dans les deux versions, l'utilisateur non servi reste coincé, car rien ne libère la place. De plus, ajouter des arcs inhibiteurs donne aux réseaux de Petri la puissance d'une machine de Turing : l'accessibilité n'est plus décidable en général, ce qui complique l'analyse formelle.

*Choix : réseau 2.* Il correspond à un vrai système de réservation, où plusieurs clients peuvent demander la dernière place en même temps. Le conflit est correctement résolu (un seul gagnant), sans mécanisme supplémentaire. Le réseau 1 ne se justifie que si l'on veut imposer un traitement strictement un par un.

// ---------------------------------------------------------------- 3
= Partie 2 : réseau 3, annulation de réservation

== Construction du réseau

Le réseau 3 reprend le réseau 2 (choisi en partie 1) et ajoute pour chaque utilisateur une transition d'annulation :

#table(
  columns: (auto, auto, 1fr),
  [Transition], [Entrée], [Sorties],
  [`annuler_U1`], [`Reservee_U1`], [`Annulee_U1` et *`Disponible`*],
  [`annuler_U2`], [`Reservee_U2`], [`Annulee_U2` et *`Disponible`*],
)

L'arc `annuler_Ui → Disponible` est l'élément clé : c'est lui qui rend la place au système. La place `Annulee_Ui` garde la trace de l'annulation.

#figure(image("figures/r3_reseau.png", width: 85%), caption: [Réseau 3 au marquage initial.])

== Simulation du scénario demandé

#figure(image("figures/r3_simulation.png", width: 100%), caption: [Simulation du réseau 3 : U1 réserve, U2 attend, U1 annule, U2 obtient la place.])

*Commentaire des étapes.*

+ *`demander_U1`* : U1 dépose sa demande (`Demande_U1` = 1).
+ *`accorder_U1`* : la demande est acceptée, `Disponible` passe à 0 et `Reservee_U1` = 1.
+ *`demander_U2`* : U2 demande à son tour ; `accorder_U2` est grise car `Disponible` = 0. U2 est en attente.
+ *`annuler_U1`* : U1 annule. Le jeton de `Reservee_U1` part dans `Annulee_U1`, et *un jeton est remis dans `Disponible`*. `accorder_U2` devient verte.
+ *`accorder_U2`* : on franchit explicitement la transition ; U2 obtient la place (`Reservee_U2` = 1, `Disponible` = 0).

#figure(image("figures/r3_accessibilite.png", width: 100%), caption: [Graphe d'accessibilité du réseau 3 : 15 états et 20 arcs, un seul état mort.])

== Réponses aux questions

#q[La place libérée redevient-elle disponible ?]
Oui. Grâce à l'arc `annuler_U1 → Disponible`, l'annulation remet le jeton dans `Disponible` (étape 4). On vérifie l'invariant `Disponible + Reservee_U1 + Reservee_U2 = 1` dans tous les états du graphe : la place est toujours soit libre, soit attribuée à exactement un utilisateur.

#q[Le deuxième utilisateur peut-il être accepté automatiquement ?]
Non. Après l'annulation, `accorder_U2` devient seulement *franchissable*. Un réseau de Petri n'impose jamais le franchissement d'une transition : il décrit ce qui *peut* se produire. Il a fallu franchir `accorder_U2` explicitement (étape 5). Pour une acceptation automatique, il faudrait une règle supplémentaire (priorité ou transition immédiate dans un réseau temporisé).

#q[Dans quelles conditions la réservation du deuxième utilisateur peut-elle être confirmée ?]
Deux conditions doivent être réunies en même temps : `Demande_U2` = 1 (U2 a bien demandé) *et* `Disponible` ≥ 1 (la place a été libérée par une annulation). Avec plusieurs utilisateurs en attente, U2 devrait en plus gagner le conflit sur ce jeton, sans aucune priorité garantie.

#q[Existe-t-il un risque de blocage ou de perte de la place ?]
- *Perte de place :* non, l'invariant ci-dessus le prouve.
- *Blocage :* le seul état mort est « A, A | 1 » (les deux utilisateurs ont annulé et la place est libre) : c'est la fin normale du scénario, pas une erreur.
- *Attente :* il reste un risque de *famine*. Dans l'état « S, D | 0 », U2 attend tant que U1 n'annule pas. Cet état n'est pas mort (`annuler_U1` reste franchissable), mais rien n'oblige U1 à annuler.

== Contre-exemple : annulation sans restitution de la place

Pour montrer l'importance de l'arc `annuler_Ui → Disponible`, on l'a retiré dans une variante du réseau 3.

#figure(image("figures/r3_perte_simulation.png", width: 100%), caption: [Variante fautive : après l'annulation de U1, `Disponible` reste à 0 et `accorder_U2` reste grise.])

Dans cette variante, le jeton de la place finit dans `Annulee_U1` et ne revient jamais. Le graphe d'accessibilité a 12 états et 2 états morts, dont « A, D | 0 » : U1 a annulé, U2 attend, et aucune place n'est disponible. La place est *perdue* et l'invariant de conservation est violé. Ce contre-exemple montre que la correction du réseau 3 tient entièrement à cet arc de retour.

// ---------------------------------------------------------------- 4
= Partie 3 : nouvelles versions du réseau

#note[
*Notation.* Les nouvelles versions utilisent les places `Libres` / `Occupees` (place disponible / prise) et, pour chaque utilisateur `Ui`, `Attente_Ui`, `Confirmee_Ui`, `Refusee_Ui`, `Annulee_Ui` (puis `Idle_Ui` et `Demande_Ui` selon la version). Un marquage est noté par une lettre par utilisateur : *I* (Idle), *D* (Demande), *A* (Attente), *C* (Confirmée), *R* (Refusée), *X* (Annulée), suivie de *L1* (`Libres` = 1) ou *O1* (`Occupees` = 1). Exemple : `C1 A2 D3 O1`. Un arc inhibiteur `P ⊸ t` autorise `t` seulement si `P` est vide, sans consommer de jeton. Les schémas sont ceux du simulateur PIPE : vert = éléments ajoutés par la version, rouge = éléments liés à un blocage ou un conflit.
]

#let sim(..rows) = table(
  columns: (auto, auto, auto, 1.3fr, 1.6fr), align: left + horizon,
  inset: 4pt,
  table.header([Étape], [Transition], [Marquage], [Transitions franchissables], [Observation]),
  ..rows.pos().flatten().map(x => text(8.5pt, x)),
)

== Version 1 : modèle général avec 2 arcs inhibiteurs

*Architecture.* Deux utilisateurs et une place. 10 places, 8 transitions, 2 arcs inhibiteurs. Marquage initial `A1 A2 L1`.
- `reserver_Ui` : consomme `Attente_Ui` et `Libres`, produit `Confirmee_Ui` et `Occupees`.
- `refuser_Ui` : `Attente_Ui` vers `Refusee_Ui`, gardée par l'arc inhibiteur `Libres ⊸ refuser_Ui` : on ne refuse que s'il n'y a plus de place.
- `abandonner_Ui` : `Attente_Ui` vers `Annulee_Ui`, sans toucher à la place.
- `annuler_Ui` : consomme `Confirmee_Ui` et `Occupees`, produit `Annulee_Ui` et rend le jeton à `Libres`.

#figure(image("figures/v1_reseau.png", width: 85%), caption: [Version 1 : les 2 arcs inhibiteurs `Libres ⊸ refuser_Ui` (rouge). `Refusee_Ui` et `Annulee_Ui` n'ont aucune transition de sortie.])

*Scénario 1 : U1 réserve, U2 est refusé, puis U1 annule.*
#sim(
  ([M0], [-], [`A1 A2 L1`], [reserver_U1, reserver_U2, abandonner_U1, abandonner_U2], [Conflit sur `Libres`. Les refus sont inhibés car `Libres` = 1.]),
  ([M1], [reserver_U1], [`C1 A2 O1`], [annuler_U1, refuser_U2, abandonner_U2], [U1 a la place. `Libres` vide, donc `refuser_U2` s'active.]),
  ([M2], [refuser_U2], [`C1 R2 O1`], [annuler_U1], [U2 est rejeté.]),
  ([M3], [annuler_U1], [`X1 R2 L1`], [aucune], [*Blocage* : la place est libre mais U2, refusé, ne peut plus redemander.]),
)

*Scénario 2 : U1 annule avant le refus, U2 récupère la place.*
#sim(
  ([M1], [reserver_U1], [`C1 A2 O1`], [annuler_U1, refuser_U2, abandonner_U2], [U1 réserve, U2 attend.]),
  ([M2], [annuler_U1], [`X1 A2 L1`], [reserver_U2, abandonner_U2], [Place rendue : `refuser_U2` est de nouveau inhibée, `reserver_U2` s'active.]),
  ([M3], [reserver_U2], [`X1 C2 O1`], [annuler_U2], [U2 obtient la place libérée.]),
  ([M4], [annuler_U2], [`X1 X2 L1`], [aucune], [*Blocage* : place libre, plus aucun utilisateur actif.]),
)

#figure(image("figures/v1_accessibilite.png", width: 75%), caption: [Graphe d'accessibilité de la version 1 : 12 marquages, 18 arcs, 3 marquages morts (rouge). r = reserver, f = refuser, b = abandonner, x = annuler.])

*Interprétation.*
- *Correct :* réseau sauf (1-borné) et quasi-vivant. Invariants `Libres + Occupees = 1`, `Occupees = Confirmee_U1 + Confirmee_U2` et `Attente_Ui + Confirmee_Ui + Refusee_Ui + Annulee_Ui = 1`, donc jamais de double réservation. Les inhibiteurs empêchent tout refus tant qu'une place est libre.
- *Blocages :* 3 marquages morts (`X1 X2 L1`, `X1 R2 L1`, `R1 X2 L1`) ; `Refusee_Ui` et `Annulee_Ui` sont des puits, le réseau n'est ni vivant ni réversible.
- *Priorité :* en M0 le choix entre `reserver_U1` et `reserver_U2` est non déterministe.

== Version 2 : modèle avec 4 arcs inhibiteurs

*Architecture.* On ajoute à la version 1 la phase d'entrée du réseau 1 (`Idle_Ui`, `demander_Ui`). 12 places, 10 transitions, 4 arcs inhibiteurs : les 2 de refus (`Libres ⊸ refuser_Ui`) et 2 d'admission (`Attente_U2 ⊸ demander_U1`, `Attente_U1 ⊸ demander_U2`). Marquage initial `I1 I2 L1`.

#figure(image("figures/v2_reseau.png", width: 85%), caption: [Version 2 : inhibiteurs de refus (rouge) et d'admission (vert).])

*Scénario 1 : admission sérialisée, réservation de U1, refus de U2.*
#sim(
  ([M0], [-], [`I1 I2 L1`], [demander_U1, demander_U2], [Seules les demandes sont possibles.]),
  ([M1], [demander_U1], [`A1 I2 L1`], [reserver_U1, abandonner_U1], [`Attente_U1 ⊸ demander_U2` bloque U2 : plus de conflit sur la place.]),
  ([M2], [reserver_U1], [`C1 I2 O1`], [annuler_U1, demander_U2], [`Attente_U1` vide : `demander_U2` se débloque.]),
  ([M3], [demander_U2], [`C1 A2 O1`], [annuler_U1, refuser_U2, abandonner_U2], [`Libres` = 0 : le refus est possible.]),
  ([M4], [refuser_U2], [`C1 R2 O1`], [annuler_U1], [Après `annuler_U1` : blocage `X1 R2 L1`.]),
)

*Scénario 2 : U1 annule avant le refus de U2.*
#sim(
  ([M3], [demander_U2], [`C1 A2 O1`], [annuler_U1, refuser_U2, abandonner_U2], [U2 attend.]),
  ([M4], [annuler_U1], [`X1 A2 L1`], [reserver_U2, abandonner_U2], [Place libérée : `refuser_U2` se rebloque.]),
  ([M5], [reserver_U2], [`X1 C2 O1`], [annuler_U2], [U2 obtient la place.]),
)

*Interprétation.*
- *Correct :* 18 marquages, 26 arcs ; sauf, quasi-vivant, mêmes invariants. Les inhibiteurs d'admission garantissent `Attente_U1 + Attente_U2 ≤ 1` : plus de conflit entre les deux réservations.
- *Blocages :* les mêmes 3 marquages morts qu'en version 1 (puits inchangés). De plus U2 est bloqué artificiellement à l'entrée tant que U1 attend.
- *Variante fautive :* placer les 2 nouveaux inhibiteurs sur `reserver_Ui` (`Attente_U2 ⊸ reserver_U1` et l'inverse) bloque les deux utilisateurs dès `A1 A2 L1` : interblocage, 6 états seulement, refus morts. Une priorité doit donc être *asymétrique* (voir version 4).

== Version 3 : annulation d'une réservation confirmée et nouvelle demande après rejet

*Architecture.* On repart de la version 1 et on ajoute deux retours par utilisateur : `retour_refus_Ui` (`Refusee_Ui` vers `Attente_Ui`, nouvelle demande après rejet) et `reessayer_Ui` (`Annulee_Ui` vers `Attente_Ui`, nouvelle demande après annulation). `annuler_Ui` rend toujours la place. 10 places, 12 transitions, 2 arcs inhibiteurs.

#figure(image("figures/v3_reseau.png", width: 85%), caption: [Version 3 : transitions de retour `retour_refus_Ui` et `reessayer_Ui` (vert).])

*Scénario 1 : U2 rejeté, U1 annule, U2 redemande et obtient la place.*
#sim(
  ([M1], [reserver_U1], [`C1 A2 O1`], [annuler_U1, refuser_U2, abandonner_U2], [U1 confirmé.]),
  ([M2], [refuser_U2], [`C1 R2 O1`], [annuler_U1, retour_refus_U2], [Contrairement à V1, U2 peut redemander.]),
  ([M3], [annuler_U1], [`X1 R2 L1`], [reessayer_U1, retour_refus_U2], [U1 annule sa réservation confirmée : place libre.]),
  ([M4], [retour_refus_U2], [`X1 A2 L1`], [reessayer_U1, reserver_U2, abandonner_U2], [U2 revient en attente.]),
  ([M5], [reserver_U2], [`X1 C2 O1`], [reessayer_U1, annuler_U2], [U2 obtient la place libérée.]),
)

*Scénario 2 : retour au marquage initial.* `reserver_U1` (`C1 A2 O1`), `annuler_U1` (`X1 A2 L1`), `reessayer_U1` (`A1 A2 L1` = M0).

#figure(image("figures/v3_accessibilite.png", width: 78%), caption: [Graphe d'accessibilité de la version 3 : 14 marquages, 36 arcs, aucun blocage. Pointillés : retours (t = retour_refus, e = reessayer).])

*Interprétation.*
- *Correct :* aucun marquage mort, réseau vivant et réversible (M0 accessible depuis tout état). Les retours ne touchent pas à `Libres`/`Occupees` : invariants, sûreté et exclusion mutuelle conservés.
- *Limite :* avec un troisième utilisateur, si U1 annule pendant que U2 attend et que U3 arrive, `reserver_U2` et `reserver_U3` sont en conflit sans priorité : U3 peut passer devant U2.

== Version 4 : place libérée par U1, arbitrage entre U2 et U3

*Situation étudiée.* U1 a une réservation confirmée, U2 attend déjà, U3 vient de soumettre sa demande. Quand U1 annule, qui obtient la place ? Trois étapes successives.

=== V4a : 3 utilisateurs sans priorité
Extension de la version 3 à U1, U2, U3 : 14 places, 18 transitions, 3 arcs inhibiteurs de refus. Marquage initial `C1 A2 A3 O1`.

#figure(image("figures/v4a_reseau.png", width: 92%), caption: [V4a : `reserver_U2` et `reserver_U3` en conflit sur `Libres` (rouge) dès que U1 annule.])

#sim(
  ([M0], [-], [`C1 A2 A3 O1`], [annuler_U1, refuser_U2, abandonner_U2, refuser_U3, abandonner_U3], [U1 confirmé, U2 et U3 attendent.]),
  ([M1], [annuler_U1], [`X1 A2 A3 L1`], [reessayer_U1, reserver_U2, reserver_U3, abandonner_U2, abandonner_U3], [Place libre : conflit U2 / U3.]),
  ([M2], [reserver_U3], [`X1 A2 C3 O1`], [reessayer_U1, refuser_U2, abandonner_U2, annuler_U3], [*Problème de priorité :* U3, nouvel arrivant, passe devant U2.]),
)
53 marquages, 204 arcs ; sauf, vivant, réversible, sans blocage, mais *non équitable* : famine possible pour chaque utilisateur.

=== V4b : priorité statique par arcs inhibiteurs
On impose l'ordre U1 > U2 > U3 avec 3 inhibiteurs de priorité : `Attente_U1 ⊸ reserver_U2`, `Attente_U1 ⊸ reserver_U3`, `Attente_U2 ⊸ reserver_U3` (6 inhibiteurs au total).

#figure(image("figures/v4b_reseau.png", width: 92%), caption: [V4b : inhibiteurs de priorité (vert).])

#sim(
  ([M1], [annuler_U1], [`X1 A2 A3 L1`], [reessayer_U1, reserver_U2, abandonner_U2, abandonner_U3], [`Attente_U2 ⊸ reserver_U3` bloque U3.]),
  ([M2], [reserver_U2], [`X1 C2 A3 O1`], [reessayer_U1, annuler_U2, refuser_U3, abandonner_U3], [U2 passe avant U3 : cas demandé résolu.]),
)
*Problème restant :* depuis `X1 A2 A3 L1`, `reessayer_U1` donne `A1 A2 A3 L1` et les inhibiteurs depuis `Attente_U1` bloquent U2 et U3 : U1 annule puis repasse devant. La priorité dépend de l'identifiant, pas de l'ancienneté : famine possible pour U2 et U3 (53 marquages, 196 arcs, 0 blocage).

=== V4c (modèle final) : état Demande anti-famine
On sépare la soumission (`Demande_Ui`) de l'attente (`Attente_Ui`) par `rejoindre_Ui`. Les retours mènent à `Demande_Ui`. 3 inhibiteurs anti-dépassement : `rejoindre_U1` inhibée par `Attente_U2` et `Attente_U3`, `rejoindre_U2` par `Attente_U3`, `rejoindre_U3` libre. Total : 17 places, 21 transitions, 9 arcs inhibiteurs. Marquage initial `C1 A2 D3 O1`.

#figure(image("figures/v4c_reseau.png", width: 95%), caption: [V4c : places `Demande_Ui`, transitions `rejoindre_Ui` et inhibiteurs anti-dépassement (vert).])

*Scénario 1 : U1 annule, U2 servi avant U3.*
#sim(
  ([M0], [-], [`C1 A2 D3 O1`], [annuler_U1, refuser_U2, abandonner_U2, rejoindre_U3], [U3 vient de soumettre sa demande.]),
  ([M1], [rejoindre_U3], [`C1 A2 A3 O1`], [annuler_U1, refuser_U2, abandonner_U2, refuser_U3, abandonner_U3], [U3 rejoint l'attente.]),
  ([M2], [annuler_U1], [`X1 A2 A3 L1`], [reessayer_U1, reserver_U2, abandonner_U2, abandonner_U3], [U3 bloqué par `Attente_U2`.]),
  ([M3], [reserver_U2], [`X1 C2 A3 O1`], [reessayer_U1, annuler_U2, refuser_U3, abandonner_U3], [U2, déjà en attente, obtient la place.]),
)

*Scénario 2 : U1 annule et revient aussitôt.*
#sim(
  ([M3], [reessayer_U1], [`D1 A2 A3 L1`], [reserver_U2, abandonner_U2, abandonner_U3], [U1 reste dans `Demande_U1` : `rejoindre_U1` est inhibée.]),
  ([M4], [reserver_U2], [`D1 C2 A3 O1`], [annuler_U2, refuser_U3, abandonner_U3], [U2 servi malgré le retour de U1.]),
)

*Scénario 3 : U2 annule ensuite, U3 servi (attente bornée).*
#sim(
  ([M5], [annuler_U2], [`D1 X2 A3 L1`], [reessayer_U2, reserver_U3, abandonner_U3], [U1 toujours retenu par `Attente_U3`.]),
  ([M6], [reserver_U3], [`D1 X2 C3 O1`], [rejoindre_U1, reessayer_U2, annuler_U3], [U3 obtient la place ; `rejoindre_U1` se débloque.]),
)

*Interprétation : absence de famine.* Nombre maximal de réservations faites par d'autres pendant qu'un utilisateur attend :
#table(
  columns: 4, align: center,
  [Utilisateur en attente], [V4a], [V4b], [V4c],
  [U1], [illimité], [0], [0],
  [U2], [illimité], [illimité (par U1)], [1],
  [U3], [illimité], [illimité (par U1, U2)], [2],
)

= Graphe d'accessibilité du dernier réseau (V4c)

Le graphe est construit par parcours en largeur depuis `M0 = C1 A2 D3 O1` :
- *111 marquages* accessibles et *380 transitions*, sur 11 niveaux de profondeur (d = 0 à 10) ;
- une seule composante fortement connexe : aucun blocage, réseau *vivant* et *réversible* ;
- chaque place contient au plus 1 jeton (*sauf*) ; invariants `Libres + Occupees = 1`, `Occupees = Σ Confirmee_Ui`, `Demande_Ui + Attente_Ui + Confirmee_Ui + Refusee_Ui + Annulee_Ui = 1` : aucune double réservation, aucune violation de priorité.

#table(
  columns: 12, align: center, inset: 4pt,
  [d], [0], [1], [2], [3], [4], [5], [6], [7], [8], [9], [10],
  [États], [1], [4], [10], [15], [20], [17], [16], [11], [9], [5], [3],
)

#figure(image("figures/v4c_sous_graphe.png", width: 72%), caption: [Sous-graphe des scénarios simulés autour de M0 (vert : transitions clés, pointillés : retours).])

#page(flipped: true)[
#figure(image("figures/v4c_accessibilite.png", width: 100%), caption: [Graphe d'accessibilité complet de V4c : 111 marquages, 380 transitions, 0 blocage. r = reserver, f = refuser, b = abandonner, x = annuler, t = retour_refus, e = reessayer, j = rejoindre.])
]

= Conclusion générale : comparaison des versions

#table(
  columns: (auto, auto, auto, auto, auto, auto, auto, 1fr),
  align: (left, center, center, center, center, center, center, left),
  inset: 4pt,
  [Version], [P / T], [Inh.], [États], [Arcs], [Blocages], [Vivant / Rév.], [Priorité / limite],
  [Réseau 1], [7 / 4], [2], [7], [6], [2], [non], [entrée bloquée, pas de refus],
  [Réseau 2], [7 / 4], [0], [8], [10], [2], [non], [conflit non arbitré],
  [Réseau 3], [9 / 6], [0], [15], [20], [1], [non], [place rendue, pas de retour],
  [V1 (2 inh.)], [10 / 8], [2], [12], [18], [3], [non], [refus correct, puits],
  [V2 (4 inh.)], [12 / 10], [4], [18], [26], [3], [non], [sans conflit, entrée bloquée],
  [V3 (annul. + retour)], [10 / 12], [2], [14], [36], [0], [oui], [pas de priorité à 3 utilisateurs],
  [V4a], [14 / 18], [3], [53], [204], [0], [oui], [U3 peut passer devant U2, famine],
  [V4b], [14 / 18], [6], [53], [196], [0], [oui], [U2 > U3, famine par retour de U1],
  [V4c (final)], [17 / 21], [9], [111], [380], [0], [oui], [U2 > U3, attente bornée],
)

- *Exclusion mutuelle.* Dans toutes les versions, le jeton unique de `Libres` empêche la double réservation (invariant `Libres + Occupees = 1`).
- *Arcs inhibiteurs (V1, V2).* Les 2 inhibiteurs de V1 testent l'absence de place avant un refus. Les 2 inhibiteurs d'admission de V2 suppriment le conflit mais bloquent l'entrée sans supprimer les états morts ; placés symétriquement sur `reserver`, ils créent un interblocage.
- *Blocages (V3).* Les retours après refus ou annulation suppriment tous les puits : 0 blocage, réseau vivant et réversible.
- *Priorité (V4).* Sans priorité, U3 peut prendre la place de U2. Une priorité fixe sert U2 avant U3 mais laisse U1 doubler en revenant. L'état `Demande_Ui` de V4c empêche ce dépassement : l'attente est bornée, avec sûreté, vivacité et réversibilité conservées.
- *Choix final : V4c.* Seule limite : l'ordre de priorité est fixe ; une vraie file FIFO demanderait un réseau de Petri coloré.
