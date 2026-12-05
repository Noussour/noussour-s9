#set document(
  title: "Chapitre 4 — Automates et systèmes de transitions (Version structurée)",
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
      Chapitre 4 — Automates et systèmes de transitions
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
#show table.cell: set par(justify: false)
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
#let arrow-h(x1, x2, y, color: luma(60), stroke-w: 1.1pt, dashed: false) = {
  let dir = if x2 >= x1 { 1 } else { -1 }
  let st = if dashed { (paint: color, thickness: stroke-w, dash: "dashed") } else { stroke-w + color }
  place(top + left, line(start: (x1, y), end: (x2 - dir * 5pt, y), stroke: st))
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

#let arrow-diag(x1, y1, x2, y2, color: luma(60), stroke-w: 1.1pt) = {
  let nx = (x2 - x1) / 1pt
  let ny = (y2 - y1) / 1pt
  let len = calc.sqrt(nx * nx + ny * ny)
  let ux = (nx / len) * 1pt
  let uy = (ny / len) * 1pt
  let px = -uy
  let py = ux
  place(top + left, line(start: (x1, y1), end: (x2 - ux * 5, y2 - uy * 5), stroke: stroke-w + color))
  place(
    top + left,
    polygon(
      fill: color,
      (x2, y2),
      (x2 - ux * 6 + px * 3, y2 - uy * 6 + py * 3),
      (x2 - ux * 6 - px * 3, y2 - uy * 6 - py * 3),
    ),
  )
}

#let state-pill(x, y, w, h, label, sub: none, fill-col: rgb("#f0f5fa"), stroke-col: rgb("#1a4a7a"), double: false) = {
  place(
    top + left,
    dx: x,
    dy: y,
    rect(
      width: w,
      height: h,
      radius: h / 2,
      fill: fill-col,
      stroke: 1.3pt + stroke-col,
      inset: 3pt,
    )[
      #if double [
        #rect(
          width: 100%,
          height: 100%,
          radius: (h - 6pt) / 2,
          fill: none,
          stroke: 0.9pt + stroke-col,
          inset: 2pt,
        )[
          #align(center + horizon)[
            #text(font: "Fira Sans", weight: "bold", size: 8.8pt, fill: stroke-col)[#label]
            #if sub != none [
              #linebreak()
              #text(size: 7.2pt, fill: luma(70))[#sub]
            ]
          ]
        ]
      ] else [
        #align(center + horizon)[
          #text(font: "Fira Sans", weight: "bold", size: 8.8pt, fill: stroke-col)[#label]
          #if sub != none [
            #linebreak()
            #text(size: 7.2pt, fill: luma(70))[#sub]
          ]
        ]
      ]
    ],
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
          #text(size: 7.5pt, fill: luma(70))[#subtitle]
        ]
      ]
    ],
  )
}

= Chapitre 4 — Automates et systèmes de transitions

#text(font: "Fira Sans", size: 9.5pt, fill: luma(90))[
  Support synthétique & visuel · Méthodes formelles pour le génie logiciel (USTHB · 5e année GL)
]

== Modéliser l'évolution comportementale d'un logiciel

Définir les structures de données et les opérations d'un logiciel ne suffit pas : il faut décrire avec précision *comment le système évolue au cours du temps*, quelles transitions sont autorisées, sous quelles conditions un état devient atteignable et quels états doivent rester hors d'atteinte.

#example-box("Fil rouge : système de réservation de places en ligne")[
  Une demande de réservation évolue entre les statuts `EnAttente`, `EnCoursDeTraitement`, `Confirmee` et `Rejetee`.
  Les exigences comportementales imposent par exemple que :
  - une demande `Confirmee` ne puisse pas être confirmée une deuxième fois ;
  - une demande `Rejetee` ne puisse pas devenir `Confirmee` sans nouvelle soumission explicite ;
  - la capacité maximale ne soit jamais dépassée.
]

=== Concepts élémentaires : état, événement, transition et garde

#figure(
  table(
    columns: (20%, 42%, 38%),
    inset: 6.5pt,
    fill: (_, y) => if y == 0 { rgb("#14365d") } else if calc.odd(y) { rgb("#f8fafc") } else { white },
    stroke: 0.5pt + luma(200),
    table.header(
      text(fill: white, weight: "bold", font: "Fira Sans")[Notion],
      text(fill: white, weight: "bold", font: "Fira Sans")[Rôle dans le modèle],
      text(fill: white, weight: "bold", font: "Fira Sans")[Exemple (réservation)],
    ),
    [*État* ($s in S$)],
    [Situation abstraite du système à un instant donné (combinaison pertinente de variables, en ignorant identifiant, heure ou paiement).],
    [`EnAttente`, `Confirmee`, `Rejetee` (abstraction du statut).],

    [*Événement / Action* ($e in "Act"$)],
    [Occurrence ou opération atomique susceptible de provoquer un changement d'état.],
    [`soumettre`, `verifierDisponibilite`, `confirmer`, `rejeter`, `annuler`.],

    [*Garde* ($g$)],
    [Condition logique (prédicat sur les variables d'état) devant être vraie pour autoriser la transition.],
    [`placesDisponibles > 0` ou `placesDisponibles = 0`.],

    [*Transition*],
    [Passage autorisé d'un état courant à un état suivant : $s stretch(->)^("evt" [g]) s'$.],
    [`EnAttente` $stretch(->)^("confirmer" [p > 0])$ `Confirmee`.],
  ),
  caption: [Articulation entre état, événement, garde et transition dans la modélisation logicielle.],
)

#definition("Propositions atomiques et invariants d'état")[
  - Une *proposition atomique* $p in "AP"$ est une variable booléenne prenant une valeur dans ${"vrai", "faux"}$ pour qualifier une propriété élémentaire d'un état (ex. `estConfirmee`, `placesLibres`).
  - Un *invariant d'état* est une formule qui doit rester vraie dans *tous* les états valides accessibles :
    $ 0 <= "placesDisponibles" <= "capacite" $
  - En l'absence d'annulations ou de réservations temporaires, on exprime également l'*invariant de conservation* :
    $ "placesDisponibles" + "reservationsConfirmees" = "capacite" $
]

== Automates finis : AFD et AFN

Un *automate fini* est une machine abstraite à nombre fini d'états dont les évolutions sont guidées par un *mot d'entrée* $w = a_1 a_2 dots a_n in Sigma^*$ sur un alphabet fini $Sigma$. À l'issue de la lecture depuis l'état initial, le mot est *accepté* si l'état atteint appartient aux états finaux (accepteurs) $F$, et *rejeté* sinon ; l'ensemble des mots acceptés forme le *langage accepté* $cal(L)(A) subset.eq Sigma^*$.

#formal("Automate fini déterministe (AFD) et non déterministe (AFN)")[
  Un *automate fini déterministe* (AFD) est un quintuplet $A = (Q, Sigma, delta, q_0, F)$ où :
  - $Q$ est un ensemble fini d'états, et $q_0 in Q$ est l'*état initial* ;
  - $Sigma$ est l'*alphabet* fini des symboles d'entrée ou d'événements ;
  - $F subset.eq Q$ est l'ensemble des *états finaux* (accepteurs) ;
  - $delta : Q times Sigma -> Q$ est la *fonction de transition* (totale pour un AFD *complet*, ou partielle $delta : Q times Sigma arrow.r.hook Q$ lorsqu'au plus un état suivant existe par couple $(q, a)$).

  Dans un *automate fini non déterministe* (AFN), pour un même état et un même symbole, plusieurs transitions peuvent être possibles : la transition devient $delta : Q times Sigma -> cal(P)(Q)$ (ou une relation $Delta subset.eq Q times Sigma times Q$).
]

#pitfall("Précision sur le support : complétude et non-déterminisme")[
  - *AFD complet vs. incomplet* : la diapositive 18 écrit la fonction totale $delta : Q times Sigma -> Q$ (cas complet), tandis que la diapositive 8 précise que dans un automate déterministe général il existe *au maximum* un état suivant (exactement un s'il est complet).
  - *Non-déterminisme $!=$ probabilités* : le non-déterminisme signifie uniquement que plusieurs évolutions sont possibles sans pondération ; modéliser des fréquences exige un modèle probabiliste (chaîne de Markov, MDP).
  - *États initiaux, intermédiaires et terminaux* : le choix de $q_0$ dépend de la frontière étudiée (`EnAttente` si la demande est déjà soumise, `NonSoumise` si l'on modélise la saisie). Un *état terminal* métier (`Confirmee`) peut néanmoins posséder des transitions sortantes (ex. `annuler`) dans un modèle étendu.
]

=== Représentation graphique et transitions gardées

Dans la représentation en graphe orienté, une flèche sans origine désigne l'état initial et un double cercle indique un état final. Lorsqu'une décision dépend des données, les transitions portent des *gardes complémentaires* afin d'assurer la complétude du modèle :

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 112pt)[
    // Flèche d'entrée
    #arrow-h(10pt, 48pt, 56pt, color: rgb("#c2410c"), stroke-w: 1.3pt)
    #place(top + left, dx: 4pt, dy: 41pt, text(size: 7.5pt, fill: rgb("#c2410c"), font: "Fira Sans")[Début])

    // En attente
    #state-pill(46pt, 33pt, 102pt, 46pt, "EnAttente", sub: "État initial", fill-col: rgb("#fff7ed"), stroke-col: rgb("#c2410c"))

    // Flèche vers Confirmée (haut)
    #arrow-diag(148pt, 45pt, 260pt, 24pt, color: rgb("#1f6f4a"), stroke-w: 1.2pt)
    #place(top + left, dx: 150pt, dy: 12pt, text(font: "Fira Code", size: 7.3pt, fill: rgb("#1f6f4a"))[placesDisponibles > 0])

    // Flèche vers Rejetée (bas)
    #arrow-diag(148pt, 67pt, 260pt, 88pt, color: rgb("#b91c1c"), stroke-w: 1.2pt)
    #place(top + left, dx: 150pt, dy: 88pt, text(font: "Fira Code", size: 7.3pt, fill: rgb("#b91c1c"))[placesDisponibles = 0])

    // Confirmée (double)
    #state-pill(262pt, 4pt, 110pt, 44pt, "Confirmee", fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"), double: true)

    // Rejetée (double)
    #state-pill(262pt, 64pt, 110pt, 44pt, "Rejetee", fill-col: rgb("#fef2f2"), stroke-col: rgb("#b91c1c"), double: true)

    // Note de complétude à droite
    #diagram-node(384pt, 22pt, 106pt, 68pt, "Gardes exhaustives", subtitle: "Entier ≥ 0 :\n(> 0) ∨ (= 0) = vrai\n⇒ décision complète", fill-col: rgb("#f8fafc"), stroke-col: luma(120))
  ],
  caption: [Représentation graphique de l'automate de réservation avec états finaux (doubles cercles) et gardes complémentaires (remplace les schémas des diapositives 21 et 28).],
)

== Systèmes de transitions étiquetés (STE / LTS) et structures de Kripke

Les automates finis classiques conviennent au cycle de vie d'un processus isolé, mais deviennent insuffisants pour les systèmes réactifs, concurrents ou sans mot d'entrée fini. Les *systèmes de transitions* généralisent les automates en s'affranchissant de l'obligation d'un alphabet d'entrée unique et du déterminisme.

#formal("Système de transitions (T), STE du cours et LTS généralisé")[
  1. *Système de transitions non étiqueté* (diapositives 33–34) : triplet $T = (S, ->, S_0)$ où $S$ est l'ensemble des états, $(->) subset.eq S times S$ la relation de transition (notée $s -> s'$), et $S_0 subset.eq S$ l'ensemble des états initiaux.
  2. *Système de transitions étiqueté (STE)* du support (diapositive 16) : quadruplet $A = chevron.l S, S_0, E, R chevron.r$ avec $S$ fini, $S_0 subset.eq S$, $E$ l'ensemble fini des étiquettes d'actions/événements, et $R subset.eq S times E times S$ la relation de transition étiquetée. _(Note : le support original emploie le symbole $subset$ au sens de l'inclusion large $subset.eq$.)_
  3. *Définition complète (LTS avec propositions atomiques)* : sextuplet
     $ "TS" = (S, "Act", ->, I, "AP", L) $
     où $S$ est l'ensemble des états, $"Act"$ l'ensemble des actions, $(->) subset.eq S times "Act" times S$ la relation de transition (notée $s stretch(->)^a s'$), $I subset.eq S$ les états initiaux, $"AP"$ l'ensemble des propositions atomiques, et $L : S -> 2^("AP")$ la *fonction d'étiquetage* associant à chaque état l'ensemble des propositions vraies en $s$.
  4. *Structure de Kripke* : cas particulier orienté état où les actions sont omises ($(S, ->, I, "AP", L)$) et la relation $->$ est *totale* (tout état possède au moins un successeur, souvent via une boucle sur les états terminaux).
]

#figure(
  image("figures/systeme-transitions-traces.png", width: 100%, alt: "Schéma conceptuel montrant comment un système de transitions étiqueté (S, Act, ->, I, AP, L) engendre des traces d'exécution, des choix non-déterministes, des deadlocks, l'ensemble Reach(I) et la composition parallèle TS1 || TS2"),
  caption: [Chaîne conceptuelle complète : du graphe LTS $(S, "Act", ->, I, "AP", L)$ aux traces d'exécution, blocages, accessibilité et composition parallèle.],
)

== Traces d'exécution, déterminisme et blocages (deadlocks)

#definition("Exécution (run) et trace d'exécution")[
  - Une *exécution* (ou *chemin*) finie de longueur $n$ est une séquence alternée :
    $ pi = s_0 stretch(->)^(a_1) s_1 stretch(->)^(a_2) dots stretch(->)^(a_n) s_n $
    telle que $s_0 in I$ et $(s_i, a_(i+1), s_(i+1)) in (->)$ pour tout $i$. Une exécution infinie $pi = s_0 stretch(->)^(a_1) s_1 stretch(->)^(a_2) dots$ modélise un système logiciel en fonctionnement continu.
  - Dans le cours, une *trace d'exécution* désigne la séquence des états successifs reliés par des transitions autorisées ; dans le cadre d'une fonction d'étiquetage $L$, la *trace observable* associée à $pi$ est la séquence d'ensembles de propositions atomiques :
    $ "trace"(pi) = L(s_0) L(s_1) L(s_2) dots in (2^("AP"))^* union (2^("AP"))^omega $
]

#example-box("Traces valides vs. invalides (modèle avec étape intermédiaire)")[
  Si l'on raffine le modèle de réservation avec un état intermédiaire `A` (`EnCoursDeTraitement`) entre `E` (`EnAttente`) et les décisions `C` (`Confirmee`) ou `R` (`Rejetee`) :
  - `E -> A -> C` et `E -> A -> R` sont des *traces valides*.
  - `E -> C` est une *séquence invalide* dans ce modèle à 4 états (aucune transition directe de `E` vers `C`), alors qu'elle était valide dans le modèle simplifié à 3 états de la diapositive 21.
  Les traces permettent de comprendre les scénarios possibles, de repérer transitions manquantes ou séquences interdites, et d'exploiter les *contre-exemples* produits par un model-checker.
]

=== Déterminisme dans un LTS et détection de deadlock

Pour tout état $s in S$ et toute action $a in "Act"$, on définit l'ensemble des successeurs directs :
$ "post"(s, a) = { s' in S mid(|) s stretch(->)^a s' }, quad "post"(s) = union.big_(a in "Act") "post"(s, a) $

- *Action-déterminisme* : $"TS"$ est action-déterministe si $|I| <= 1$ et $forall s in S, forall a in "Act", space |"post"(s, a)| <= 1$. Dès qu'un couple $(s, a)$ mène à au moins deux états distincts, il y a *non-déterminisme* (branchement).
- *AP-déterminisme* : $|I| <= 1$ et, pour tout $s in S$ et tout sous-ensemble $A subset.eq "AP"$, $|{ s' in "post"(s) mid(|) L(s') = A }| <= 1$.
- *État de blocage (Deadlock / Puits)* : un état $s in S$ est un *deadlock* si $"post"(s) = emptyset$ (aucune transition sortante). Dans un protocole réactif, un deadlock est généralement un défaut critique (interblocage), alors que pour un workflow terminé (`Rejetee`), l'absence de successeur peut être intentionnelle.

== Accessibilité des états et vérification de sûreté

#formal("Fermeture transitive et ensemble accessible Reach(S_0)")[
  On note $s_0 ->^* s$ l'existence d'une séquence de *zéro, une ou plusieurs* transitions menant de $s_0$ à $s$ ($->$ étant la relation de transition et $""^*$ sa fermeture réflexive et transitive). En particulier, tout état initial est accessible depuis lui-même en $0$ pas ($s_0 ->^* s_0$).

  L'ensemble des *états accessibles* depuis les états initiaux $S_0$ (ou $I$) est :
  $ "Reach"(S_0) = { s in S mid(|) exists s_0 in S_0, space s_0 ->^* s } $
]

L'analyse d'accessibilité répond à deux questions complémentaires :
1. *Détection de code mort / erreurs de modélisation* : un état $s in.not "Reach"(S_0)$ signale une transition manquante, une garde toujours fausse (insatisfaisable) ou un comportement superflu.
2. *Absence d'états interdits (Sûreté)* : si $D$ modélise un état dangereux (ex. double attribution d'une même place), on vérifie :
   $ forall s in "Reach"(S_0), space s != D quad <==> quad D in.not "Reach"(S_0) $
   Si $D in "Reach"(S_0)$, le parcours du graphe fournit automatiquement une trace contre-exemple $s_0 -> dots -> D$ permettant d'identifier et de corriger la règle fautive.

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 96pt)[
    #diagram-node(0pt, 10pt, 250pt, 76pt, "", fill-col: rgb("#f0f5fa"), stroke-col: rgb("#1a4a7a"))
    #place(top + left, dx: 8pt, dy: 14pt, text(font: "Fira Sans", weight: "bold", size: 8.5pt, fill: rgb("#1a4a7a"))[Zone accessible $"Reach"(S_0)$])
    #state-pill(12pt, 36pt, 62pt, 34pt, [$s_0 in S_0$], fill-col: rgb("#fff7ed"), stroke-col: rgb("#c2410c"))
    #arrow-h(74pt, 102pt, 53pt, color: rgb("#1a4a7a"))
    #state-pill(102pt, 36pt, 62pt, 34pt, [$A$], fill-col: white, stroke-col: rgb("#1a4a7a"))
    #arrow-h(164pt, 192pt, 53pt, color: rgb("#1f6f4a"))
    #state-pill(192pt, 36pt, 50pt, 34pt, [$C$], fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))

    // Barrière de sûreté
    #place(top + left, line(start: (278pt, 8pt), end: (278pt, 88pt), stroke: (paint: rgb("#b91c1c"), thickness: 1.5pt, dash: "dashed")))
    #place(top + left, dx: 262pt, dy: 88pt, text(size: 7.2pt, fill: rgb("#b91c1c"), font: "Fira Sans")[Frontière de sûreté])

    // État interdit D
    #place(
      top + left,
      dx: 306pt,
      dy: 22pt,
      rect(width: 184pt, height: 52pt, radius: 26pt, fill: rgb("#fef2f2"), stroke: (paint: rgb("#b91c1c"), thickness: 1.3pt, dash: "dashed"))[
        #align(center + horizon)[
          #text(font: "Fira Sans", weight: "bold", size: 8.8pt, fill: rgb("#b91c1c"))[$D$ : Double attribution] \
          #text(size: 7.8pt, fill: rgb("#7f1d1d"))[$D in.not "Reach"(S_0)$ (Sûreté vérifiée)]
        ]
      ],
    )
  ],
  caption: [Vérification d'accessibilité : prouver que l'état interdit $D$ est hors de $"Reach"(S_0)$ (diapositives 38–41).],
)

== Composition parallèle : entrelacement et synchronisation

Lorsque le comportement dépend de plusieurs composants évoluant simultanément (mentionné diapositive 23), on construit le modèle global par *composition parallèle* (ou *produit synchronisé*) de leurs systèmes de transitions.

#formal("Composition parallèle TS_1 ||_H TS_2")[
  Soient $"TS"_1 = (S_1, "Act"_1, ->_1, I_1, "AP"_1, L_1)$ et $"TS"_2 = (S_2, "Act"_2, ->_2, I_2, "AP"_2, L_2)$, et $H subset.eq "Act"_1 inter "Act"_2$ l'ensemble des actions de synchronisation (souvent $H = "Act"_1 inter "Act"_2$). Leur composition parallèle est le LTS :
  $ "TS"_1 ||_H "TS"_2 = (S_1 times S_2, space "Act"_1 union "Act"_2, space ->, space I_1 times I_2, space "AP"_1 union "AP"_2, space L) $
  où $L(s_1, s_2) = L_1(s_1) union L_2(s_2)$ et la relation $->$ est définie par :
  - *Entrelacement (actions locales $a in.not H$)* : chaque composant peut progresser indépendamment :
    $ frac(s_1 stretch(->)^a_1 s'_1 and a in.not H, (s_1, s_2) stretch(->)^a (s'_1, s_2)) quad text("et") quad frac(s_2 stretch(->)^a_2 s'_2 and a in.not H, (s_1, s_2) stretch(->)^a (s_1, s'_2)) $
  - *Synchronisation (actions partagées $a in H$)* : les deux composants doivent exécuter $a$ *simultanément* (rendez-vous / handshaking) :
    $ frac(s_1 stretch(->)^a_1 s'_1 and s_2 stretch(->)^a_2 s'_2 and a in H, (s_1, s_2) stretch(->)^a (s'_1, s'_2)) $
]

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 102pt)[
    #diagram-node(0pt, 8pt, 132pt, 40pt, [$T_1$ : Demande], subtitle: [`Att` $stretch(->)^("prep")$ `Pret` $stretch(->)^("lock")$ `Ok`], fill-col: rgb("#f0f5fa"), stroke-col: rgb("#1a4a7a"))
    #diagram-node(0pt, 54pt, 132pt, 40pt, [$T_2$ : Place], subtitle: [`Libre` $stretch(->)^("lock")$ `Prise`], fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))

    #arrow-diag(132pt, 28pt, 174pt, 46pt, color: rgb("#4b2e83"))
    #arrow-diag(132pt, 74pt, 174pt, 56pt, color: rgb("#4b2e83"))

    #state-pill(176pt, 31pt, 82pt, 40pt, [(Att, Libre)], fill-col: rgb("#fff7ed"), stroke-col: rgb("#c2410c"))
    #arrow-h(258pt, 322pt, 51pt, color: rgb("#1a4a7a"))
    #place(top + left, dx: 261pt, dy: 34pt, text(font: "Fira Code", size: 7pt, fill: rgb("#1a4a7a"))[prep (local)])

    #state-pill(322pt, 31pt, 84pt, 40pt, [(Pret, Libre)], fill-col: rgb("#f0f5fa"), stroke-col: rgb("#1a4a7a"))
    #arrow-h(406pt, 452pt, 51pt, color: rgb("#4b2e83"), stroke-w: 1.5pt)
    #place(top + left, dx: 409pt, dy: 34pt, text(font: "Fira Code", size: 7.2pt, weight: "bold", fill: rgb("#4b2e83"))[lock ∈ H])

    #place(top + left, dx: 454pt, dy: 31pt, rect(width: 42pt, height: 40pt, radius: 20pt, fill: rgb("#f5f2fa"), stroke: 1.3pt + rgb("#4b2e83"))[#align(center + horizon)[#text(font: "Fira Sans", weight: "bold", size: 7.8pt, fill: rgb("#4b2e83"))[(Ok,\ Prise)]]])
    #place(top + left, dx: 176pt, dy: 78pt, text(size: 7.8pt, fill: luma(80))[Entrelacement : seul $T_1$ bouge sur `prep`. Synchronisation : $T_1$ et $T_2$ avancent ensemble sur `lock`.])
  ],
  caption: [Composition parallèle $T_1 ||_({"lock"}) T_2$ : entrelacement d'une action locale suivie d'une synchronisation.],
)

#pitfall("Explosion combinatoire et blocages synchronisés")[
  - *Explosion d'états* : la composition de $n$ composants de taille $|S_i|$ engendre jusqu'à $product_(i=1)^n |S_i|$ états globaux (d'où la nécessité de l'abstraction et des techniques symboliques).
  - *Deadlock par synchronisation* : si $T_1$ attend une action $a in H$ que $T_2$ ne peut jamais proposer depuis son état courant, le système composé se retrouve bloqué même si aucun composant n'avait de puits individuellement.
]

== Synthèse comparative des modèles formels

#figure(
  table(
    columns: (22%, 28%, 26%, 24%),
    inset: 6.5pt,
    fill: (_, y) => if y == 0 { rgb("#14365d") } else if calc.odd(y) { rgb("#f8fafc") } else { white },
    stroke: 0.5pt + luma(200),
    table.header(
      text(fill: white, weight: "bold", font: "Fira Sans")[Modèle],
      text(fill: white, weight: "bold", font: "Fira Sans")[Signature formelle],
      text(fill: white, weight: "bold", font: "Fira Sans")[Focus principal],
      text(fill: white, weight: "bold", font: "Fira Sans")[Propriétés vérifiées],
    ),
    [*AFD / AFN*],
    [$(Q, Sigma, delta, q_0, F)$],
    [Reconnaissance de mots finis sur $Sigma^*$ et langage $cal(L)(A)$.],
    [Acceptation, déterminisme, cycle de vie d'un objet.],

    [*Système de transitions $T$*],
    [$(S, ->, S_0)$],
    [Évolution générale par relation sans alphabet obligatoire.],
    [Traces finies/infinies, accessibilité $"Reach"(S_0)$.],

    [*STE / LTS*],
    [$chevron.l S, S_0, E, R chevron.r$ \ ou $(S, "Act", ->, I, "AP", L)$],
    [Actions étiquetées, observations $"AP"$ et traces.],
    [Non-déterminisme, deadlocks, sûreté, LTL/CTL.],

    [*Structure de Kripke*],
    [$(S, ->, I, "AP", L)$ ($->$ totale)],
    [Propriétés sur les états et chemins infinis.],
    [Logiques temporelles orientées états (CTL, LTL).],

    [*Produit $T_1 ||_H T_2$*],
    [$S_1 times S_2$ avec $H subset.eq "Act"_1 inter "Act"_2$],
    [Concurrence : entrelacement + synchronisation.],
    [Exclusion mutuelle, absence d'interblocage.],
  ),
  caption: [Comparaison des principaux modèles formels à base d'états et de transitions.],
)
