#set document(
  title: "Chapitre 1 — Introduction aux méthodes formelles (Version structurée)",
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
      Chapitre 1 — Introduction aux méthodes formelles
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
        #text(font: "Fira Sans", weight: "bold", size: 9pt, fill: stroke-col)[#title]
        #if subtitle != none [
          #linebreak()
          #text(size: 8pt, fill: luma(70))[#subtitle]
        ]
      ]
    ],
  )
}

= Chapitre 1 — Introduction aux méthodes formelles

#text(font: "Fira Sans", size: 9.5pt, fill: luma(90))[
  Support synthétique & visuel · Méthodes formelles pour le génie logiciel (USTHB · 5e année GL)
]

== Pourquoi les tests ne suffisent pas

En génie logiciel, exécuter une batterie de tests qui réussissent ne prouve pas l'absence d'erreurs. Les tests n'explorent qu'un nombre fini de scénarios choisis à l'avance et laissent de côté des cas limites (concurrence, interruptions, états rares).

#example-box("Fil rouge : réservation de billets de train")[
  Une application permet de *consulter* les billets, *réserver* un billet et *annuler* une réservation.
  Si 10 tests séquentiels réussissent, le système peut tout de même échouer lorsque *deux utilisateurs réservent simultanément le dernier billet disponible* : les deux lectures voient `places = 1`, puis attribuent la même place.
]

#grid(
  columns: (1fr, 1fr),
  gutter: 10pt,
  callout("Limites des techniques classiques", rgb("#7f1d1d"), rgb("#fef2f2"))[
    - *Test & simulation* : vérifient uniquement les scénarios exécutés (non exhaustifs).
    - *Coût* : 60 à 80 % du coût logiciel provient de la maintenance ; un défaut corrigé en production coûte *~20× plus cher* qu'en conception.
  ],
  callout("Repères célèbres", rgb("#374151"), rgb("#f3f4f6"))[
    - *Dijkstra* : « Le test montre la présence de bugs, jamais leur absence. »
    - *Knuth* : « Méfiez-vous des bugs dans ce code : je l'ai seulement prouvé correct, pas testé. »
    - *Murphy* : « Tout ce qui peut mal tourner tournera mal. »
  ],
)

=== Test, Vérification et Validation

Il est indispensable de distinguer ces trois activités complémentaires :

#figure(
  table(
    columns: (18%, 27%, 32%, 23%),
    inset: 7pt,
    fill: (_, y) => if y == 0 { rgb("#14365d") } else if calc.odd(y) { rgb("#f8fafc") } else { white },
    stroke: 0.5pt + luma(200),
    table.header(
      text(fill: white, weight: "bold", font: "Fira Sans")[Activité],
      text(fill: white, weight: "bold", font: "Fira Sans")[Question centrale],
      text(fill: white, weight: "bold", font: "Fira Sans")[Exemple (billet de train)],
      text(fill: white, weight: "bold", font: "Fira Sans")[Garantie obtenue],
    ),
    [*Test logiciel*],
    [Quel résultat obtient-on pour un scénario donné ?],
    [Tester la réservation d'un billet disponible.],
    [Validité sur le scénario testé uniquement.],

    [*Vérification*],
    [« Construisons-nous *correctement* le système ? » (conformité à la spécification)],
    [Un billet déjà réservé ne peut jamais être attribué à un autre utilisateur.],
    [Respect de la spécification (via tests, revues, ou preuves formelles).],

    [*Validation*],
    [« Construisons-nous *le bon* système ? » (adéquation au besoin réel)],
    [Les utilisateurs peuvent-ils modifier une réservation si le besoin l'exige ?],
    [Adéquation aux attentes réelles des utilisateurs.],
  ),
  caption: [Comparaison entre test, vérification et validation.],
)

#figure(
  image("figures/test-vs-model-checking.png", width: 100%, alt: "Comparaison visuelle entre tests classiques sur un échantillon fini et vérification formelle exhaustive par model checking"),
  caption: [Vue d'ensemble : limites des tests séquentiels face à la concurrence vs. exploration exhaustive d'un modèle formel.],
)

== Découvrir les méthodes formelles

#definition("Méthodes formelles")[
  Approches rigoureuses fondées sur les *mathématiques* et la *logique* permettant de décrire, spécifier et vérifier de manière non ambiguë des systèmes logiciels ou matériels (en particulier les *systèmes critiques* : transport, nucléaire, santé, finance, défense).
]

Les trois piliers d'une démarche formelle sont :
- *Description formelle* : représenter le comportement du système par un modèle mathématique $M$.
- *Spécification formelle* : exprimer les propriétés attendues par une formule logique $phi.alt$.
- *Vérification formelle* : démontrer mathématiquement (ou explorer automatiquement) si $M models phi.alt$.

=== Chaîne de développement : du besoin à la validation

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 68pt)[
    #diagram-node(0pt, 8pt, 72pt, 46pt, "1. Besoin", subtitle: "Pourquoi ?")
    #arrow-h(72pt, 88pt, 31pt)
    #diagram-node(88pt, 8pt, 82pt, 46pt, "2. Exigence", subtitle: "Règle métier")
    #arrow-h(170pt, 186pt, 31pt)
    #diagram-node(186pt, 8pt, 88pt, 46pt, "3. Spécification", subtitle: [Formule $phi.alt$], fill-col: rgb("#f5f2fa"), stroke-col: rgb("#4b2e83"))
    #arrow-h(274pt, 290pt, 31pt)
    #diagram-node(290pt, 8pt, 88pt, 46pt, "4. Modèle M", subtitle: "États & transitions", fill-col: rgb("#f5f2fa"), stroke-col: rgb("#4b2e83"))
    #arrow-h(378pt, 394pt, 31pt)
    #diagram-node(394pt, 8pt, 96pt, 46pt, "5. Vérification", subtitle: [$M models phi.alt$ ?], fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))
  ],
  caption: [Chaîne formelle : passer d'un besoin informel à un modèle $M$ vérifié vis-à-vis de $phi.alt$, avant l'implémentation, les tests et la validation.],
)

=== Principe du Model Checking

Dans la vérification par *model checking*, un algorithme explore automatiquement tous les états atteignables du modèle $M$ pour vérifier la formule logique $phi.alt$ (par exemple en logique temporelle LTL ou CTL) :

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 118pt)[
    #diagram-node(0pt, 8pt, 95pt, 42pt, "Système réel", subtitle: "Application / code")
    #arrow-h(95pt, 152pt, 29pt)
    #place(top + left, dx: 98pt, dy: 14pt, text(size: 7pt, fill: luma(80))[Modélisation])
    #diagram-node(152pt, 8pt, 108pt, 42pt, [Modèle $M$], subtitle: "Système de transitions", fill-col: rgb("#f5f2fa"), stroke-col: rgb("#4b2e83"))

    #diagram-node(152pt, 68pt, 108pt, 42pt, [Spécification $phi.alt$], subtitle: "Formule LTL / CTL", fill-col: rgb("#f5f2fa"), stroke-col: rgb("#4b2e83"))

    #arrow-h(260pt, 295pt, 29pt)
    #arrow-h(260pt, 295pt, 89pt)

    #diagram-node(295pt, 28pt, 95pt, 62pt, "Model-Checker", subtitle: "Exploration\nexhaustive", fill-col: rgb("#fff7ed"), stroke-col: rgb("#b45309"))

    #arrow-h(390pt, 422pt, 40pt, color: rgb("#1f6f4a"))
    #diagram-node(422pt, 14pt, 68pt, 42pt, [$M models phi.alt$], subtitle: "Satisfait", fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))

    #arrow-h(390pt, 422pt, 78pt, color: rgb("#991b1b"))
    #diagram-node(422pt, 64pt, 68pt, 46pt, [$M tack.rr.not phi.alt$], subtitle: "Contre-exemple", fill-col: rgb("#fef2f2"), stroke-col: rgb("#991b1b"))
  ],
  caption: [Architecture de vérification automatique par model checking.],
)

=== Exemple de modélisation : cycle de vie d'un billet

Pour exprimer précisément : *« Un billet déjà réservé ne peut pas être réservé une deuxième fois »*, on introduit deux états $Q = {"Disponible", "Réservé"}$ et deux actions ${"réserver", "annuler"}$ :

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 95pt)[
    // État initial
    #arrow-h(20pt, 55pt, 46pt, color: rgb("#1a4a7a"))
    #place(top + left, dx: 5pt, dy: 34pt, text(size: 8pt, fill: rgb("#1a4a7a"))[init])

    // Disponible
    #place(
      top + left,
      dx: 55pt,
      dy: 22pt,
      rect(width: 115pt, height: 48pt, radius: 24pt, fill: rgb("#eff8f3"), stroke: 1.5pt + rgb("#1f6f4a"))[
        #align(center + horizon)[#text(font: "Fira Sans", weight: "bold", fill: rgb("#1f6f4a"))[Disponible]]
      ],
    )

    // Flèche Disponible -> Réservé
    #arrow-h(170pt, 275pt, 35pt, color: rgb("#1a4a7a"))
    #place(top + left, dx: 196pt, dy: 19pt, text(font: "Fira Code", size: 8.5pt, fill: rgb("#1a4a7a"))[réserver])

    // Flèche Réservé -> Disponible
    #arrow-h(275pt, 170pt, 58pt, color: rgb("#4b2e83"))
    #place(top + left, dx: 198pt, dy: 63pt, text(font: "Fira Code", size: 8.5pt, fill: rgb("#4b2e83"))[annuler])

    // Réservé
    #place(
      top + left,
      dx: 275pt,
      dy: 22pt,
      rect(width: 115pt, height: 48pt, radius: 24pt, fill: rgb("#f0f5fa"), stroke: 1.5pt + rgb("#1a4a7a"))[
        #align(center + horizon)[#text(font: "Fira Sans", weight: "bold", fill: rgb("#1a4a7a"))[Réservé]]
      ],
    )

    // Transition interdite
    #place(
      top + left,
      dx: 405pt,
      dy: 22pt,
      rect(width: 85pt, height: 48pt, radius: 5pt, fill: rgb("#fef2f2"), stroke: (dash: "dashed", paint: rgb("#991b1b")))[
        #align(center + horizon)[
          #text(size: 8pt, weight: "bold", fill: rgb("#991b1b"))[réserver $times$]\
          #text(size: 7.5pt, fill: rgb("#991b1b"))[Interdit depuis Réservé]
        ]
      ],
    )
  ],
  caption: [Modèle d'états-transitions du billet : l'absence de transition `réserver` depuis `Réservé` formalise l'interdiction de double réservation.],
)

#pitfall("Modéliser n'est pas encore tout vérifier")[
  Le graphe ci-dessus décrit le *comportement attendu*. Il faut encore vérifier que l'*implémentation* (classes Java, requêtes SQL, verrous) respecte ce modèle et préciser les hypothèses sur l'environnement.
]

== Spécification formelle par contrat (Précondition / Postcondition)

Une spécification formelle définit *ce que* doit faire une fonction (son contrat), sans imposer *comment* l'algorithme est écrit.

#formal("Contrat formel de la fonction retrait(s, m)")[
  Soit $s$ le solde initial, $m$ le montant demandé et $s'$ le nouveau solde après exécution :
  $ "Pre"(s, m) &equiv (s >= 0) and (m > 0) and (m <= s) \
    "Post"(s, m, s') &equiv (s' = s - m) $
  Sous forme de triplet de contrat :
  $ {s >= 0 and m > 0 and m <= s} quad mono("retrait")(s, m) quad {s' = s - m} $
]

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 64pt)[
    #diagram-node(0pt, 8pt, 145pt, 48pt, "Précondition vraie", subtitle: [$s >= 0 and m > 0 and m <= s$], fill-col: rgb("#f5f2fa"), stroke-col: rgb("#4b2e83"))
    #arrow-h(145pt, 175pt, 32pt)
    #diagram-node(175pt, 8pt, 140pt, 48pt, [Exécution `retrait(s, m)`], subtitle: "Implémentation quelconque", fill-col: rgb("#f0f5fa"), stroke-col: rgb("#1a4a7a"))
    #arrow-h(315pt, 345pt, 32pt)
    #diagram-node(345pt, 8pt, 145pt, 48pt, "Postcondition garantie", subtitle: [$s' = s - m$], fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))
  ],
  caption: [Contrat par précondition et postcondition : si la précondition est respectée avant appel, la postcondition est garantie en sortie.],
)

#pitfall("Précision sur le support (coquille corrigée) et les cas invalides")[
  - Dans le support original (diapositive 32), $m >= s$ est une coquille : pour interdire le découvert, la condition correcte est bien $m <= s$ (confirmée en diapositive 33).
  - Ce contrat couvre uniquement les retraits *valides* ; un contrat complet doit aussi spécifier le comportement en cas d'échec (ex. : $m > s arrow.r.double$ refus et $s' = s$).
]

== Le rôle de l'abstraction

L'*abstraction* consiste à ne conserver dans le modèle formel que les informations pertinentes pour la propriété étudiée, en ignorant les détails matériels ou d'implémentation.

#example-box("Feu de circulation à deux directions A et B")[
  Pour vérifier que *deux directions ne sont jamais simultanément au vert*, on conserve uniquement les états logiques :
  $ Q_A = {"A_vert", "A_orange", "A_rouge"}, quad Q_B = {"B_vert", "B_orange", "B_rouge"} $
  On ignore la forme du boîtier, la tension des LED ou la température. *Attention* : omettre un élément critique (ex. : délai de commutation ou panne capteur) peut fausser la preuve par rapport au système réel.
]

== Les cinq propriétés fondamentales à vérifier

Toute exigence de correction s'exprime généralement par une ou plusieurs de ces cinq propriétés (notées sur un modèle $M$ d'état initial $q_0$) :

#figure(
  table(
    columns: (19%, 25%, 28%, 28%),
    inset: 6.5pt,
    fill: (_, y) => if y == 0 { rgb("#14365d") } else if calc.odd(y) { rgb("#f8fafc") } else { white },
    stroke: 0.5pt + luma(200),
    table.header(
      text(fill: white, weight: "bold", font: "Fira Sans")[Propriété],
      text(fill: white, weight: "bold", font: "Fira Sans")[Question clé],
      text(fill: white, weight: "bold", font: "Fira Sans")[Intuition formelle],
      text(fill: white, weight: "bold", font: "Fira Sans")[Exemple concret],
    ),
    [*Accessibilité* \ (Reachability)],
    [Un état cible peut-il être atteint depuis $q_0$ ?],
    [$exists$ chemin fini \ $q_0 ->^* q_"cible"$],
    [Depuis `Rouge`, `Vert` est accessible ; un état `Panne` isolé ne l'est pas.],

    [*Invariance*],
    [Une condition reste-t-elle *toujours* vraie ?],
    [$forall q in "Att"(M),$ \ $P(q)$],
    [Solde bancaire $s >= 0$ : $1000 -> 700$ OK, retrait $1200 -> -200$ viole l'invariant.],

    [*Sûreté* \ (Safety)],
    [« Quelque chose de *mauvais* n'arrive jamais »],
    [$forall q in "Att"(M),$ \ $not "Bad"(q)$],
    [Jamais $(A_"vert" and B_"vert")$ ; pas de double réservation ; exclusion mutuelle.],

    [*Vivacité* \ (Liveness)],
    [« Quelque chose de *bon* finit par arriver »],
    [Toute requête persistante obtient éventuellement une réponse.],
    [Une réservation valide reçoit une réponse ; un feu finit par passer au vert.],

    [*Équité* \ (Fairness)],
    [Un processus peut-il être ignoré *indéfiniment* ?],
    [Aucune action activable infiniment souvent n'est négligée indéfiniment.],
    [Deux processus $P_1, P_2$ accédant à une imprimante : $P_2$ finit par obtenir son tour.],
  ),
  caption: [Synthèse des cinq classes de propriétés vérifiées par les méthodes formelles.],
)

#definition("Lien entre Sûreté, Invariance, Vivacité et Équité")[
  - Une *invariance* est un cas particulier fréquent de propriété de *sûreté* (ex. $s >= 0$ à chaque étape).
  - La *vivacité* ne peut souvent être prouvée sans hypothèses d'*équité* sur l'ordonnanceur ou l'environnement (sinon $P_1$ pourrait monopoliser la ressource indéfiniment et priver $P_2$).
]
