#set document(title: "Fiche de révision — Méthodes formelles", author: "")
#set text(lang: "fr", size: 10.5pt, font: "New Computer Modern")
#set page(paper: "a4", margin: (x: 2cm, y: 2cm), numbering: "1")
#set par(justify: true, leading: 0.65em)
#set heading(numbering: "1.")
#set image(width: 100%)
#show raw.where(block: true): set text(font: "New Computer Modern", size: 10pt)
#show raw.where(block: false): set text(font: "DejaVu Sans Mono", size: 0.85em)
#show figure.caption: set text(size: 9pt)

= Fiche de révision --- Méthodes formelles pour GL
<fiche-de-révision-méthodes-formelles-pour-gl>
== Les distinctions essentielles
<les-distinctions-essentielles>
- Test : observer le résultat d'un scénario.
- Vérification : contrôler la conformité à la spécification.
- Validation : contrôler l'adéquation au besoin réel.
- Modèle : abstraction utile à la propriété étudiée.
- Sûreté : rien de mauvais n'arrive.
- Vivacité : quelque chose d'attendu finit par arriver.
- Invariant : propriété vraie dans tous les états atteignables
  concernés.
- Équité : éviter la négligence indéfinie d'un processus ou d'une action
  éligible.

== Quel outil pour quel problème ?
<quel-outil-pour-quel-problème>
#figure(
  align(center)[#table(
    columns: 2,
    align: (auto,auto,),
    table.header([Problème], [Famille / technique],),
    table.hline(),
    [Préconditions/postconditions d'un programme], [Hoare],
    [États et transitions], [Automates / systèmes de transitions],
    [Communication entre composants], [Automates communicants],
    [Concurrence et ressources], [Petri],
    [Composition de comportements], [Algèbres de processus],
    [Évolution et propriétés de traces/chemins], [LTL / CTL],
    [Vérification automatique d'un modèle], [Model checking],
    [Données et invariants], [Types abstraits / Z],
    [Probabilités], [Markov / modèles probabilistes],
  )]
  , kind: table
  )

== Hoare : les formules
<hoare-les-formules>
{P} C {Q} : si P et si C termine normalement, alors Q.\
Correction totale = correction partielle + terminaison.\

Affectation : {Q\[E/x\]} x := E {Q}\
Séquence : {P} C1 {R}, {R} C2 {Q} ⇒ {P} C1 ; C2 {Q}\
Condition : prouver C1 sous P ∧ B et C2 sous P ∧ ¬B.\
Conséquence : renforcer P, affaiblir Q.\

wp(x := E,Q) = Q\[E/x\]\
wp(C1 ; C2,Q) = wp(C1,wp(C2,Q))\
wp(if B then C1 else C2,Q)\
= (B ⇒ wp(C1,Q)) ∧ (¬B ⇒ wp(C2,Q))\

Calculer à rebours : `x:=x+3` et `Q : x>7` donnent `x+3>7`, donc `x>4`.
Préciser la convention de terminaison de `wp` \; le support donne une
lecture partielle à la page 21.

== Automates et transitions
<automates-et-transitions>
A = (Q,Σ,δ,q0,F)\
Déterministe : au plus une transition par état/symbole.\
Déterministe complet : δ : Q × Σ → Q.\
Non-déterministe ne signifie pas probabiliste.\

STE : A = ⟨S,S0,E,R⟩ ; R inclus dans S × E × S.\
*ST : T = (S,→,S0).*\
Trace : suite de transitions autorisées.\
Accessibilité : s0 →\* s, y compris zéro transition.\
État interdit D : D ∉ Reach(S0).\

== Exemple de réservation
<exemple-de-réservation>
EnAttente --\[placesDisponibles \> 0\]--\> Confirmee\
EnAttente --\[placesDisponibles = 0\]--\> Rejetee\
0 ≤ placesDisponibles ≤ capacite\
placesDisponibles + reservationsConfirmees = capacite\

Adapter la conservation si le modèle inclut des annulations, places
bloquées ou réservations temporaires. Un système bloqué peut respecter
une propriété de sûreté sans respecter une propriété de vivacité.

== Trois pièges du support
<trois-pièges-du-support>
+ Retrait bancaire : utiliser `m ≤ s` \; la page 32 du chapitre 1
  inverse ce signe.
+ Valeur absolue : si `x=0`, alors `y=0` \; la garantie est `y≥0`.
+ Une trace est valide relativement au modèle choisi, pas dans tous les
  modèles possibles.
