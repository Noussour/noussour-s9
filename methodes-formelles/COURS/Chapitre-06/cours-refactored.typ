#set document(
  title: "Chapitre 6 — Logiques temporelles et technique de model-checking (Version structurée)",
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
      Chapitre 6 — Logiques temporelles et Model Checking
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
  v(0.5em)
  block(above: 0.7em, below: 0.4em)[#it]
}

#show heading.where(level: 3): it => {
  set text(font: "Fira Sans", size: 1.02em, weight: "bold", fill: rgb("#2c5f8a"))
  block(above: 0.5em, below: 0.3em)[#it]
}

#set list(indent: 1em, body-indent: 0.5em, spacing: 0.55em)
#set enum(indent: 1em, body-indent: 0.5em, spacing: 0.55em)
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

#let arrow-vec(x1, y1, x2, y2, color: luma(60), stroke-w: 1.1pt) = {
  let dx = x2 - x1
  let dy = y2 - y1
  let len = calc.sqrt(calc.pow(dx / 1pt, 2) + calc.pow(dy / 1pt, 2))
  let ux = (dx / 1pt) / len
  let uy = (dy / 1pt) / len
  let px = -uy
  let py = ux
  let ex = x2 - ux * 5pt
  let ey = y2 - uy * 5pt
  place(top + left, line(start: (x1, y1), end: (ex, ey), stroke: stroke-w + color))
  place(
    top + left,
    polygon(
      fill: color,
      (x2, y2),
      (x2 - ux * 6.5pt + px * 3pt, y2 - uy * 6.5pt + py * 3pt),
      (x2 - ux * 6.5pt - px * 3pt, y2 - uy * 6.5pt - py * 3pt),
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
          #text(size: 7.6pt, fill: luma(70))[#subtitle]
        ]
      ]
    ],
  )
}

#let state-circle(x, y, r, label, props: none, fill-col: rgb("#f0f5fa"), stroke-col: rgb("#1a4a7a")) = {
  place(
    top + left,
    dx: x - r,
    dy: y - r,
    circle(radius: r, fill: fill-col, stroke: 1.3pt + stroke-col)[
      #align(center + horizon)[
        #text(font: "Fira Sans", weight: "bold", size: 8.5pt, fill: stroke-col)[#label]
      ]
    ],
  )
  if props != none {
    place(top + left, dx: x - 48pt, dy: y + r + 2pt, box(width: 96pt)[
      #align(center)[#text(size: 7.2pt, fill: luma(80))[#props]]
    ])
  }
}

= Chapitre 6 — Logiques temporelles et technique de model-checking

#text(font: "Fira Sans", size: 9.5pt, fill: luma(90))[
  Support synthétique & visuel · Méthodes formelles pour le génie logiciel (USTHB · 5e année GL) · D'après le cours de Dr F. Z. Mekahlia
]

#pitfall("Repères sur le support original")[
  - Le document Classroom est classé en *Chapitre 06* (après les réseaux de Petri), bien que sa page de couverture mentionne *Chapter 5*.
  - Quelques coquilles typographiques des diapositives originales (diapos 29, 51, 55 et 88) sont corrigées et signalées explicitement dans les encadrés ci-dessous.
]

== Pourquoi les logiques temporelles ?

Les réseaux de Petri (Chapitre 5) permettent de modéliser les états, les transitions et les marquages accessibles d'un système concurrent. Toutefois, savoir qu'une transition est *activable* ne suffit pas à garantir qu'elle sera *effectivement exécutée* sur toute exécution future.

#definition("Logique temporelle")[
  Formalisme logique permettant d'exprimer et de vérifier des propriétés portant sur l'*évolution dynamique* d'un système au cours de ses exécutions, à l'aide d'opérateurs raisonnant sur l'ordre relatif des états (futur ou passé).
]

#example-box("Fil rouge : réservation avec 1 place disponible (U1, U2, U3)")[
  Une seule place est disponible. Initialement, $U_1$ a sa réservation confirmée et $U_2$ est en attente. Lorsque $U_1$ annule sa réservation (`Annuler_Reservation`), le jeton retourne dans `Places_Disponibles` puis `Confirmer_U2` devient franchissable.
  - *Question clé* : le modèle *garantit-il* que $U_2$ sera servi, ou autorise-t-il un scénario où $U_2$ attend indéfiniment (par exemple si une nouvelle demande $U_3$ lui passe devant) ?
  - *Exigence formelle en LTL* :
    $ G((mono("Annulation")_(U_1) and mono("Attente")_(U_2)) -> F(mono("Confirmation")_(U_2))) $
]

=== Les quatre contraintes métier à vérifier

#figure(
  table(
    columns: (20%, 16%, 34%, 30%),
    inset: 6.5pt,
    fill: (_, y) => if y == 0 { rgb("#14365d") } else if calc.odd(y) { rgb("#f8fafc") } else { white },
    stroke: 0.5pt + luma(200),
    table.header(
      text(fill: white, weight: "bold", font: "Fira Sans")[Contrainte],
      text(fill: white, weight: "bold", font: "Fira Sans")[Classe],
      text(fill: white, weight: "bold", font: "Fira Sans")[Énoncé métier],
      text(fill: white, weight: "bold", font: "Fira Sans")[Intérêt de la vérification],
    ),
    [*C1 : Absence de double réservation*], [Sûreté], [Deux utilisateurs n'obtiennent jamais simultanément la même place.], [Exclusion mutuelle sur la ressource.],
    [*C2 : Réattribution après annulation*], [Vivacité], [Si $U_1$ annule alors que $U_2$ attend, $U_2$ finit par être confirmé.], [Empêche la famine de $U_2$.],
    [*C3 : Conservation de la place*], [Sûreté / Vivacité], [Après annulation, la place redevient disponible ou est attribuée.], [Détecte la perte de jeton lors d'une annulation.],
    [*C4 : Traitement des demandes*], [Vivacité globale], [Toute demande finit par être traitée (pas d'attente infinie).], [Peut échouer sans règle de priorité / équité.],
  ),
  caption: [Les quatre exigences du système de réservation et leur classification temporelle.],
)

#grid(
  columns: (1fr, 1fr),
  gutter: 10pt,
  callout("Réseaux de Petri vs. Logiques temporelles", rgb("#1a4a7a"), rgb("#f0f5fa"))[
    - *RdP ordinaires* : représentent le modèle (états, transitions, marquages accessibles, blocages, conflits).
    - *Logiques temporelles* : spécifient les propriétés attendues sur les *chemins d'exécution* et les obligations futures, vérifiables par *Model Checking*.
  ],
  callout("Temps qualitatif vs. temps métrique", rgb("#4b2e83"), rgb("#f5f2fa"))[
    - *LTL et CTL classiques* : expriment l'*ordre* des événements ($s_1 -> s_2 -> s_3$, « finalement »).
    - *Délais chiffrés* (« en moins de 5 min ») : requièrent une logique temporelle *métrique* ou un modèle *temporisé* (ex. RdP temporisé).
  ],
)

== Structures de Kripke et chemins d'exécution

Pour vérifier une formule LTL ou CTL, le système est représenté par une *structure de Kripke* mettant explicitement en évidence les propositions atomiques vraies dans chaque état.

#formal("Définition formelle — Structure de Kripke")[
  Une structure de Kripke est un quintuplet $K = (S, S_0, R, "AP", L)$ où :
  - $S$ est un ensemble fini (non vide) d'*états* ;
  - $S_0 subset.eq S$ est l'ensemble des *états initiaux* ;
  - $R subset.eq S times S$ est la *relation de transition* (totale : tout état $s in S$ possède au moins un successeur $s'$ tel que $(s, s') in R$) ;
  - $"AP"$ est l'ensemble fini des *propositions atomiques* ;
  - $L : S -> 2^("AP")$ est la *fonction d'étiquetage* associant à chaque état $s$ l'ensemble des propositions atomiques vraies en $s$.
]

#definition("Chemin (exécution) infini")[
  Un *chemin* (ou exécution) issu d'un état $s_0 in S$ dans $K$ est une séquence infinie d'états :
  $ sigma = s_0, s_1, s_2, dots quad "telle que" quad forall i >= 0, (s_i, s_(i+1)) in R $
  On note $sigma[i] = s_i$ l'état à l'indice $i$, et $sigma^i = s_i, s_(i+1), dots$ le suffixe commençant à la position $i$.
]

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 152pt)[
    // s0 init arrow
    #arrow-h(190pt, 222pt, 26pt, color: rgb("#1a4a7a"))
    #place(top + left, dx: 165pt, dy: 20pt, text(size: 7.5pt, fill: rgb("#1a4a7a"))[init])

    // Nodes
    #state-circle(240pt, 26pt, 15pt, [$s_0$], fill-col: rgb("#f0f5fa"), stroke-col: rgb("#1a4a7a"))
    #place(top + left, dx: 262pt, dy: 20pt, text(size: 7.4pt, fill: luma(75))[Annul\_U1, Att\_U2])

    #state-circle(145pt, 78pt, 15pt, [$s_1$], fill-col: rgb("#f0f5fa"), stroke-col: rgb("#1a4a7a"))
    #place(top + left, dx: 38pt, dy: 72pt, box(width: 88pt)[#align(right)[#text(size: 7.4pt, fill: luma(75))[Branche 1 · Att\_U2]]])

    #state-circle(345pt, 78pt, 15pt, [$s_2$], fill-col: rgb("#f0f5fa"), stroke-col: rgb("#1a4a7a"))
    #place(top + left, dx: 365pt, dy: 72pt, text(size: 7.4pt, fill: luma(75))[Branche 2])

    #state-circle(85pt, 126pt, 15pt, [$s_3$], props: [Conf\_U2 ✓], fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))
    #state-circle(210pt, 126pt, 15pt, [$s_4$], props: [Att\_U2 (boucle) ✗], fill-col: rgb("#fef2f2"), stroke-col: rgb("#991b1b"))
    #state-circle(345pt, 126pt, 15pt, [$s_5$], props: [Autre évolution], fill-col: rgb("#f8fafc"), stroke-col: luma(100))

    // Transitions
    #arrow-vec(226pt, 34pt, 159pt, 69pt, color: rgb("#1a4a7a"))
    #arrow-vec(254pt, 34pt, 331pt, 69pt, color: rgb("#1a4a7a"))
    #arrow-vec(133pt, 87pt, 98pt, 116pt, color: rgb("#1f6f4a"))
    #arrow-vec(157pt, 87pt, 197pt, 116pt, color: rgb("#991b1b"))
    #arrow-vec(345pt, 93pt, 345pt, 111pt, color: luma(100))
  ],
  caption: [Structure de Kripke illustrant le scénario d'annulation (diapositive 60) : depuis $s_0$, la branche $s_1 -> s_3$ confirme $U_2$, tandis que $s_1 -> s_4$ laisse $U_2$ en attente.],
)

#pitfall("Corrections de notation sur les structures de Kripke (diapos 55 et 88)")[
  - La diapositive 55 écrit $K = (S, s_0, R, "AP", L,)$ (avec une virgule finale parasite) tout en décrivant $s_0$ comme l'*ensemble* des états initiaux : on note rigoureusement $S_0 subset.eq S$ pour un ensemble d'états initiaux, ou $s_0 in S$ pour un état initial unique.
  - De même, la diapositive 88 écrit $S_0 in [phi.alt]_T$ pour « tous les états initiaux satisfont $phi.alt$ » : en notation ensembliste, la condition exacte est $S_0 subset.eq bracket.l.stroked phi.alt bracket.r.stroked_T$ (ou $s_0 in bracket.l.stroked phi.alt bracket.r.stroked_T$ si $S_0 = {s_0}$).
]

== Logique Temporelle Linéaire (LTL)

En *LTL* (*Linear Temporal Logic*), le temps est une *séquence linéaire infinie* d'états $sigma = s_0 -> s_1 -> s_2 -> dots$. Une formule LTL est interprétée sur *une trace à la fois* ; en vérification de modèle ($M attach(models, br: "LTL") phi.alt$), on vérifie que *toutes les exécutions* issues de $S_0$ satisfont $phi.alt$.

=== Syntaxe de LTL

#formal("Grammaire BNF des formules LTL")[
  À partir des propositions atomiques $p in "AP"$, une formule LTL $phi.alt$ est définie inductivement par :
  $ phi.alt ::= top | bot | p | not phi.alt | phi.alt_1 and phi.alt_2 | phi.alt_1 or phi.alt_2 | phi.alt_1 -> phi.alt_2 | X phi.alt | F phi.alt | G phi.alt | phi.alt_1 U phi.alt_2 $
  On ajoute fréquemment les opérateurs duaux dérivés *Release* ($R$) et *Weak Until* ($W$) :
  $ phi.alt_1 R phi.alt_2 equiv not(not phi.alt_1 U not phi.alt_2), quad quad phi.alt_1 W phi.alt_2 equiv (phi.alt_1 U phi.alt_2) or G phi.alt_1 $
]

=== Sémantique de LTL

La relation de satisfaction $sigma, i models phi.alt$ signifie que la formule $phi.alt$ est vraie à la position $i >= 0$ de l'exécution $sigma = s_0, s_1, s_2, dots$ (et on écrit $sigma models phi.alt$ lorsque $sigma, 0 models phi.alt$).

#figure(
  table(
    columns: (24%, 44%, 32%),
    inset: 6pt,
    fill: (_, y) => if y == 0 { rgb("#14365d") } else if calc.odd(y) { rgb("#f8fafc") } else { white },
    stroke: 0.5pt + luma(200),
    table.header(
      text(fill: white, weight: "bold", font: "Fira Sans")[Formule],
      text(fill: white, weight: "bold", font: "Fira Sans")[Sémantique formelle ($sigma, i models dots$)],
      text(fill: white, weight: "bold", font: "Fira Sans")[Lecture intuitive],
    ),
    [$sigma, i models p$], [$p in L(sigma[i])$], [$p$ est vraie à la position $i$.],
    [$sigma, i models not phi.alt$], [$sigma, i tack.rr.not phi.alt$], [Négation à la position $i$.],
    [$sigma, i models phi.alt and psi$], [$sigma, i models phi.alt "et" sigma, i models psi$], [Conjonction à la position $i$.],
    [$sigma, i models X phi.alt$], [$sigma, i + 1 models phi.alt$], [*Next* : vraie à l'état suivant ($i+1$).],
    [$sigma, i models F phi.alt$], [$exists j >= i, thin sigma, j models phi.alt$], [*Eventually* : vraie en $i$ ou plus tard.],
    [$sigma, i models G phi.alt$], [$forall j >= i, thin sigma, j models phi.alt$], [*Globally* : vraie en $i$ et toujours après.],
    [$sigma, i models phi.alt U psi$], [$exists j >= i, thin (sigma, j models psi "et" forall k in [i, j), thin sigma, k models phi.alt)$], [*Until* : $phi.alt$ tient jusqu'à ce que $psi$ soit vraie (et $psi$ *doit* survenir).],
    [$sigma, i models phi.alt R psi$], [$forall j >= i, thin (sigma, j models psi "ou" exists k in [i, j), thin sigma, k models phi.alt)$], [*Release* : $psi$ reste vraie tant que $phi.alt$ ne la libère pas.],
  ),
  caption: [Sémantique inductive complète des formules LTL sur une exécution $sigma$ à l'instant $i$.],
)

#pitfall("Coquille corrigée dans la sémantique de Until (diapo 29)")[
  Le tableau de la diapositive 29 indique « $sigma, i models p U q$ : $p$ devient vraie et $p$ reste vraie jusqu'à cette position ». Il s'agit d'une coquille : c'est bien *$q$* qui devient vraie à une position $j >= i$, tandis que *$p$* reste vraie sur toutes les positions précédentes $i, i+1, dots, j-1$. Notez également que $F phi.alt equiv top U phi.alt$ et $G phi.alt equiv not F not phi.alt$.
]

=== Familles de propriétés exprimables en LTL

- *Sûreté (Safety)* : un état indésirable ne survient jamais : $G(not p)$ (ex. $G(not "double_reservation")$).
- *Vivacité (Liveness)* : un événement attendu finit par arriver : $F p$, ou en réponse à un déclencheur : $G("req" -> F "rep")$.
- *Équité (Fairness)* : récurrence infinie $G F p$ (« $p$ se produit infiniment souvent ») et persistance $F G p$ (« à partir d'un certain rang, $p$ reste toujours vraie »).

== Logique Temporelle Arborescente (CTL)

Contrairement à LTL, *CTL* (*Computation Tree Logic*) raisonne sur l'*arbre infini des calculs* obtenu en déroulant la structure de Kripke depuis un état. À chaque état, un système non déterministe peut admettre plusieurs successeurs.

#definition("Rôle des quantificateurs de chemins")[
  CTL sépare la *capacité* (ce que le système *peut* faire sur au moins un scénario) de la *garantie* (ce qu'il est *obligé* de faire sur tous les scénarios) :
  - $A$ (noté $forall$ dans le support) : *All paths* — la formule de chemin est vraie sur *tous* les chemins issus de l'état.
  - $E$ (noté $exists$ dans le support) : *Exists a path* — il existe *au moins un* chemin issu de l'état qui satisfait la formule.
]

=== Syntaxe à deux niveaux : formules d'état vs. formules de chemin

#formal("Grammaire BNF de CTL")[
  Une formule CTL est une *formule d'état* $Phi$ construite en alternant obligatoirement un quantificateur de chemin ($A$/$E$) et un opérateur temporel ($X, F, G, U$) :
  $ Phi &::= top | bot | p | not Phi | Phi_1 and Phi_2 | Phi_1 or Phi_2 | Phi_1 -> Phi_2 | A Psi | E Psi \
    Psi &::= X Phi | F Phi | G Phi | Phi_1 U Phi_2 $
  *Correspondance de notations* : $forall X equiv A X$, $exists X equiv E X$, $forall F equiv A F$, $exists F equiv E F$, $forall G equiv A G$, $exists G equiv E G$, $forall [phi.alt U psi] equiv A[phi.alt U psi]$, $exists [phi.alt U psi] equiv E[phi.alt U psi]$.
]

#pitfall("Formules mal formées en CTL et coquille de la diapo 51")[
  - En CTL pur, chaque opérateur temporel doit être immédiatement précédé de $A$ ou $E$ : des expressions comme $F G p$ ou $A(X p and F q)$ appartiennent à *CTL\**, pas à CTL.
  - Sur la diapositive 51, la définition de $exists [phi.alt U mu]$ mentionne « jusqu'à ce que $psi$ devienne vraie » : les deux symboles $mu$ et $psi$ désignent la même sous-formule cible. Comme en LTL, *Until* exige que $mu$ devienne effectivement vraie.
]

=== Sémantique des huit opérateurs CTL

On note $K, s models Phi$ (ou $s models Phi$) le fait que l'état $s$ satisfasse la formule d'état $Phi$, et $"Chemins"(s)$ l'ensemble des chemins infinis $sigma = s_0, s_1, dots$ tels que $s_0 = s$.

#figure(
  table(
    columns: (18%, 46%, 36%),
    inset: 5.5pt,
    fill: (_, y) => if y == 0 { rgb("#14365d") } else if calc.odd(y) { rgb("#f8fafc") } else { white },
    stroke: 0.5pt + luma(200),
    table.header(
      text(fill: white, weight: "bold", font: "Fira Sans")[Opérateur],
      text(fill: white, weight: "bold", font: "Fira Sans")[Définition sémantique ($K, s models dots$)],
      text(fill: white, weight: "bold", font: "Fira Sans")[Exemple (réservation)],
    ),
    [$E X phi.alt$ ($exists X phi.alt$)], [$exists sigma in "Chemins"(s), thin sigma[1] models phi.alt$], [Un successeur direct confirme $U_2$.],
    [$A X phi.alt$ ($forall X phi.alt$)], [$forall sigma in "Chemins"(s), thin sigma[1] models phi.alt$], [Tous les successeurs directs respectent $not "double_res"$.],
    [$E F phi.alt$ ($exists F phi.alt$)], [$exists sigma in "Chemins"(s), thin exists j >= 0, thin sigma[j] models phi.alt$], [$exists F "Conf"_(U_2)$ : $U_2$ *peut* finir par être confirmé.],
    [$A F phi.alt$ ($forall F phi.alt$)], [$forall sigma in "Chemins"(s), thin exists j >= 0, thin sigma[j] models phi.alt$], [$forall F "Conf"_(U_2)$ : $U_2$ est *toujours* confirmé à terme.],
    [$E G phi.alt$ ($exists G phi.alt$)], [$exists sigma in "Chemins"(s), thin forall j >= 0, thin sigma[j] models phi.alt$], [Il existe une exécution où $U_2$ reste bloqué.],
    [$A G phi.alt$ ($forall G phi.alt$)], [$forall sigma in "Chemins"(s), thin forall j >= 0, thin sigma[j] models phi.alt$], [$forall G not "double_res"$ : invariant global de sûreté.],
    [$E[phi.alt U mu]$], [$exists sigma in "Chemins"(s), thin exists j >= 0, thin (sigma[j] models mu and forall k < j, thin sigma[k] models phi.alt)$], [Une branche maintient $"Att"_(U_2)$ jusqu'à $"Conf"_(U_2)$.],
    [$A[phi.alt U mu]$], [$forall sigma in "Chemins"(s), thin exists j >= 0, thin (sigma[j] models mu and forall k < j, thin sigma[k] models phi.alt)$], [Sur *toutes* les branches, $U_2$ attend jusqu'à sa confirmation.],
  ),
  caption: [Sémantique formelle des huit paires temporelles de CTL.],
)

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 118pt)[
    // EF vs AF
    #diagram-node(0pt, 4pt, 238pt, 108pt, "", fill-col: rgb("#f8fafc"), stroke-col: luma(200))
    #place(top + left, dx: 8pt, dy: 9pt, text(font: "Fira Sans", weight: "bold", size: 8.5pt, fill: rgb("#1a4a7a"))[$E F phi.alt$ vs. $A F phi.alt$ (atteignabilité future)])
    // Tree EF
    #state-circle(45pt, 40pt, 9pt, [$s_0$], fill-col: white, stroke-col: rgb("#1a4a7a"))
    #state-circle(22pt, 78pt, 9pt, [$phi.alt$], fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))
    #state-circle(68pt, 78pt, 9pt, [$not$], fill-col: rgb("#fef2f2"), stroke-col: rgb("#991b1b"))
    #arrow-vec(39pt, 47pt, 27pt, 70pt, color: rgb("#1f6f4a"))
    #arrow-vec(51pt, 47pt, 63pt, 70pt, color: rgb("#991b1b"))
    #place(top + left, dx: 12pt, dy: 93pt, text(size: 7.5pt, fill: rgb("#1f6f4a"))[$E F phi.alt$ ✓ · $A F phi.alt$ ✗])

    // Tree AF
    #state-circle(170pt, 40pt, 9pt, [$s_0$], fill-col: white, stroke-col: rgb("#1a4a7a"))
    #state-circle(147pt, 78pt, 9pt, [$phi.alt$], fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))
    #state-circle(193pt, 78pt, 9pt, [$phi.alt$], fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))
    #arrow-vec(164pt, 47pt, 152pt, 70pt, color: rgb("#1f6f4a"))
    #arrow-vec(176pt, 47pt, 188pt, 70pt, color: rgb("#1f6f4a"))
    #place(top + left, dx: 140pt, dy: 93pt, text(size: 7.5pt, fill: rgb("#1f6f4a"))[$A F phi.alt$ ✓ (tous chemins)])

    // EG vs AG
    #diagram-node(252pt, 4pt, 238pt, 108pt, "", fill-col: rgb("#f8fafc"), stroke-col: luma(200))
    #place(top + left, dx: 260pt, dy: 9pt, text(font: "Fira Sans", weight: "bold", size: 8.5pt, fill: rgb("#4b2e83"))[$E G phi.alt$ vs. $A G phi.alt$ (invariance)])
    // Tree EG
    #state-circle(297pt, 40pt, 9pt, [$phi.alt$], fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))
    #state-circle(274pt, 78pt, 9pt, [$phi.alt$], fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))
    #state-circle(320pt, 78pt, 9pt, [$not$], fill-col: rgb("#fef2f2"), stroke-col: rgb("#991b1b"))
    #arrow-vec(291pt, 47pt, 279pt, 70pt, color: rgb("#1f6f4a"))
    #arrow-vec(303pt, 47pt, 315pt, 70pt, color: rgb("#991b1b"))
    #place(top + left, dx: 264pt, dy: 93pt, text(size: 7.5pt, fill: rgb("#4b2e83"))[$E G phi.alt$ ✓ · $A G phi.alt$ ✗])

    // Tree AG
    #state-circle(422pt, 40pt, 9pt, [$phi.alt$], fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))
    #state-circle(399pt, 78pt, 9pt, [$phi.alt$], fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))
    #state-circle(445pt, 78pt, 9pt, [$phi.alt$], fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))
    #arrow-vec(416pt, 47pt, 404pt, 70pt, color: rgb("#1f6f4a"))
    #arrow-vec(428pt, 47pt, 440pt, 70pt, color: rgb("#1f6f4a"))
    #place(top + left, dx: 392pt, dy: 93pt, text(size: 7.5pt, fill: rgb("#1f6f4a"))[$A G phi.alt$ ✓ (partout)])
  ],
  caption: [Lecture arborescente de CTL : $E F$ / $A F$ garantissent une atteinte éventuelle, $E G$ / $A G$ une invariance le long d'un ou de tous les chemins.],
)

== LTL vs. CTL : modèles de temps et pouvoir d'expression

#figure(
  image("figures/ltl-vs-ctl-model-checking.png", width: 100%, alt: "Comparaison visuelle entre LTL (séquences linéaires d'états), CTL (arbre de calcul avec quantificateurs A et E) et le pipeline de Model Checking M, s0 |= phi"),
  caption: [Comparaison conceptuelle : interprétation linéaire (LTL), arbre de calcul (CTL) et architecture de vérification $M, s_0 models phi.alt$.],
)

=== Incomparabilité d'expressivité entre LTL et CTL

LTL et CTL ont des pouvoirs d'expression *incomparables* (aucune des deux logiques n'englobe l'autre ; toutes deux sont des sous-ensembles stricts de *CTL\**) :

#grid(
  columns: (1fr, 1fr),
  gutter: 10pt,
  formal("Exprimable en LTL mais pas en CTL")[
    - *Persistance* $F G p$ (« sur toute exécution, $p$ finit par rester toujours vraie »).
    - Attention : la formule CTL $A F\, A G\, p$ est *strictement plus forte* que $F G\, p$ ! Sur un système où une boucle peut sans cesse retarder l'entrée dans la zone où $G p$ vaut, $F G p$ peut être vraie sur toute trace sans que $A F\, A G\, p$ ne soit satisfaite.
  ],
  formal("Exprimable en CTL mais pas en LTL")[
    - *Réinitialisabilité* $A G\, E F\, p$ (« depuis tout état accessible, il existe toujours un chemin permettant de revenir à $p$ »).
    - Comme LTL ne possède aucun quantificateur existentiel $E$ sur les futurs alternatifs, elle ne peut pas exprimer la *possibilité* d'un retour depuis chaque état.
  ],
)

#figure(
  table(
    columns: (22%, 39%, 39%),
    inset: 6pt,
    fill: (_, y) => if y == 0 { rgb("#14365d") } else if calc.odd(y) { rgb("#f8fafc") } else { white },
    stroke: 0.5pt + luma(200),
    table.header(
      text(fill: white, weight: "bold", font: "Fira Sans")[Critère],
      text(fill: white, weight: "bold", font: "Fira Sans")[LTL],
      text(fill: white, weight: "bold", font: "Fira Sans")[CTL],
    ),
    [*Modèle de temps*], [Linéaire : séquences infinies $sigma = s_0, s_1, dots$], [Arborescent : arbre des exécutions depuis $s_0$],
    [*Quantificateurs*], [Implicite : $M models phi.alt <==> forall sigma, sigma models phi.alt$], [Explicites : $A$ ($forall$) et $E$ ($exists$) devant $X, F, G, U$],
    [*Opérateurs*], [$X, F, G, U$ (et $R, W$) librement imbriqués], [Paires obligatoires ${A, E} times {X, F, G, U}$],
    [*Équité intégrée*], [Directe ($G F p -> F q$)], [Nécessite un opérateur ou contrainte dédiée (Fair CTL)],
    [*Algorithme type*], [Automate de Büchi + modèles ultimement périodiques], [Algorithme d'étiquetage par points fixes],
    [*Complexité combinée*], [PSPACE-complet], [P-complet : $O(|R| dot |phi.alt|)$],
  ),
  caption: [Synthèse comparative entre LTL et CTL (d'après les diapositives 52, 81 et 97).],
)

== Technique et algorithmes de Model Checking

Le *Model Checking* décide automatiquement si un modèle de transitions fini $M$ satisfait une spécification temporelle $phi.alt$, noté $M models phi.alt$.

=== Problèmes de décision et workflow

#grid(
  columns: (1fr, 1fr, 1fr),
  gutter: 8pt,
  callout("1. Satisfiabilité (SAT φ)", rgb("#1a4a7a"), rgb("#f0f5fa"))[
    Existe-t-il *au moins un* modèle dans lequel $phi.alt$ est vraie ?
  ],
  callout("2. Validité (⊨ φ)", rgb("#4b2e83"), rgb("#f5f2fa"))[
    La formule $phi.alt$ est-elle vraie dans *tous* les modèles ?
  ],
  callout("3. Model Checking (M ⊨ φ)", rgb("#1f6f4a"), rgb("#eff8f3"))[
    Le modèle *donné* $M$ satisfait-il la propriété $phi.alt$ ?
  ],
)

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 64pt)[
    #diagram-node(0pt, 8pt, 80pt, 46pt, "1. Modélisation", subtitle: [Kripke $M$])
    #arrow-h(80pt, 94pt, 31pt)
    #diagram-node(94pt, 8pt, 86pt, 46pt, "2. Spécification", subtitle: [Formule $phi.alt$], fill-col: rgb("#f5f2fa"), stroke-col: rgb("#4b2e83"))
    #arrow-h(180pt, 194pt, 31pt)
    #diagram-node(194pt, 8pt, 88pt, 46pt, "3. Algorithme", subtitle: "Büchi / Étiquetage", fill-col: rgb("#fff7ed"), stroke-col: rgb("#b45309"))
    #arrow-h(282pt, 296pt, 31pt)
    #diagram-node(296pt, 8pt, 82pt, 46pt, "4. Verdict", subtitle: [$M models phi.alt$ ou $tack.rr.not$], fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))
    #arrow-h(378pt, 392pt, 31pt)
    #diagram-node(392pt, 8pt, 82pt, 46pt, "5. Contre-ex.", subtitle: "Correction", fill-col: rgb("#fef2f2"), stroke-col: rgb("#991b1b"))
  ],
  caption: [Les cinq étapes du processus général de Model Checking (diapositive 68).],
)

=== Model Checking de LTL : modèles ultimement périodiques & automates de Büchi

Même si une structure de Kripke finie engendre une infinité d'exécutions, la vérification LTL reste décidable grâce à deux propriétés fondamentales :

#definition("Modèles ultimement périodiques et approche par automates")[
  1. *Propriété des modèles ultimement périodiques* : toute formule LTL satisfiable admet un modèle de la forme $u dot v^omega$ (un *préfixe fini* $u$ suivi d'une *boucle* $v$ répétée indéfiniment, dit « lasso »). On distingue le Model Checking *d'un chemin* (étiquetage des sous-formules sur $u dot v^omega$), *existentiel* ($exists sigma, sigma models phi.alt$) et *universel* ($forall sigma, sigma models phi.alt$).
  2. *Méthode par automate de Büchi* : pour décider $M attach(models, br: "LTL") phi.alt$, on construit un automate de Büchi $cal(A)_(not phi.alt)$ reconnaissant les traces qui *violent* $phi.alt$, on forme le produit synchrone $M times cal(A)_(not phi.alt)$, puis on teste si le langage accepté est vide. Tout chemin acceptant fournit directement un *contre-exemple* en lasso.
]

*Complexité* : le Model Checking de LTL sur les systèmes finis est *PSPACE-complet* en complexité combinée, car la taille de l'automate $cal(A)_(not phi.alt)$ peut croître exponentiellement avec $|phi.alt|$ ($2^(O(|phi.alt|))$), alors qu'elle reste linéaire en $|M|$ à formule fixée.

=== Model Checking de CTL : algorithme d'étiquetage (*Labelling Algorithm*)

Pour CTL, l'algorithme fondamental procède *bottom-up* sur l'arbre syntaxique de la formule $phi.alt$ : pour chaque sous-formule $psi$, il calcule l'ensemble des états $bracket.l.stroked psi bracket.r.stroked_T = { s in S | T, s models psi }$, puis vérifie à la fin si $S_0 subset.eq bracket.l.stroked phi.alt bracket.r.stroked_T$.

#formal("Ensemble minimal d'opérateurs : {EX, EU, EG}")[
  Tous les opérateurs CTL se réécrivent à l'aide des trois opérateurs de base $E X$, $E U$ et $E G$ et des connecteurs booléens :
  $ A X phi.alt &equiv not E X (not phi.alt) & E F phi.alt &equiv E [top U phi.alt] \
    A F phi.alt &equiv not E G (not phi.alt) & A G phi.alt &equiv not E F (not phi.alt) \
    A [phi.alt U psi] &equiv not E [not psi U (not phi.alt and not psi)] and not E G (not psi) $
]

#definition("Règles de calcul par prédécesseurs et points fixes")[
  Soit $"Pre"(F) = { s in S | exists s' in F, thin (s, s') in R }$ l'ensemble des prédécesseurs existentiels de $F subset.eq S$ :
  1. *Propositions atomiques & booléens* : $bracket.l.stroked p bracket.r.stroked_T = {s in S | p in L(s)}$, $bracket.l.stroked not alpha bracket.r.stroked_T = S without bracket.l.stroked alpha bracket.r.stroked_T$, $bracket.l.stroked alpha and beta bracket.r.stroked_T = bracket.l.stroked alpha bracket.r.stroked_T inter bracket.l.stroked beta bracket.r.stroked_T$.
  2. *Calcul de $E X alpha$* : $bracket.l.stroked E X alpha bracket.r.stroked_T = "Pre"(bracket.l.stroked alpha bracket.r.stroked_T)$.
  3. *Calcul de $E[alpha U beta]$ (plus petit point fixe, croissant)* : on part de $Z_0 = bracket.l.stroked beta bracket.r.stroked_T$ et on itère $Z_(k+1) = Z_k union (bracket.l.stroked alpha bracket.r.stroked_T inter "Pre"(Z_k))$ jusqu'à stabilisation ($Z_(k+1) = Z_k$).
  4. *Calcul de $E G alpha$ (plus grand point fixe, décroissant)* : on part de $Z_0 = bracket.l.stroked alpha bracket.r.stroked_T$ et on itère $Z_(k+1) = Z_k inter "Pre"(Z_k)$ (élimination des états sans successeur dans $Z_k$) jusqu'à stabilisation ($Z_(k+1) = Z_k$).
]

#callout("Pseudo-code de l'algorithme d'étiquetage CTL (d'après [1] et diapo 95)", rgb("#14365d"), rgb("#f8fafc"))[
  ```
  Algorithme ModelCheckingCTL(T = (S, R, L), φ):
    1. Extraire les sous-formules de φ (après réécriture dans {¬, ∧, EX, EU, EG}).
    2. Trier les sous-formules par taille croissante : ψ_1, ψ_2, ..., ψ_m = φ.
    3. Pour chaque sous-formule ψ :
         Si ψ = p (atomique) : Sat(ψ) ← { s ∈ S | p ∈ L(s) }
         Sinon si ψ = ¬α     : Sat(ψ) ← S \ Sat(α)
         Sinon si ψ = α ∧ β  : Sat(ψ) ← Sat(α) ∩ Sat(β)
         Sinon si ψ = EX α   : Sat(ψ) ← Pre(Sat(α))
         Sinon si ψ = E(α U β) :
             Z ← Sat(β) ; répéter Z' ← Z ∪ (Sat(α) ∩ Pre(Z)) jusqu'à Z' = Z ; Sat(ψ) ← Z
         Sinon si ψ = EG α   :
             Z ← Sat(α) ; répéter Z' ← Z ∩ Pre(Z) jusqu'à Z' = Z ; Sat(ψ) ← Z
    4. Retourner Sat(φ)  (et vérifier S_0 ⊆ Sat(φ)).
  ```
]

#example-box("Trace pas-à-pas sur le système de réservation à 4 états (diapo 87)")[
  Soit $S = {s_0, s_1, s_2, s_3}$ où $s_0$ = aucune réservation, $s_1$ = $U_1$ confirmé, $s_2$ = $U_2$ en attente, $s_3$ = $U_2$ confirmé, avec transitions $s_0 -> s_1 -> s_2 -> s_3 -> s_3$ et $s_0 -> s_2$.
  Pour vérifier $phi.alt = E F("Conf"_(U_2)) equiv E[top U "Conf"_(U_2)]$ :
  - *Base* : $Z_0 = bracket.l.stroked "Conf"_(U_2) bracket.r.stroked_T = {s_3}$.
  - *Itération 1* : $"Pre"({s_3}) = {s_2, s_3} arrow.r Z_1 = {s_2, s_3}$.
  - *Itération 2* : $"Pre"({s_2, s_3}) = {s_0, s_1, s_2, s_3} arrow.r Z_2 = {s_0, s_1, s_2, s_3}$.
  - *Itération 3* : $Z_3 = Z_2$ (*point fixe atteint*). Comme $s_0 in Z_2$, $M, s_0 models E F("Conf"_(U_2))$.
]

*Complexité de CTL* : l'algorithme d'étiquetage s'exécute en temps $O(|R| dot |phi.alt|)$ (où $|R|$ est le nombre de transitions et $|phi.alt|$ la taille de la formule). Le Model Checking de CTL est donc *P-complet* (polynomial en la taille combinée du modèle et de la formule).

=== Explosion combinatoire et contre-exemples

Bien que CTL soit linéaire en $|R|$ et LTL linéaire en $|M|$ à formule fixée, le nombre d'états $|S|$ d'un système concurrent (par ex. des milliers d'utilisateurs et plusieurs places) croît *exponentiellement* avec le nombre de composants : c'est l'*explosion de l'espace d'états* (*State Space Explosion*).

- *Techniques de maîtrise* : abstraction pertinente, réduction par symétrie, réduction par ordre partiel (*partial order reduction*), simplification des formules, représentation symbolique (BDD).
- *Exploitation du contre-exemple* : lorsqu'une formule est violée ($M tack.rr.not phi.alt$), le model-checker produit une trace (ou un sous-arbre témoin) permettant de localiser l'erreur, comprendre le scénario fautif, corriger le modèle et relancer la vérification.
