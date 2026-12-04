#set document(title: "Chapitre 3 — Logique de Hoare : spécification et vérification de programmes", author: "")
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

= Chapitre 3 — Logique de Hoare : spécification et vérification de programmes

== Introduction
En génie logiciel, le développement d’un programme ne consiste pas uniquement à écrire du code qui semble fonctionner. Il faut également s’assurer que le programme respecte les exigences qui lui sont imposées.

== Système de réservation de places pour un événement.

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Le problème : système de réservation de places. Événement : 10 places au total. Un utilisateur fait une demande de réservation. Ce que doit faire le système : 1. Vérifier qu'une place est disponible. 2. Attribuer une place à l'utilisateur si possible. 3. Diminuer le nombre de places disponibles. 4. Confirmer la réservation. 5. Rejeter la demande si aucune place n'est disponible. Organigramme : demande de réservation → une place disponible ? Oui → attribuer la place + diminuer le compteur + confirmer. Non → rejeter la demande.
]

#figure(image("figures/chapitre-03-page-03.png"), caption: [Support original — chapitre 3, diapositive 3])

== Système de réservation de places pour un événement

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  La diapositive reprend le système de réservation et ajoute quatre erreurs possibles : 1. Le nombre de places devient négatif : places disponibles = -1. 2. Le système confirme une réservation alors qu'il n'y a plus de place. 3. Le compteur n'est pas correctement mis à jour : il affiche 10 places disponibles alors qu'une place a été prise. 4. Une réservation est confirmée sans que la place ait réellement été attribuée.
]

#figure(image("figures/chapitre-03-page-04.png"), caption: [Support original — chapitre 3, diapositive 4])

La question fondamentale est donc la suivante :
Comment démontrer que le programme respecte les règles de réservation, et pas seulement vérifier qu’il fonctionne pour quelques exemples ?

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Comment Hoare aide à spécifier et à garantir la correction ? La logique de Hoare permet de décrire, pour chaque étape, ce qui doit être vrai avant et après l'exécution d'une action. Exemple de spécification avec Hoare : 1. Vérification de la disponibilité : {places \>= 0} if places \> 0 then ... {places \>= 0}. 2. Attribution de la place : {places \> 0 ∧ user ∉ reservations} attribuer\_place(user) {user ∈ reservations}. 3. Mise à jour du compteur : {places \> 0} places := places - 1 {places \>= 0}. 4. Confirmation : {user ∈ reservations ∧ places \>= 0} confirmer() {reservation\_confirmée(user)}. 5. Rejet si aucune place : {places = 0} rejeter() {aucune réservation confirmée}. Que garantit Hoare ? Le nombre de places ne devient jamais négatif ; une réservation n'est confirmée que si une place a réellement été attribuée ; le compteur est correctement mis à jour ; les branches succès/échec sont séparées et vérifiées. En résumé : passer d'un programme qui « semble correct » à une spécification formelle prouvant le respect des règles, même dans les situations particulières.
]

#block(fill: rgb("#fff4e5"), inset: 10pt, radius: 4pt, width: 100%)[
  *Note :* Il s'agit des contrats schématiques affichés dans l'infographie. Leur preuve exige aussi de préciser les effets des opérations comme attribuer\_place et confirmer.
]

#figure(image("figures/chapitre-03-page-06.png"), caption: [Support original — chapitre 3, diapositive 6])

== Définition de la logique de hoare
- La logique de Hoare est une méthode de raisonnement formel permettant de spécifier et de vérifier la correction d’un programme. Elle permet de raisonner sur les effets des instructions à partir de propriétés exprimées sous forme logique.
- Elle repose sur trois éléments :
- une précondition : ce qui doit être vrai avant l’exécution ;
- une instruction ou un programme : ce qui est exécuté ;
- une postcondition : ce qui doit être vrai après l’exécution.
- Ces trois éléments forment un triplet de Hoare.

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Le triplet de Hoare : une façon de spécifier et de garantir la correction d'un programme. Un triplet {P} C {Q} exprime que, si la précondition P est vraie avant l'exécution du code C, alors la postcondition Q sera vraie après son exécution. Exemple : réservation de places. Le système dispose de 10 places ; un utilisateur effectue une réservation. Précondition P : 0 \<= nbPlaces \<= 10 ; utilisateur valide ; aucune réservation en cours pour cet utilisateur. Code C : if nbPlaces \> 0 then attribuerPlace(); nbPlaces := nbPlaces - 1; confirmer(); else rejeter(); end if Postcondition Q : 0 \<= nbPlaces \<= 10. Si la réservation est confirmée : nbPlaces = nbPlaces\_0 - 1 et une place est attribuée à l'utilisateur. Sinon : nbPlaces = nbPlaces\_0 et aucune place n'est attribuée. Pourquoi cela aide ? Raisonner sur la correction sans exécuter le programme ; vérifier que les propriétés importantes sont conservées ; détecter les erreurs possibles ; prouver le respect des règles de réservation. Erreurs possibles sans spécification correcte : nombre de places négatif ; confirmation sans place disponible ; compteur mal mis à jour ; réservation confirmée sans attribution. Le triplet relie une précondition (ce que l'on suppose avant), un programme (le code à vérifier) et une postcondition (ce que l'on garantit après).
]

#block(fill: rgb("#fff4e5"), inset: 10pt, radius: 4pt, width: 100%)[
  *Note :* La lecture « après l'exécution » doit être précisée : en correction partielle, Q est garanti si l'exécution termine normalement. La terminaison demande une preuve supplémentaire.
]

#figure(image("figures/chapitre-03-page-08.png"), caption: [Support original — chapitre 3, diapositive 8])

== Le programme et son état
- Pour raisonner formellement sur un programme, il faut préciser les variables qui décrivent son état.
- Un état peut être représenté par une affectation de valeurs à ces variables,
- L'état décrit donc les valeurs des variables à un instant donné de l'exécution.
- Une instruction transforme généralement un état en un autre état.
- Par exemple : x := x +
- À partir de l'état x=3, l'exécution produit l'état x=5.

== Les assertions
10,,

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Les assertions peuvent utiliser : 1. Les comparaisons =, ≠, \<, ≤, \>, ≥. Exemples : nbPlaces = 0 ; nbPlaces ≠ 10 ; nbPlaces \< 5 ; nbPlaces ≤ 10 ; nbPlaces \> 0 ; nbPlaces ≥ 0. 2. Les connecteurs logiques ∧, ∨, ¬, qui combinent ou inversent des propositions. Exemples : nbPlaces \> 0 ∧ utilisateurValide ; nbPlaces = 0 ∨ nbPlaces \< 0 ; ¬(nbPlaces = 0). 3. L'implication logique ⇒, qui exprime qu'une condition en entraîne une autre. Exemples affichés : nbPlaces \> 0 ⇒ réservationPossible ; (nbPlaces = 0 ∧ réservationConfirmée) ⇒ rejetDemande. 4. Les quantificateurs : ∀, « pour tout » ; ∃, « il existe ». Exemples universels : ∀u ∈ utilisateurs, u.valide = vrai ; ∀p ∈ places, 0 ≤ p ≤ 10. Exemples existentiels : ∃u ∈ utilisateurs, u.reservationActive = vrai ; ∃p ∈ places, p.disponible = vrai. En résumé : les assertions combinent comparaisons, connecteurs, implication et éventuellement quantificateurs pour exprimer précisément les conditions et propriétés à vérifier.
]

#block(fill: rgb("#fff4e5"), inset: 10pt, radius: 4pt, width: 100%)[
  *Note :* Ces exemples sont reproduits comme illustrations syntaxiques du support ; ils ne constituent pas à eux seuls une spécification complète et cohérente du système.
]

#figure(image("figures/chapitre-03-page-10.png"), caption: [Support original — chapitre 3, diapositive 10])

== Logique propositionnelle et prédicats
11,,

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Connecteurs logiques : combiner des propositions pour former de nouvelles assertions. Négation : ¬P, négation de P. Exemple : x ≤ 0 si P est x \> 0. Conjonction : P ∧ Q, P et Q. Exemple : x \> 0 ∧ y \> 0. Disjonction : P ∨ Q, P ou Q. Exemple : x = 0 ∨ x = 1. Implication : P ⇒ Q, si P alors Q. Exemple : x \> 1 ⇒ x \> 0. Équivalence : P ⇔ Q ; P et Q ont la même valeur logique. À retenir : construire des assertions plus complexes à partir de propositions simples ; exprimer des conditions, relations et règles dans les spécifications ; utiliser ces connecteurs dans les préconditions, postconditions et invariants.
]

#figure(image("figures/chapitre-03-page-11.png"), caption: [Support original — chapitre 3, diapositive 11])

== Prédicats et variables
- Un prédicat est une expression logique dont la valeur de vérité dépend des valeurs des variables.
- Les préconditions et postconditions sont généralement des prédicats sur l'état du programme. 12,,

== Les règles fondamentales de la logique de hoare
- Règle de l’affectation: La règle de l’affectation permet de déterminer la condition qui doit être vraie avant l’exécution pour obtenir le résultat souhaité après l’exécution.
- Exemple :
- On considère l’instruction x:=x+2 et on souhaite obtenir x=10 à la fin.
- Avant l’exécution : x=8.
- Instruction exécutée : x:=x+2
- Après l’exécution : x=10
- On obtient le triplet de Hoare : 13,,

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Triplet affiché : {x = 8} x := x + 2 {x = 10}.
]

#figure(image("figures/chapitre-03-page-13.png"), caption: [Support original — chapitre 3, diapositive 13])

- La règle de la séquence permet de vérifier un programme composé de plusieurs instructions exécutées l’une après l’autre. Le résultat de la première instruction devient le point de départ de la deuxième.
- Exemple :
- On considère le programme : x := x + 1; y := x \* 2; 14,,

- On suppose initialement que x=2. Première instruction (C1) : x:=x+1, donc x=3. Deuxième instruction (C2): y:=x\*2, donc y=6.
- On obtient le triplet de Hoare : 15,,

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Triplet affiché : {x = 2} C1 ; C2 {x = 3 ∧ y = 6}, avec C1 : x := x + 1 et C2 : y := x \* 2.
]

#figure(image("figures/chapitre-03-page-15.png"), caption: [Support original — chapitre 3, diapositive 15])

- La règle de la condition permet de vérifier un programme qui contient un choix entre deux branches. Il faut vérifier que chaque branche garantit le résultat souhaité.
- Exemple : On considère le programme :
- si x \>= 0 alors
- y := x
- sinon
- y := -x
- On veut garantir que y \>=0.
- Première branche : si x \>= 0, alors y:=x, donc y\>0.
- Deuxième branche : si x\<0, alors y:=-x, donc y\>0. 16,,

#block(fill: rgb("#fff4e5"), inset: 10pt, radius: 4pt, width: 100%)[
  *Note :* Le support écrit « donc y \> 0 » dans la première branche. Si x = 0, y = 0 ; la conclusion correcte est y \>= 0. Le résultat global annoncé aux pages 16–17 est bien y \>= 0.
]

Les deux branches garantissent que y \>= 0. On obtient donc : 17,,

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Triplet affiché : {true} C {y ≥ 0}, où C est la conditionnelle calculant y := x si x ≥ 0, sinon y := -x.
]

#figure(image("figures/chapitre-03-page-17.png"), caption: [Support original — chapitre 3, diapositive 17])

- La règle de conséquence permet d’adapter une preuve existante en imposant une condition initiale plus stricte ou en acceptant un résultat final moins exigeant.
- Exemple : On considère l’instruction : x:=x+1
- On sait que :
- Or, si x=6, alors x \>= 0. On peut donc remplacer la postcondition x=6 par une condition moins stricte, x \>= 0. 18,,

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Triplet connu affiché : {x = 5} x := x + 1 {x = 6}.
]

#figure(image("figures/chapitre-03-page-18.png"), caption: [Support original — chapitre 3, diapositive 18])

On obtient : 19,,

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Triplet obtenu : {x = 5} x := x + 1 {x ≥ 0}.
]

#figure(image("figures/chapitre-03-page-19.png"), caption: [Support original — chapitre 3, diapositive 19])

== Précondition la plus faible
La précondition la plus faible permet de déterminer la condition minimale qui doit être vraie avant l’exécution d’un programme pour garantir le résultat souhaité après son exécution.
La précondition la plus faible d’un programme C, pour une postcondition Q, est notée : 20,,

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Notation affichée : wp(C, Q).
]

#figure(image("figures/chapitre-03-page-20.png"), caption: [Support original — chapitre 3, diapositive 20])

Elle représente la condition la moins restrictive qui garantit que, si le programme termine, le résultat obtenu satisfait la postcondition Q.
On parle de précondition la plus faible parce qu’elle impose le moins de contraintes possible. Toute autre précondition suffisante pour garantir Q doit impliquer cette précondition.
Exemple: Considérons le programme : x := x +
On souhaite obtenir après l’exécution : 21,,

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Postcondition de l'exemple : Q : x \> 7, pour le programme x := x + 3.
]

#block(fill: rgb("#fff4e5"), inset: 10pt, radius: 4pt, width: 100%)[
  *Note :* Cette page décrit une garantie « si le programme termine », donc une lecture de correction partielle. Dans une convention fréquente, wlp désigne la plus faible précondition libérale (correction partielle) et wp inclut la terminaison. Les exemples d'affectations et de compositions sans boucle du support ne posent pas ce problème de terminaison.
]

#figure(image("figures/chapitre-03-page-21.png"), caption: [Support original — chapitre 3, diapositive 21])

- Pour trouver la précondition la plus faible, on remplace x par x+3 dans la postcondition :
- On obtient :
- Donc : 22,,

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  wp(x := x + 3, x \> 7) On obtient : x + 3 \> 7. Donc : wp(x := x + 3, x \> 7) = x \> 4.
]

#figure(image("figures/chapitre-03-page-22.png"), caption: [Support original — chapitre 3, diapositive 22])

La précondition la plus faible se calcule selon la structure du programme.
Affectation : on remplace la variable modifiée par son expression dans la postcondition. \*Séquence : on calcule d’abord la précondition de la deuxième instruction, puis celle de la première. 23,,

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Affectation : wp(x := E, Q) = Q\[E/x\]. Séquence : wp(C1 ; C2, Q) = wp(C1, wp(C2, Q)).
]

#figure(image("figures/chapitre-03-page-23.png"), caption: [Support original — chapitre 3, diapositive 23])

Condition : on vérifie les deux branches en tenant compte de la condition qui déclenche chacune d’elles. 24,,

#block(fill: luma(245), inset: 10pt, radius: 4pt, width: 100%)[
  Conditionnelle : wp(if B then C1 else C2, Q) = (B ⇒ wp(C1, Q)) ∧ (¬B ⇒ wp(C2, Q)).
]

#figure(image("figures/chapitre-03-page-24.png"), caption: [Support original — chapitre 3, diapositive 24])

== Les notions essentielles sont les suivantes :
Notion Rôle Assertion Exprimer une propriété logique de l'état du programme. Précondition Définir les conditions initiales nécessaires. Postcondition Décrire le résultat attendu. Triplet de Hoare Relier une précondition, un programme et une postcondition. Règle d'affectation Déterminer les conditions nécessaires avant une affectation. Règle de séquence Composer les preuves de plusieurs instructions. Règle de condition Vérifier les différentes branches d'une structure conditionnelle. Règle de conséquence Renforcer une précondition ou affaiblir une postcondition. Précondition la plus faible Calculer la condition minimale suffisante pour obtenir un résultat. Invariant de boucle Démontrer une propriété préservée au cours des itérations. Variante de boucle Justifier la terminaison. Correction partielle Garantir le résultat si le programme termine normalement. Correction totale Garantir le résultat et la terminaison. 25,,

Merci ☺ 26,,

Merci ☺ 27,,

Merci ☺ 28,,

Merci ☺ 29,,

