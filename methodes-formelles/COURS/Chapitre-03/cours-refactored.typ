#set document(
  title: "Chapitre 3 — Logique de Hoare : spécification et vérification de programmes (Version structurée)",
  author: "Méthodes formelles pour le génie logiciel — USTHB",
)
#set text(lang: "fr", size: 10.5pt, font: "New Computer Modern")
#set page(
  paper: "a4",
  margin: (x: 2cm, y: 2cm),
  numbering: "1 / 1",
  header: context {
    if counter(page).get().first() > 1 [
      #set text(size: 8.5pt, fill: luma(110), font: "Fira Sans")
      Chapitre 3 — Logique de Hoare
      #h(1fr)
      USTHB · 5e année GL
      #v(-0.4em)
      #line(length: 100%, stroke: 0.4pt + luma(210))
    ]
  },
)
#set par(
  justify: true,
  leading: 0.68em,
  spacing: 1em,
  justification-limits: (
    tracking: (min: -0.012em, max: 0.012em),
    spacing: (min: 75%, max: 120%),
  ),
)
#set heading(numbering: (..nums) => {
  let n = nums.pos()
  if n.len() > 1 { numbering("1.1", ..n.slice(1)) }
})

#show heading.where(level: 1): it => {
  set text(font: "Fira Sans", size: 1.55em, weight: "bold", fill: rgb("#14365d"))
  v(0.2em)
  it
  v(0.3em)
  line(length: 100%, stroke: 1pt + rgb("#14365d"))
  v(0.5em)
}

#show heading.where(level: 2): it => {
  set text(font: "Fira Sans", size: 1.15em, weight: "bold", fill: rgb("#1a4a7a"))
  v(0.6em)
  block(above: 0.7em, below: 0.4em)[#it]
}

#show heading.where(level: 3): it => {
  set text(font: "Fira Sans", size: 1.02em, weight: "bold", fill: rgb("#2c5f8a"))
  block(above: 0.5em, below: 0.3em)[#it]
}

#set list(indent: 1em, body-indent: 0.5em, spacing: 0.6em)
#set enum(indent: 1em, body-indent: 0.5em, spacing: 0.6em)
#show figure.caption: set text(size: 8.8pt, fill: luma(85), font: "Fira Sans")

// --- Helpers de mise en forme ---
#let callout(title, accent, bg, body) = block(
  fill: bg,
  stroke: (left: 3pt + accent),
  inset: (x: 11pt, y: 9pt),
  radius: (right: 4pt),
  width: 100%,
  breakable: false,
)[
  #text(font: "Fira Sans", weight: "bold", size: 9.5pt, fill: accent)[#title]
  #v(0.25em)
  #body
]

#let definition(title, body) = callout(title, rgb("#1a4a7a"), rgb("#f0f5fa"), body)
#let formal(title, body) = callout(title, rgb("#4b2e83"), rgb("#f5f2fa"), body)
#let example-box(title, body) = callout(title, rgb("#1f6f4a"), rgb("#eff8f3"), body)
#let pitfall(title, body) = callout(title, rgb("#b45309"), rgb("#fff7ed"), body)

// Règle d'inférence de Hoare (barre horizontale exacte sans réduction de police)
#let hoare-rule(name, premise, conclusion) = block(breakable: false)[
  #grid(
    columns: (auto, 1fr),
    column-gutter: 12pt,
    align: (left + horizon, center + horizon),
    text(font: "Fira Sans", weight: "bold", size: 8.8pt, fill: rgb("#4b2e83"))[\[#name\]],
    table(
      columns: 1,
      stroke: (_, y) => if y == 0 { (bottom: 0.75pt + rgb("#4b2e83")) } else { none },
      inset: (x: 8pt, y: 4pt),
      align: center,
      [#premise],
      [#conclusion],
    ),
  )
]

// --- Helpers vectoriels pour schémas formels ---
#let arrow-h(x1, x2, y, color: luma(60), stroke-w: 1.1pt) = {
  let dir = if x2 >= x1 { 1 } else { -1 }
  place(top + left, line(start: (x1, y), end: (x2 - dir * 5pt, y), stroke: stroke-w + color))
  place(
    top + left,
    polygon(
      fill: color,
      (x2, y),
      (x2 - dir * 6pt, y - 3pt),
      (x2 - dir * 6pt, y + 3pt),
    ),
  )
}

#let arrow-v(x, y1, y2, color: luma(60), stroke-w: 1.1pt) = {
  let dir = if y2 >= y1 { 1 } else { -1 }
  place(top + left, line(start: (x, y1), end: (x, y2 - dir * 5pt), stroke: stroke-w + color))
  place(
    top + left,
    polygon(
      fill: color,
      (x, y2),
      (x - 3pt, y2 - dir * 6pt),
      (x + 3pt, y2 - dir * 6pt),
    ),
  )
}

#let diagram-node(x, y, w, h, title, subtitle: none, fill-col: rgb("#f0f5fa"), stroke-col: rgb("#1a4a7a")) = {
  place(
    top + left,
    dx: x,
    dy: y,
    rect(
      width: w,
      height: h,
      radius: 5pt,
      fill: fill-col,
      stroke: 1pt + stroke-col,
      inset: 5pt,
    )[
      #align(center + horizon)[
        #text(font: "Fira Sans", weight: "bold", size: 8.8pt, fill: stroke-col)[#title]
        #if subtitle != none [
          #linebreak()
          #text(size: 7.8pt, fill: luma(70))[#subtitle]
        ]
      ]
    ],
  )
}

= Chapitre 3 — Logique de Hoare : spécification et vérification de programmes

#text(font: "Fira Sans", size: 9.5pt, fill: luma(90))[
  Support synthétique & formel · Méthodes formelles pour le génie logiciel (USTHB · 5e année GL)
]

== Motivation : prouver le respect des règles métier

En génie logiciel, écrire un programme qui « semble fonctionner » sur quelques essais ne garantit pas qu'il respecte ses exigences pour *toutes* les exécutions possibles. La logique de Hoare permet de démontrer mathématiquement qu'un code impératif préserve ses règles métier.

#example-box("Fil rouge : système de réservation de places (capacité 10)")[
  Un événement dispose initialement de `nbPlaces = 10`. Lorsqu'un utilisateur demande une réservation, le système doit :
  1. vérifier qu'une place est disponible (`nbPlaces > 0`) ;
  2. attribuer une place, décrémenter le compteur et confirmer la réservation ;
  3. rejeter la demande si `nbPlaces = 0`.
]

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 106pt)[
    #diagram-node(0pt, 30pt, 102pt, 46pt, "Demande", subtitle: [`nbPlaces >= 0`])
    #arrow-h(102pt, 134pt, 53pt)
    #diagram-node(134pt, 30pt, 106pt, 46pt, [`nbPlaces > 0` ?], subtitle: "Garde", fill-col: rgb("#fff7ed"), stroke-col: rgb("#b45309"))

    // Branche Oui
    #arrow-h(240pt, 290pt, 36pt, color: rgb("#1f6f4a"))
    #place(top + left, dx: 248pt, dy: 21pt, text(font: "Fira Sans", size: 7.8pt, weight: "bold", fill: rgb("#1f6f4a"))[Oui])
    #diagram-node(290pt, 8pt, 200pt, 44pt, "Attribuer + Décrémenter + Confirmer", subtitle: [`nbPlaces := nbPlaces - 1` (garantit `>= 0`)], fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))

    // Branche Non
    #arrow-h(240pt, 290pt, 74pt, color: rgb("#991b1b"))
    #place(top + left, dx: 248pt, dy: 76pt, text(font: "Fira Sans", size: 7.8pt, weight: "bold", fill: rgb("#991b1b"))[Non])
    #diagram-node(290pt, 60pt, 200pt, 40pt, "Rejeter la demande", subtitle: [`nbPlaces = 0`, aucune confirmation], fill-col: rgb("#fef2f2"), stroke-col: rgb("#991b1b"))
  ],
  caption: [Flux décisionnel du système de réservation et séparation des branches succès/échec.],
)

Sans spécification et vérification formelles, quatre classes de défauts peuvent apparaître :
- compteur négatif (`nbPlaces = -1`) ;
- confirmation émise alors qu'il n'y a plus de place ;
- compteur non mis à jour (`nbPlaces = 10` après attribution) ;
- confirmation enregistrée sans attribution réelle de place.

== État d'un programme, assertions et prédicats

Pour raisonner sur un programme impératif, on modélise son *état* par l'ensemble des valeurs associées à ses variables à un instant donné. Chaque instruction agit comme un transformateur d'état : par exemple, à partir de l'état $x = 3$, l'instruction `x := x + 2` produit l'état $x = 5$.

#definition("Assertion et prédicat sur l'état")[
  Un *prédicat* (ou *assertion*) est une expression logique dont la valeur de vérité dépend des variables du programme. On les construit à partir de :
  - *comparaisons* : $=$, $!=$, $<$, $<=$, $>$, $>=$ (ex. `nbPlaces >= 0`, `nbPlaces <= 10`) ;
  - *connecteurs logiques* : négation $not P$, conjonction $P and Q$, disjonction $P or Q$, implication $P arrow.r.double Q$, équivalence $P arrow.l.r.double Q$ ;
  - *quantificateurs* : universel $forall$ (« pour tout ») et existentiel $exists$ (« il existe »), par exemple $forall p in "places", thick 0 <= p <= 10$.
]

#pitfall("Précision sur les illustrations syntaxiques du support")[
  - Dans le support original (diapositive 10), la formule $(mono("nbPlaces") = 0 and mono("reservationConfirmee")) arrow.r.double mono("rejetDemande")$ illustre la syntaxe des connecteurs logiques, mais ne constitue pas une spécification complète et cohérente : une spécification correcte interdit dès le départ toute confirmation lorsque `nbPlaces = 0`.
  - Dans `cours.typ` (extraction automatique), l'exemple de la diapositive 9 et celui de la diapositive 21 ont été tronqués en `x := x +` ; les expressions complètes du support sont respectivement `x := x + 2` et `x := x + 3`.
]

== Le triplet de Hoare : correction partielle et totale

#formal("Triplet de Hoare")[
  Un *triplet de Hoare* relie une *précondition* $P$, une instruction ou un programme $C$, et une *postcondition* $Q$ :
  $ {P} quad C quad {Q} $
  - *Correction partielle* (${P} thick C thick {Q}$) : si $P$ est vrai dans l'état initial et *si l'exécution de $C$ termine normalement*, alors $Q$ est vrai dans l'état final.
  - *Correction totale* ($[P] thick C thick [Q]$) : en plus de la correction partielle, l'exécution de $C$ *termine toujours* depuis tout état satisfaisant $P$.
]

#example-box("Contrat complet du système de réservation")[
  En notant $"nbPlaces"_0$ la valeur initiale du compteur :
  $ P &equiv 0 <= "nbPlaces" <= 10 and "utilisateurValide" and "user" in.not "reservations" \
    C &equiv bold("if") thick "nbPlaces" > 0 thick bold("then") thick ("attribuerPlace"(); thick "nbPlaces" := "nbPlaces" - 1; thick "confirmer"()) thick bold("else") thick "rejeter"() \
    Q &equiv 0 <= "nbPlaces" <= 10 and ("confirmee" arrow.r.double "nbPlaces" = "nbPlaces"_0 - 1) and (not "confirmee" arrow.r.double "nbPlaces" = "nbPlaces"_0) $
  *Remarque :* les triplets schématiques par étape (diapositive 6) supposent également de formaliser les contrats des sous-opérations `attribuerPlace`, `confirmer` et `rejeter`.
]

#figure(
  image(
    "figures/hoare-logique-boucle.png",
    width: 100%,
    alt: "Schéma synthétique de la logique de Hoare : transformation d'état par triplet {P} C {Q}, calcul rétrograde de la précondition la plus faible wp sur une séquence, et cycle de l'invariant et de la variante d'une boucle while.",
  ),
  caption: [Vue d'ensemble : contrat par triplet ${P} thick C thick {Q}$, propagation rétrograde `wp` et preuve de boucle par invariant et variante.],
)

== Règles d'inférence fondamentales de la logique de Hoare

Une preuve en logique de Hoare s'appuie sur des règles syntaxiques correspondant à chaque construction du langage impératif.

=== 1. Règle de l'affectation (axiome)

#hoare-rule(
  "Affectation",
  $ $,
  ${Q[E / x]} quad x := E quad {Q}$,
)

Pour garantir $Q$ après l'affectation $x := E$, il faut et il suffit que $Q$ dans lequel toute occurrence libre de $x$ est remplacée par $E$ (noté $Q[E/x]$) soit vrai *avant* l'exécution.

#example-box("Exemple : affectation simple")[
  On souhaite obtenir $Q equiv (x = 10)$ après `x := x + 2`. Par substitution :
  $ (x = 10)[x + 2 / x] quad equiv quad (x + 2 = 10) quad equiv quad (x = 8) $
  D'où le triplet valide : ${x = 8} quad x := x + 2 quad {x = 10}$.
]

=== 2. Règle de la séquence

#hoare-rule(
  "Séquence",
  ${P} quad C_1 quad {R} #h(24pt) {R} quad C_2 quad {Q}$,
  ${P} quad C_1 ; C_2 quad {Q}$,
)

Pour composer deux instructions $C_1 ; C_2$, il faut exhiber une assertion intermédiaire $R$ (postcondition de $C_1$ et précondition de $C_2$).

#example-box("Exemple : séquence de deux affectations")[
  Soit $C_1 : x := x + 1$ et $C_2 : y := x * 2$, avec l'état initial $P equiv (x = 2)$.
  1. ${x = 2} quad x := x + 1 quad {x = 3}$ (car $(x = 3)[x+1/x] equiv x = 2$).
  2. ${x = 3} quad y := x * 2 quad {x = 3 and y = 6}$ (car $(x = 3 and y = 6)[2x/y] equiv x = 3 and 2x = 6 arrow.l.r.double x = 3$).
  Par la règle de séquence : ${x = 2} quad C_1 ; C_2 quad {x = 3 and y = 6}$.
]

=== 3. Règle de la conditionnelle (`if-then-else`)

#hoare-rule(
  "Condition",
  ${P and B} quad C_1 quad {Q} #h(24pt) {P and not B} quad C_2 quad {Q}$,
  ${P} quad bold("if") thick B thick bold("then") thick C_1 thick bold("else") thick C_2 quad {Q}$,
)

Chaque branche doit établir la même postcondition $Q$ en exploitant l'information supplémentaire apportée par la garde ($B$ dans la branche `then`, $not B$ dans la branche `else`).

#example-box("Exemple : valeur absolue")[
  Soit le programme $C equiv bold("if") thick x >= 0 thick bold("then") thick y := x thick bold("else") thick y := -x$, avec $P equiv "true"$ et $Q equiv (y >= 0)$ :
  - *Branche `then`* ($x >= 0$) : $(y >= 0)[x/y] equiv (x >= 0)$, donc ${"true" and x >= 0} thick y := x thick {y >= 0}$ est valide.
  - *Branche `else`* ($x < 0$) : $(y >= 0)[-x/y] equiv (-x >= 0) equiv (x <= 0)$ ; comme $x < 0 arrow.r.double x <= 0$, ${"true" and x < 0} thick y := -x thick {y >= 0}$ est valide.
  On conclut : ${"true"} quad C quad {y >= 0}$.
]

#pitfall("Coquille corrigée (diapositive 16)")[
  Le support original indique pour la première branche : *« si $x >= 0$, alors $y := x$, donc $y > 0$ »*. C'est inexact lorsque $x = 0$ (on obtient $y = 0$, qui ne vérifie pas $y > 0$). La conclusion exacte de la branche est bien $y >= 0$, ce qui correspond au triplet global ${"true"} thick C thick {y >= 0}$ de la diapositive 17.
]

=== 4. Règle de conséquence

#hoare-rule(
  "Conséquence",
  $P arrow.r.double P' #h(18pt) {P'} quad C quad {Q'} #h(18pt) Q' arrow.r.double Q$,
  ${P} quad C quad {Q}$,
)

Cette règle sert de pont entre la logique des prédicats et les règles syntaxiques : elle permet de *renforcer la précondition* ($P$ plus fort que $P'$) ou d'*affaiblir la postcondition* ($Q$ moins exigeant que $Q'$).

#example-box("Exemple : affaiblissement de postcondition")[
  On sait par l'axiome d'affectation que ${x = 5} thick x := x + 1 thick {x = 6}$. Or, $(x = 6) arrow.r.double (x >= 0)$. Par la règle de conséquence, on déduit directement :
  $ {x = 5} quad x := x + 1 quad {x >= 0} $
]

=== 5. Règle de boucle (`while`), invariant et variante

Les boucles sont la source principale de non-terminaison et d'erreurs subtiles. En logique de Hoare, on prouve une boucle `while B do C` à l'aide d'un *invariant* $I$ (correction partielle) et d'une *variante* $V$ (terminaison).

#grid(
  columns: (1fr, 1fr),
  gutter: 10pt,
  formal("Correction partielle (Invariant)")[
    #table(
      columns: 1,
      stroke: (_, y) => if y == 0 { (bottom: 0.75pt + rgb("#4b2e83")) } else { none },
      inset: (x: 4pt, y: 4pt),
      align: center,
      [${I and B} quad C quad {I}$],
      [${I} quad bold("while") thick B thick bold("do") thick C quad {I and not B}$],
    )
    Trois obligations pour prouver ${P} thick bold("while") thick B thick bold("do") thick C thick {Q}$ :
    1. *Initialisation* : $P arrow.r.double I$ ;
    2. *Préservation* : ${I and B} thick C thick {I}$ ;
    3. *Clôture* : $(I and not B) arrow.r.double Q$.
  ],
  formal("Correction totale (Variante)")[
    Pour prouver $[P] thick bold("while") thick B thick bold("do") thick C thick [Q]$, on exhibe une expression entière $V$ (*variante*) telle que :
    1. *Minoration* : $(I and B) arrow.r.double (V >= 0)$ ;
    2. *Décroissance stricte* : pour toute valeur initiale $v_0$,
       $ [I and B and V = v_0] quad C quad [I and V < v_0] $
    Comme un entier positif ne peut décroître strictement qu'un nombre fini de fois, la boucle termine nécessairement.
  ],
)

#example-box("Exemple complet : décompte jusqu'à zéro")[
  Prouvons en correction totale $[n >= 0] thick k := n; thick s := 0; thick bold("while") thick k > 0 thick bold("do") thick (s := s + 1; thick k := k - 1) thick [s = n]$ :
  - *Invariant* : $I equiv (s + k = n and k >= 0)$ ; *Variante* : $V = k$.
  - *Initialisation* : après $k := n; s := 0$, on a $0 + n = n$ et $n >= 0$, donc $I$ est vrai.
  - *Préservation & Décroissance* : sous $I and k > 0$, avec $k = v_0 > 0$, le corps donne $s' = s + 1$ et $k' = k - 1$, d'où $s' + k' = s + k = n$, $k' >= 0$, et $0 <= V' = v_0 - 1 < v_0$.
  - *Clôture* : à la sortie, $I and not (k > 0)$ implique $k = 0$, donc $s = n$.
]

== Précondition la plus faible (`wp` et `wlp`)

Plutôt que de deviner une précondition $P$, le calcul de la *précondition la plus faible* (*weakest precondition*, introduite par Dijkstra) procède *à rebours* depuis la postcondition $Q$ jusqu'au début du programme.

#definition("Caractérisation de wp(C, Q)")[
  $mono("wp")(C, Q)$ est l'assertion la *moins restrictive* garantissant que $C$ produit un état satisfaisant $Q$. Toute autre précondition valide $P$ pour $C$ et $Q$ vérifie nécessairement :
  $ {P} quad C quad {Q} quad arrow.l.r.double quad (P arrow.r.double mono("wp")(C, Q)) $
]

#pitfall("Nuance formelle : wp vs wlp (diapositive 21)")[
  Le support définit `wp(C, Q)` comme la condition garantissant $Q$ *« si le programme termine »*. Dans la littérature formelle, cette version conditionnelle à la terminaison est la *plus faible précondition libérale* $mono("wlp")(C, Q)$ (correction partielle), tandis que $mono("wp")(C, Q)$ inclut en plus la garantie de terminaison (correction totale). Sur des programmes sans boucle, `wp` et `wlp` coïncident exactement.
]

#formal("Règles structurelles du calcul rétrograde wp")[
  - *Affectation* : $mono("wp")(x := E, thick Q) = Q[E / x]$
  - *Séquence* : $mono("wp")(C_1 ; C_2, thick Q) = mono("wp")(C_1, thick mono("wp")(C_2, Q))$
  - *Conditionnelle* : $mono("wp")(bold("if") thick B thick bold("then") thick C_1 thick bold("else") thick C_2, thick Q) = (B arrow.r.double mono("wp")(C_1, Q)) and (not B arrow.r.double mono("wp")(C_2, Q))$
]

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 68pt)[
    #diagram-node(0pt, 10pt, 145pt, 48pt, [$mono("wp")(C_1 ; C_2, Q)$], subtitle: [$x + 1 > 3 arrow.l.r.double x > 2$], fill-col: rgb("#fff7ed"), stroke-col: rgb("#c2410c"))
    #arrow-h(178pt, 145pt, 34pt, color: rgb("#4b2e83"))
    #place(top + left, dx: 147pt, dy: 12pt, text(font: "Fira Code", size: 7.5pt, fill: rgb("#4b2e83"))[$[x+1/x]$])

    #diagram-node(178pt, 10pt, 145pt, 48pt, [$mono("wp")(C_2, Q)$], subtitle: [$2 x > 6 arrow.l.r.double x > 3$], fill-col: rgb("#f5f2fa"), stroke-col: rgb("#4b2e83"))
    #arrow-h(356pt, 323pt, 34pt, color: rgb("#4b2e83"))
    #place(top + left, dx: 325pt, dy: 12pt, text(font: "Fira Code", size: 7.5pt, fill: rgb("#4b2e83"))[$[2x/y]$])

    #diagram-node(356pt, 10pt, 134pt, 48pt, [Postcondition $Q$], subtitle: [$y > 6$], fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))
  ],
  caption: [Propagation rétrograde de $mono("wp")$ sur la séquence $C_1 : x := x + 1; thick C_2 : y := x * 2$ pour le but $Q equiv (y > 6)$.],
)

#example-box("Exemples de calcul wp")[
  1. *Affectation* (diapo 22) : $mono("wp")(x := x + 3, thick x > 7) = (x + 3 > 7) equiv (x > 4)$.
  2. *Séquence* : pour $C_1 : x := x + 1; thick C_2 : y := x * 2$ et $Q equiv (y > 6)$ :
     $mono("wp")(C_2, y > 6) = (2x > 6) equiv (x > 3)$, puis $mono("wp")(C_1, x > 3) = (x + 1 > 3) equiv (x > 2)$.
  3. *Conditionnelle* (`valAbs` avec $Q equiv y >= 0$) :
     $mono("wp")(bold("if") thick x >= 0 thick bold("then") thick y := x thick bold("else") thick y := -x, thick y >= 0) = (x >= 0 arrow.r.double x >= 0) and (x < 0 arrow.r.double -x >= 0) equiv "true"$.
]

== Synthèse des notions essentielles

#figure(
  table(
    columns: (24%, 44%, 32%),
    inset: 6pt,
    fill: (_, y) => if y == 0 { rgb("#14365d") } else if calc.odd(y) { rgb("#f8fafc") } else { white },
    stroke: 0.5pt + luma(200),
    table.header(
      text(fill: white, weight: "bold", font: "Fira Sans")[Notion],
      text(fill: white, weight: "bold", font: "Fira Sans")[Rôle dans la preuve],
      text(fill: white, weight: "bold", font: "Fira Sans")[Formulation clé],
    ),
    [*Assertion / Prédicat*], [Propriété logique portant sur les variables de l'état.], [$P(x, y), quad forall, exists, and, or, arrow.r.double$],
    [*Précondition ($P$)*], [Hypothèse requise avant l'exécution de $C$.], [Entrée du contrat],
    [*Postcondition ($Q$)*], [Propriété garantie après l'exécution de $C$.], [Sortie du contrat],
    [*Triplet de Hoare*], [Relie précondition, programme et postcondition.], [${P} thick C thick {Q}$],
    [*Règle d'affectation*], [Calcule la précondition exacte par substitution.], [${Q[E/x]} thick x := E thick {Q}$],
    [*Règle de séquence*], [Chaîne la preuve de deux instructions successives.], [Assertion pivot $R$],
    [*Règle de condition*], [Vérifie séparément les branches `then` et `else`.], [${P and B} thick C_1 thick {Q}$, ${P and not B} thick C_2 thick {Q}$],
    [*Règle de conséquence*], [Renforce $P$ ou affaiblit $Q$ par implication logique.], [$P arrow.r.double P'$ et $Q' arrow.r.double Q$],
    [*Précondition la plus faible*], [Condition minimale garantissant $Q$ après $C$.], [$mono("wp")(C, Q)$ / $mono("wlp")(C, Q)$],
    [*Invariant de boucle ($I$)*], [Propriété vraie avant, pendant et à la sortie de la boucle.], [${I and B} thick C thick {I} tack {I} thick bold("while") thick B thick bold("do") thick C thick {I and not B}$],
    [*Variante de boucle ($V$)*], [Quantité entière décroissante prouvant la terminaison.], [$V in NN$, $0 <= V' < V$],
    [*Correction partielle*], [Garantit $Q$ *si* le programme termine normalement.], [${P} thick C thick {Q}$],
    [*Correction totale*], [Garantit $Q$ *et* la terminaison de l'exécution.], [$[P] thick C thick [Q]$],
  ),
  caption: [Récapitulatif complet des 13 notions du chapitre (diapositive 25).],
)
