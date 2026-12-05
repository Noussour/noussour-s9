#set document(
  title: "Chapitre 5 — Réseaux de Petri (Version structurée)",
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
      Chapitre 5 — Réseaux de Petri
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

// --- Helpers vectoriels pour réseaux de Petri et graphes ---
#let arrow-line(x1, y1, x2, y2, color: luma(50), stroke-w: 1.1pt, head: "arrow") = {
  let dx = (x2 - x1) / 1pt
  let dy = (y2 - y1) / 1pt
  let len = calc.sqrt(dx * dx + dy * dy)
  let ux = if len > 0 { dx / len } else { 1.0 }
  let uy = if len > 0 { dy / len } else { 0.0 }
  let tip-offset = if head == "inhibitor" { 6pt } else { 5pt }
  let ex = x2 - ux * tip-offset
  let ey = y2 - uy * tip-offset
  place(top + left, line(start: (x1, y1), end: (ex, ey), stroke: stroke-w + color))
  if head == "arrow" {
    let px = -uy
    let py = ux
    place(
      top + left,
      polygon(
        fill: color,
        (x2, y2),
        (x2 - ux * 6pt + px * 2.8pt, y2 - uy * 6pt + py * 2.8pt),
        (x2 - ux * 6pt - px * 2.8pt, y2 - uy * 6pt - py * 2.8pt),
      ),
    )
  } else if head == "inhibitor" {
    let cx = x2 - ux * 3.5pt
    let cy = y2 - uy * 3.5pt
    place(
      top + left,
      dx: cx - 3pt,
      dy: cy - 3pt,
      circle(radius: 3pt, fill: white, stroke: stroke-w + color),
    )
  }
}

#let pn-place(cx, cy, label, tokens: 0, r: 15pt, fill-col: rgb("#f0f5fa"), stroke-col: rgb("#1a4a7a"), label-dx: 0pt, label-dy: 20pt) = {
  place(
    top + left,
    dx: cx - r,
    dy: cy - r,
    circle(radius: r, fill: fill-col, stroke: 1.3pt + stroke-col),
  )
  if tokens == 1 {
    place(top + left, dx: cx - 3pt, dy: cy - 3pt, circle(radius: 3pt, fill: rgb("#14365d")))
  } else if tokens == 2 {
    place(top + left, dx: cx - 7pt, dy: cy - 3pt, circle(radius: 2.6pt, fill: rgb("#14365d")))
    place(top + left, dx: cx + 2pt, dy: cy - 3pt, circle(radius: 2.6pt, fill: rgb("#14365d")))
  } else if tokens > 2 {
    place(top + left, dx: cx - 8pt, dy: cy - 6pt, box(width: 16pt, height: 12pt)[
      #align(center + horizon)[#text(font: "Fira Sans", size: 8.5pt, weight: "bold", fill: rgb("#14365d"))[#tokens]]
    ])
  }
  place(
    top + left,
    dx: cx + label-dx - 38pt,
    dy: cy + label-dy,
    box(width: 76pt)[#align(center)[#text(font: "Fira Sans", size: 8pt, fill: luma(50))[#label]]],
  )
}

#let pn-trans(cx, cy, w, h, label, fill-col: rgb("#fff7ed"), stroke-col: rgb("#b45309"), label-dx: 0pt, label-dy: 14pt) = {
  place(
    top + left,
    dx: cx - w / 2,
    dy: cy - h / 2,
    rect(width: w, height: h, radius: 2pt, fill: fill-col, stroke: 1.3pt + stroke-col),
  )
  place(
    top + left,
    dx: cx + label-dx - 45pt,
    dy: cy + label-dy,
    box(width: 90pt)[#align(center)[#text(font: "Fira Code", size: 7.5pt, weight: "bold", fill: stroke-col)[#label]]],
  )
}

#let state-pill(cx, cy, w, h, label, fill-col: rgb("#f0f5fa"), stroke-col: rgb("#1a4a7a")) = {
  place(
    top + left,
    dx: cx - w / 2,
    dy: cy - h / 2,
    rect(width: w, height: h, radius: h / 2, fill: fill-col, stroke: 1.2pt + stroke-col)[
      #align(center + horizon)[#text(font: "Fira Code", size: 8pt, weight: "bold", fill: stroke-col)[#label]]
    ],
  )
}

= Chapitre 5 — Réseaux de Petri

#text(font: "Fira Sans", size: 9.5pt, fill: luma(90))[
  Support synthétique & visuel · Méthodes formelles pour le génie logiciel (USTHB · 5e année GL)
]

== Motivation et concepts modélisés

Créé en 1962 par Carl Adam Petri pour modéliser la composition et la communication entre processus, le *réseau de Petri* (RdP) va au-delà d'un simple automate à états : il représente explicitement les *ressources disponibles*, les *préconditions d'exécution* et les *interactions concurrentes* entre activités.

#grid(
  columns: (1fr, 1fr),
  gutter: 10pt,
  callout("Six phénomènes concurrents modélisables", rgb("#1a4a7a"), rgb("#f0f5fa"))[
    + *Parallélisme* : activités exécutables indépendamment sans attente mutuelle.
    + *Synchronisation* : coordination de plusieurs activités pour déclencher une action commune.
    + *Choix non déterministe* : plusieurs transitions sensibilisées depuis un même état sans priorité imposée.
    + *Partage de ressources* : accès concurrent à une ressource disponible en quantité limitée.
    + *Communication* : échange d'informations ou de messages entre processus.
    + *Causalité* : dépendance stricte entre un événement et les événements qu'il rend possibles.
  ],
  callout("Atouts pour l'analyse formelle", rgb("#1f6f4a"), rgb("#eff8f3"))[
    - *Lisibilité graphique* : structure, flux de jetons et conflits directement visibles.
    - *Propriétés vérifiables* : absence de blocage (*deadlock*), réversibilité vers l'état initial, vivacité permanente des services.
    - *Trois appuis mathématiques* :
      - théorie des graphes (graphe de marquages) ;
      - algèbre linéaire (matrice d'incidence, invariants) ;
      - théorie des langages (séquences de franchissement).
  ],
)

== Syntaxe formelle et éléments constitutifs

#formal("Définition formelle d'un réseau de Petri classique")[
  Un réseau de Petri non marqué est un graphe biparti orienté défini par le quadruplet $N = (P, T, "Pre", "Post")$, et un *réseau marqué* par le quintuplet $R = (P, T, "Pre", "Post", M_0)$ :
  - $P = {p_1, p_2, dots, p_n}$ : ensemble fini de *places* ;
  - $T = {t_1, t_2, dots, t_m}$ : ensemble fini de *transitions*, disjoint des places ($P inter T = emptyset$) ;
  - $"Pre" : P times T -> NN$ : fonction de *précondition* (poids des arcs entrants $p -> t$) ;
  - $"Post" : P times T -> NN$ : fonction de *postcondition* (poids des arcs sortants $t -> p$) ;
  - $M_0 : P -> NN$ : *marquage initial* attribuant un nombre entier de jetons à chaque place.

  Un graphe étant biparti, aucun arc ne relie directement deux places ni deux transitions. Par défaut, un arc possède un poids égal à $1$ ; tout poids $w > 1$ est indiqué explicitement sur l'arc.
]

#pitfall("Précisions de notation par rapport aux diapositives sources")[
  - Dans le support original (diapositive 6), les ensembles utilisent le même indice $n$ pour $P$ et $T$ et mentionnent $T times P$ pour $"Pre"$ et $"Post"$. En cohérence avec la règle de franchissement et les matrices $n times m$ des diapositives 18 à 29, on distingue bien $n = |P|$ places, $m = |T|$ transitions et les applications $"Pre", "Post" : P times T -> NN$.
  - Diapositive 13 : lire $M(p)$ (nombre de jetons dans la place $p$) plutôt que $M(P)$.
]

=== Les cinq éléments constitutifs

#figure(
  table(
    columns: (20%, 22%, 28%, 30%),
    inset: 6.5pt,
    fill: (_, y) => if y == 0 { rgb("#14365d") } else if calc.odd(y) { rgb("#f8fafc") } else { white },
    stroke: 0.5pt + luma(200),
    table.header(
      text(fill: white, weight: "bold", font: "Fira Sans")[Élément],
      text(fill: white, weight: "bold", font: "Fira Sans")[Représentation],
      text(fill: white, weight: "bold", font: "Fira Sans")[Sémantique],
      text(fill: white, weight: "bold", font: "Fira Sans")[Fil rouge (réservation)],
    ),
    [*Place* ($p in P$)],
    [Cercle],
    [Condition, état local ou réservoir de ressources.],
    [`PlacesDisponibles`, `DemandesEnAttente`, `ReservationsConfirmees`, `DemandesRejetees`.],

    [*Transition* ($t in T$)],
    [Rectangle ou barre],
    [Événement ou action atomique modifiant le marquage.],
    [`SoumettreDemande`, `ConfirmerReservation`, `RejeterDemande`, `AnnulerReservation`.],

    [*Arc orienté*],
    [Flèche ($p -> t$ ou $t -> p$) avec poids $w >= 1$],
    [Entrant ($"Pre"$ : ressource requise) ; sortant ($"Post"$ : ressource produite).],
    [`PlacesDisponibles` $->$ `ConfirmerReservation` $->$ `ReservationsConfirmees`.],

    [*Jeton* (Token)],
    [Point noir dans une place],
    [Unité de ressource disponible ou occurrence de condition.],
    [Un jeton dans `PlacesDisponibles` = $1$ place libre (quantité anonyme, pas un identifiant utilisateur).],

    [*Marquage* ($M$)],
    [Vecteur $M = (M(p_1), dots, M(p_n))^T$],
    [Distribution instantanée des jetons dans toutes les places ; état global.],
    [$M_0 = (3, 2, 0, 0)^T$ : $3$ places libres, $2$ demandes en attente, $0$ confirmée, $0$ rejetée.],
  ),
  caption: [Les cinq éléments constitutifs d'un réseau de Petri et leur interprétation sur le système de réservation.],
)

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 138pt)[
    // Places et transitions du modèle de réservation
    #pn-place(62pt, 36pt, [PlacesDisponibles], tokens: 2, label-dy: 18pt, fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))
    #pn-place(62pt, 98pt, [DemandesEnAttente], tokens: 1, label-dy: 18pt, fill-col: rgb("#fff7ed"), stroke-col: rgb("#b45309"))

    #pn-trans(178pt, 67pt, 14pt, 36pt, [t2: ConfirmerReservation], label-dy: 22pt)

    #arrow-line(77pt, 40pt, 170pt, 59pt, color: rgb("#1f6f4a"))
    #arrow-line(77pt, 94pt, 170pt, 75pt, color: rgb("#b45309"))

    #pn-place(294pt, 67pt, [ReservationsConfirmees], tokens: 0, label-dy: 18pt, fill-col: rgb("#f0f5fa"), stroke-col: rgb("#1a4a7a"))
    #arrow-line(186pt, 67pt, 278pt, 67pt, color: rgb("#1a4a7a"))

    #pn-trans(400pt, 67pt, 14pt, 36pt, [t3: AnnulerReservation], label-dy: 22pt, fill-col: rgb("#f5f2fa"), stroke-col: rgb("#4b2e83"))
    #arrow-line(310pt, 67pt, 392pt, 67pt, color: rgb("#4b2e83"))

    // Retour vers PlacesDisponibles
    #place(top + left, line(start: (400pt, 49pt), end: (400pt, 12pt), stroke: 1pt + rgb("#4b2e83")))
    #place(top + left, line(start: (400pt, 12pt), end: (62pt, 12pt), stroke: 1pt + rgb("#4b2e83")))
    #arrow-line(62pt, 12pt, 62pt, 21pt, color: rgb("#4b2e83"))
    #place(top + left, dx: 205pt, dy: 2pt, text(font: "Fira Sans", size: 7.5pt, fill: rgb("#4b2e83"))[Libération d'une place])
  ],
  caption: [Modélisation par réseau de Petri du cœur du système de réservation : `ConfirmerReservation` synchronise une place disponible et une demande en attente.],
)

#figure(
  image("figures/reseau-petri-dynamique.png", width: 100%, alt: "Synthèse visuelle des réseaux de Petri : règle de franchissement avant/après, matrice d'incidence C et équation d'état, comparaison entre arc classique et arc inhibiteur, et graphe des marquages."),
  caption: [Vue d'ensemble : dynamique locale de franchissement, formulation algébrique par matrice d'incidence, extension par arc inhibiteur et graphe des marquages.],
)

== Règle de franchissement d'une transition

La sémantique opérationnelle d'un réseau de Petri repose sur deux notions : la *sensibilisation* (quand une transition peut tirer) et le *franchissement* (comment le marquage évolue).

#formal("Sensibilisation et règle de calcul du nouveau marquage")[
  Soit un marquage courant $M : P -> NN$ et une transition $t in T$.
  - *Condition de sensibilisation* (notée $"Enabled"(M, t)$) : $t$ est franchissable depuis $M$ si et seulement si chaque place d'entrée contient au moins autant de jetons que le poids de son arc entrant :
    $ forall p in P, quad M(p) >= "Pre"(p, t) $
  - *Franchissement* (noté $M [t chevron.r M'$) : le tir de $t$ est atomique — il retire $"Pre"(p, t)$ jetons des places d'entrée et dépose $"Post"(p, t)$ jetons dans les places de sortie :
    $ forall p in P, quad M'(p) = M(p) - "Pre"(p, t) + "Post"(p, t) $
]

#example-box("Franchissement vs. blocage sur ConfirmerReservation")[
  On ordonne les places selon $(P_"disponibles", P_"attente", P_"confirmées")$ pour la transition $t_2$ (`ConfirmerReservation`), avec $"Pre"(dot, t_2) = (1, 1, 0)^T$ et $"Post"(dot, t_2) = (0, 0, 1)^T$ :
  - *Cas franchissable* : depuis $M_0 = (1, 1, 0)^T$, on a $M_0 >= "Pre"(dot, t_2)$. Le tir produit $M_1 = (1, 1, 0)^T - (1, 1, 0)^T + (0, 0, 1)^T = (0, 0, 1)^T$ (aucune place libre restante, aucune demande en attente, une réservation confirmée).
  - *Cas non franchissable* : depuis $M_0 = (0, 1, 0)^T$, $M_0(P_"disponibles") = 0 < 1$. La transition $t_2$ est bloquée : la structure même du RdP empêche de consommer une ressource inexistante.
]

== Analyse algébrique : matrice d'incidence et équation d'état

Pour un réseau à $n = |P|$ places et $m = |T|$ transitions, l'évolution du marquage s'exprime sous forme matricielle.

#definition("Matrices d'incidence avant, arrière et globale")[
  - *Matrice d'incidence avant* $"Pre" in NN^(n times m)$ : $"Pre"(i, j) = "Pre"(p_i, t_j)$.
  - *Matrice d'incidence arrière* $"Post" in NN^(n times m)$ : $"Post"(i, j) = "Post"(p_i, t_j)$.
  - *Matrice d'incidence* $C in ZZ^(n times m)$ :
    $ C = "Post" - "Pre", quad "soit" C(i, j) = "Post"(p_i, t_j) - "Pre"(p_i, t_j) $
]

=== Exemple complet du cours (4 places, 3 transitions)

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 158pt)[
    // Réseau de la diapositive 26 : p1, t1, p2, t3, p3, p4, t2
    #pn-place(120pt, 22pt, [$p_1$], tokens: 1, r: 13pt, label-dx: 24pt, label-dy: -5pt)
    #pn-trans(120pt, 56pt, 26pt, 9pt, [$t_1$], label-dx: 24pt, label-dy: -5pt)
    #arrow-line(120pt, 35pt, 120pt, 51pt)

    #pn-place(120pt, 94pt, [$p_2$], tokens: 0, r: 13pt, label-dx: -24pt, label-dy: -5pt)
    #arrow-line(120pt, 61pt, 120pt, 81pt)

    #pn-trans(190pt, 94pt, 26pt, 9pt, [$t_3$], label-dx: 24pt, label-dy: -5pt)
    #pn-place(258pt, 94pt, [$p_3$], tokens: 0, r: 13pt, label-dx: 24pt, label-dy: -5pt)
    #pn-place(190pt, 126pt, [$p_4$], tokens: 1, r: 13pt, label-dx: 24pt, label-dy: -5pt)

    // Boucle p2 <-> t3
    #place(top + left, line(start: (120pt, 81pt), end: (120pt, 72pt), stroke: 1pt + luma(50)))
    #place(top + left, line(start: (120pt, 72pt), end: (182pt, 72pt), stroke: 1pt + luma(50)))
    #arrow-line(182pt, 72pt, 182pt, 89pt)

    #place(top + left, line(start: (182pt, 99pt), end: (182pt, 114pt), stroke: 1pt + luma(50)))
    #place(top + left, line(start: (182pt, 114pt), end: (132pt, 114pt), stroke: 1pt + luma(50)))
    #arrow-line(132pt, 114pt, 132pt, 102pt)

    // p3 -> t3 et t3 -> p4
    #place(top + left, line(start: (258pt, 81pt), end: (258pt, 72pt), stroke: 1pt + luma(50)))
    #place(top + left, line(start: (258pt, 72pt), end: (198pt, 72pt), stroke: 1pt + luma(50)))
    #arrow-line(198pt, 72pt, 198pt, 89pt)
    #arrow-line(190pt, 99pt, 190pt, 113pt)

    // t2 et arcs vers p1 et p3
    #pn-trans(120pt, 144pt, 26pt, 9pt, [$t_2$], label-dx: 24pt, label-dy: -5pt)
    #arrow-line(120pt, 107pt, 120pt, 139pt)
    #arrow-line(178pt, 131pt, 132pt, 141pt)

    // t2 -> p1 (gauche)
    #place(top + left, line(start: (107pt, 144pt), end: (66pt, 144pt), stroke: 1pt + luma(50)))
    #place(top + left, line(start: (66pt, 144pt), end: (66pt, 22pt), stroke: 1pt + luma(50)))
    #arrow-line(66pt, 22pt, 107pt, 22pt)

    // t2 -> p3 (droite)
    #place(top + left, line(start: (133pt, 144pt), end: (258pt, 144pt), stroke: 1pt + luma(50)))
    #arrow-line(258pt, 144pt, 258pt, 107pt)

    // Matrices à droite
    #place(
      top + left,
      dx: 300pt,
      dy: 8pt,
      box(width: 190pt)[
        #set text(size: 8.8pt)
        $ "Pre" = mat(
          1, 0, 0;
          0, 1, 1;
          0, 0, 1;
          0, 1, 0
        ), quad "Post" = mat(
          0, 1, 0;
          1, 0, 1;
          0, 1, 0;
          0, 0, 1
        ) $
        #v(0.5em)
        $ C = "Post" - "Pre" = mat(
          -1, 1, 0;
          1, -1, 0;
          0, 1, -1;
          0, -1, 1
        ) $
      ],
    )
  ],
  caption: [Réseau à 4 places et 3 transitions des diapositives 25–27 ($M_0 = (1, 0, 0, 1)^T$) et ses matrices $"Pre"$, $"Post"$ et $C$. Noter la boucle $p_2 <-> t_3$ où $"Pre"(p_2, t_3) = "Post"(p_2, t_3) = 1$, donnant $C(p_2, t_3) = 0$.],
)

#formal("Séquence de franchissement, vecteur caractéristique et équation d'état")[
  Une séquence $sigma = t_(i_1) t_(i_2) dots t_(i_k)$ est *réalisable* depuis $M_0$ (noté $M_0 [sigma chevron.r M_k$) s'il existe des marquages intermédiaires $M_1, dots, M_(k-1)$ tels que $M_0 [t_(i_1) chevron.r M_1 [t_(i_2) chevron.r dots [t_(i_k) chevron.r M_k$.

  Le *vecteur caractéristique* (vecteur de Parikh) $S in NN^m$ associe à chaque transition $t_j$ son nombre d'occurrences dans $sigma$. Tout marquage atteint satisfait l'*équation d'état* :
  $ M' = M_0 + C dot S $
]

#example-box("Calcul algébrique pour σ = t1 t2 t1")[
  Depuis $M_0 = (1, 0, 0, 1)^T$, le tir successif de $t_1$ donne $M_1 = (0, 1, 0, 1)^T$ *(note : la diapositive 31 imprime par coquille $M_0$ au lieu de $M_1$)*, puis $t_2$ donne $(1, 0, 1, 0)^T$, puis $t_1$ donne $(0, 1, 1, 0)^T$. Le vecteur caractéristique de $sigma = t_1 t_2 t_1$ est $S = (2, 1, 0)^T$, d'où directement :
  $ M' = mat(1; 0; 0; 1) + mat(-1, 1, 0; 1, -1, 0; 0, 1, -1; 0, -1, 1) mat(2; 1; 0) = mat(0; 1; 1; 0) $
]

=== Invariants structurels ($P$-invariants et $T$-invariants)

L'algèbre linéaire sur $C$ permet d'extraire des propriétés structurelles valables pour *tout* marquage accessible sans construire le graphe complet :

- *$P$-invariants (semi-flots de places)* : tout vecteur $w in ZZ^n backslash {0}$ tel que $w^T dot C = 0^T$ vérifie $w^T dot M = w^T dot M_0$ pour tout $M in "Reach"(M_0)$ (conservation pondérée de jetons). Sur l'exemple ci-dessus, $w_1 = (1, 1, 0, 0)^T$ et $w_2 = (0, 0, 1, 1)^T$ donnent :
  $ M(p_1) + M(p_2) = 1 quad "et" quad M(p_3) + M(p_4) = 1 $
- *$T$-invariants (semi-flots de transitions)* : tout vecteur $v in NN^m backslash {0}$ tel que $C dot v = 0$ correspond à un multi-ensemble de transitions ramenant au marquage de départ ($C dot S = 0$). Ici $v = (1, 1, 1)^T$ annule $C$ et correspond au cycle $t_2 t_1 t_3$ depuis $(0, 1, 0, 1)^T$.

#pitfall("Limites de l'équation d'état M' = M0 + C · S")[
  L'équation d'état est une condition *nécessaire* d'accessibilité, mais *non suffisante* :
  + Elle ignore l'ordre des franchissements : $S = (0, 0, 1)^T$ prédit $(1, 0, -1, 2)^T$ (négatif donc impossible), et certaines solutions entières positives restent irréalisables faute de jetons intermédiaires.
  + Elle masque les *boucles* ($"Pre"(p, t) = "Post"(p, t) > 0 ==> C(p, t) = 0$) : dans l'exemple, $C(p_2, t_3) = 0$ ne reflète pas le fait que $t_3$ exige un jeton en $p_2$.
]

== Graphe des marquages et propriétés comportementales

Un marquage $M$ est *accessible* depuis $M_0$ s'il existe une séquence $sigma$ telle que $M_0 [sigma chevron.r M$. L'ensemble des marquages accessibles est noté $M_0[ chevron.r = "Reach"(M_0)$.

#definition("Graphe des marquages G = (V, E)")[
  Construit par exploration depuis $M_0$, le graphe des marquages est le graphe orienté étiqueté $G = (V, E)$ où :
  - $V = "Reach"(M_0)$ est l'ensemble des marquages accessibles ;
  - $E subset.eq V times T times V$ contient un arc $M stretch(->)^t M'$ dès que $"Enabled"(M, t)$ et $M [t chevron.r M'$.
]

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 74pt)[
    #state-pill(48pt, 22pt, 62pt, 22pt, [(1, 0, 0, 1)], fill-col: rgb("#fff7ed"), stroke-col: rgb("#b45309"))
    #arrow-line(79pt, 22pt, 128pt, 22pt, color: rgb("#14365d"))
    #place(top + left, dx: 96pt, dy: 8pt, text(font: "Fira Code", size: 8pt, fill: rgb("#14365d"))[$t_1$])

    #state-pill(160pt, 22pt, 62pt, 22pt, [(0, 1, 0, 1)])
    #arrow-line(191pt, 22pt, 240pt, 22pt, color: rgb("#14365d"))
    #place(top + left, dx: 208pt, dy: 8pt, text(font: "Fira Code", size: 8pt, fill: rgb("#14365d"))[$t_2$])

    #state-pill(272pt, 22pt, 62pt, 22pt, [(1, 0, 1, 0)])
    #arrow-line(303pt, 22pt, 352pt, 22pt, color: rgb("#14365d"))
    #place(top + left, dx: 320pt, dy: 8pt, text(font: "Fira Code", size: 8pt, fill: rgb("#14365d"))[$t_1$])

    #state-pill(384pt, 22pt, 62pt, 22pt, [(0, 1, 1, 0)])

    // Arc retour t3 vers (0, 1, 0, 1)
    #place(top + left, line(start: (384pt, 33pt), end: (384pt, 56pt), stroke: 1.1pt + rgb("#1f6f4a")))
    #place(top + left, line(start: (384pt, 56pt), end: (160pt, 56pt), stroke: 1.1pt + rgb("#1f6f4a")))
    #arrow-line(160pt, 56pt, 160pt, 33pt, color: rgb("#1f6f4a"))
    #place(top + left, dx: 262pt, dy: 58pt, text(font: "Fira Code", size: 8.5pt, fill: rgb("#1f6f4a"))[$t_3$ (cycle)])
  ],
  caption: [Graphe des marquages $G = (V, E)$ de l'exemple du cours (diapositive 34). Une fois $t_1$ franchie, le système boucle entre trois états sans jamais pouvoir revenir à $M_0 = (1, 0, 0, 1)$.],
)

=== Synthèse des sept propriétés vérifiées sur le graphe des marquages

#figure(
  table(
    columns: (19%, 34%, 25%, 22%),
    inset: 6pt,
    fill: (_, y) => if y == 0 { rgb("#14365d") } else if calc.odd(y) { rgb("#f8fafc") } else { white },
    stroke: 0.5pt + luma(200),
    table.header(
      text(fill: white, weight: "bold", font: "Fira Sans")[Propriété],
      text(fill: white, weight: "bold", font: "Fira Sans")[Formulation formelle],
      text(fill: white, weight: "bold", font: "Fira Sans")[Intérêt pratique],
      text(fill: white, weight: "bold", font: "Fira Sans")[Verdict (ex. Fig. 4)],
    ),
    [*Accessibilité* \ (Reachability)],
    [$exists sigma, quad M_0 stretch(->)^sigma M$ \ (i.e. $M in "Reach"(M_0)$)],
    [Vérifier si un état souhaité ou erroné est atteignable.],
    [4 états accessibles ; $(1,1,0,0)$ inaccessible.],

    [*Bornitude* \ ($k$-borné)],
    [$exists k in NN, forall M in "Reach"(M_0), forall p in P, quad M(p) <= k$],
    [Garantir qu'aucune file ou ressource ne croît à l'infini (graphe fini).],
    [Borné ($k = 1$).],

    [*Sûreté* \ (Safeness)],
    [Réseau $1$-borné : \ $forall M in "Reach"(M_0), forall p in P, quad M(p) <= 1$],
    [Modéliser l'exclusion mutuelle (au plus un verrou actif).],
    [*Oui* (sûr).],

    [*Conservation*],
    [$exists w > 0, forall M in "Reach"(M_0), quad sum_(p in P) w_p M(p) = "cste"$ \ (ex. $M(P_"disp") + M(P_"conf") = K$)],
    [Vérifier qu'aucun jeton/place n'est créé ni perdu en cours de route.],
    [*Oui* ($sum M(p_i) = 2$).],

    [*Vivacité* \ (Liveness)],
    [$forall M in "Reach"(M_0), forall t in T, exists M' in "Reach"(M) :$ \ $"Enabled"(M', t)$],
    [Assurer que toute action reste indéfiniment réactivable.],
    [*Oui* (cycle $t_2 t_1 t_3$).],

    [*Blocage* \ (Deadlock)],
    [État $M$ tel que $forall t in T, quad not "Enabled"(M, t)$],
    [Détecter les impasses (sommets sans arc sortant dans $G$).],
    [*Aucun* blocage.],

    [*Réversibilité*],
    [$forall M in "Reach"(M_0), exists sigma, quad M stretch(->)^sigma M_0$],
    [Garantir la possibilité de réinitialiser le système à $M_0$.],
    [*Non réversible* ($M_0$ isolé après $t_1$).],
  ),
  caption: [Les sept propriétés analysées sur le graphe des marquages $G = (V, E)$, avec leur évaluation sur l'exemple à 4 places.],
)

#pitfall("Précisions de rédaction dans le support original")[
  - Diapositive 35 : « à partir de $M)$ » désigne $M_0$. Diapositive 39 : « vérer » pour « vérifier ».
  - Diapositive 38 : la capacité totale dans $M(P_"disponibles") + M(P_"confirmées") = C$ réutilise le symbole $C$ déjà attribué à la matrice d'incidence (nous notons $K$ cette capacité constante pour lever l'ambiguïté).
]

== Extensions des réseaux de Petri

Dans un réseau classique, les conditions d'entrée testent uniquement la *présence* de jetons ($M(p) >= "Pre"(p, t)$), les jetons sont anonymes et le temps n'est pas représenté. Cinq extensions répondent à ces limites :

=== L'arc inhibiteur (Test à zéro)

Comment modéliser `RejeterReservation`, qui ne doit s'exécuter que lorsqu'*il ne reste aucune place disponible* ($M(P_"disponibles") = 0$) ? Un réseau classique ne peut pas tester directement l'absence de jetons.

#definition("Arc inhibiteur")[
  Un *arc inhibiteur* relie une place $p$ à une transition $t$ par un trait terminé par un *petit cercle* (`---o`). Il autorise le franchissement de $t$ uniquement si $M(p) < s$ (usuellement seuil $s = 1$, soit $M(p) = 0$, dit *test à zéro*).
  - Si $M(p) >= 1$ : la transition $t$ est *bloquée*.
  - Si $M(p) = 0$ : la condition inhibitrice est *satisfaite*.
  - *Important* : un arc inhibiteur ne consomme *aucun* jeton lors du franchissement.
]

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 112pt)[
    #pn-place(65pt, 56pt, [PlacesDisponibles], tokens: 0, r: 16pt, label-dy: 20pt, fill-col: rgb("#fef2f2"), stroke-col: rgb("#991b1b"))
    #pn-place(65pt, 18pt, [DemandesEnAttente], tokens: 1, r: 14pt, label-dx: 84pt, label-dy: -5pt, fill-col: rgb("#fff7ed"), stroke-col: rgb("#b45309"))

    // Confirmer (arc normal)
    #pn-trans(245pt, 28pt, 14pt, 26pt, [Confirmer (bloqué si 0)], label-dx: 78pt, label-dy: -6pt, fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))
    #arrow-line(81pt, 52pt, 237pt, 32pt, color: rgb("#1f6f4a"))
    #place(top + left, dx: 138pt, dy: 28pt, text(font: "Fira Sans", size: 7.5pt, fill: rgb("#1f6f4a"))[exige >= 1 (consomme)])

    // Rejeter (arc inhibiteur)
    #pn-trans(245pt, 78pt, 14pt, 26pt, [Rejeter (actif ssi 0)], label-dx: 74pt, label-dy: -6pt, fill-col: rgb("#fef2f2"), stroke-col: rgb("#991b1b"))
    #arrow-line(81pt, 60pt, 238pt, 76pt, color: rgb("#991b1b"), head: "inhibitor")
    #place(top + left, dx: 126pt, dy: 74pt, text(font: "Fira Sans", size: 7.5pt, fill: rgb("#991b1b"))[arc inhibiteur = 0 (sans conso.)])

    // DemandesEnAttente -> les deux transitions
    #arrow-line(79pt, 18pt, 237pt, 24pt, color: rgb("#b45309"))
    #place(top + left, line(start: (79pt, 22pt), end: (185pt, 22pt), stroke: 1pt + rgb("#b45309")))
    #arrow-line(185pt, 22pt, 237pt, 72pt, color: rgb("#b45309"))
  ],
  caption: [Utilisation d'un arc inhibiteur : avec $0$ jeton dans `PlacesDisponibles`, `Confirmer` est bloquée et `Rejeter` devient franchissable.],
)

#figure(
  table(
    columns: (32%, 34%, 34%),
    inset: 6pt,
    fill: (_, y) => if y == 0 { rgb("#14365d") } else if calc.odd(y) { rgb("#f8fafc") } else { white },
    stroke: 0.5pt + luma(200),
    table.header(
      text(fill: white, weight: "bold", font: "Fira Sans")[Critère],
      text(fill: white, weight: "bold", font: "Fira Sans")[RdP classique],
      text(fill: white, weight: "bold", font: "Fira Sans")[RdP avec arc inhibiteur],
    ),
    [Tester la *présence* de jetons], [Oui ($M(p) >= "Pre"(p, t)$)], [Oui],
    [Tester l'*absence* (test à zéro)], [Pas directement], [Oui ($M(p) = 0$)],
    [Condition négative / blocage], [Complexe (places complémentaires)], [Direct et explicite],
    [Consommation de jetons], [Retire $"Pre"(p, t)$ jetons], [Aucune consommation sur l'arc inhibiteur],
  ),
  caption: [Comparaison entre réseau de Petri classique et réseau avec arcs inhibiteurs (diapositives 52 et 54).],
)

=== Autres extensions de modélisation

#figure(
  table(
    columns: (24%, 24%, 26%, 26%),
    inset: 6pt,
    fill: (_, y) => if y == 0 { rgb("#14365d") } else if calc.odd(y) { rgb("#f8fafc") } else { white },
    stroke: 0.5pt + luma(200),
    table.header(
      text(fill: white, weight: "bold", font: "Fira Sans")[Extension],
      text(fill: white, weight: "bold", font: "Fira Sans")[Limite levée],
      text(fill: white, weight: "bold", font: "Fira Sans")[Mécanisme ajouté],
      text(fill: white, weight: "bold", font: "Fira Sans")[Application au projet],
    ),
    [*Arcs inhibiteurs*],
    [Pas de test à zéro direct],
    [Arc à terminaison circulaire testant $M(p) = 0$],
    [Rejeter une demande quand `PlacesDisponibles` $= 0$.],

    [*RdP colorés* (CPN)],
    [Jetons indistinguables],
    [Jetons typés porteurs de valeurs / identifiants],
    [Suivre individuellement les demandes des utilisateurs $A, B, C$ dans une seule place.],

    [*RdP temporels* (Timed)],
    [Pas de notion de durée],
    [Temporisations, délais d'attente et échéances],
    [Libérer automatiquement une réservation non confirmée après 10 minutes.],

    [*RdP stochastiques*],
    [Pas de loi probabiliste],
    [Durées ou transitions aléatoires],
    [Évaluer temps moyen de traitement, taux d'abandon et risque de surcharge.],

    [*RdP hiérarchiques*],
    [Modèles plats illisibles],
    [Décomposition modulaire en sous-réseaux],
    [Séparer : demandes, places disponibles, confirmations, annulations.],
  ),
  caption: [Panorama des extensions des réseaux de Petri face aux besoins de modélisation (diapositive 53).],
)

== Références du chapitre

- Boukala, Mohand Cherif. *Vérification formelle*, support de cours, 9 février 2024.
- Winskel, G., & Nielsen, M. (1995). *Models for Concurrency*. In S. Abramsky, D. M. Gabbay, & T. S. E. Maibaum (Eds.), *Handbook of Logic in Computer Science*, Vol. 4, Oxford University Press.
