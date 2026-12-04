#set document(
  title: "Chapitre 2 — Les principales familles de méthodes formelles (Version structurée)",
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
      Chapitre 2 — Les principales familles de méthodes formelles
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
          #text(size: 7.8pt, fill: luma(70))[#subtitle]
        ]
      ]
    ],
  )
}

= Chapitre 2 — Les principales familles de méthodes formelles

#text(font: "Fira Sans", size: 9.5pt, fill: luma(90))[
  Support synthétique & visuel · Méthodes formelles pour le génie logiciel (USTHB · 5e année GL)
]

== Pourquoi plusieurs familles de méthodes ?

Un programme séquentiel, un protocole réseau, un système embarqué temps réel, un système IoT ou une application probabiliste ne posent pas les mêmes problèmes de modélisation ni de vérification. Il n'existe donc pas de méthode universelle : *on choisit un formalisme en fonction de la nature du système et de la propriété à démontrer*.

#figure(
  image(
    "figures/familles-methodes-formelles.png",
    width: 100%,
    alt: "Carte comparative des quatre grandes familles de méthodes formelles (Model Checking, Interprétation Abstraite, Spécification Formelle B/Z/VDM et Vérification Déductive) selon l'automatisation, l'expressivité logique et le passage à l'échelle.",
  ),
  caption: [Compromis fondamental entre automatisation, expressivité et passage à l'échelle des principales familles de méthodes formelles.],
)

== Modèles comportementaux : états, concurrence et probabilités

Cette première famille décrit la *dynamique* du système : comment il évolue d'un état à l'autre, comment des composants interagissent et comment des ressources partagées sont synchronisées.

=== Automates et systèmes de transitions

#definition("Système de transitions étiquetées (STS)")[
  Un système de transitions est un quadruplet $S = (Q, Sigma, delta, q_0)$ où $Q$ est l'ensemble des *états* possibles, $Sigma$ l'ensemble des *actions*, $delta subset.eq Q times Sigma times Q$ la relation de *transition* et $q_0 in Q$ l'état *initial*.
]

- *Domaines privilégiés* : systèmes de contrôle, protocoles à états, interfaces réactives, tout système dont le comportement dépend d'un état courant.
- *Limite majeure* : lorsque le système comporte de nombreuses variables ou composants en parallèle, le nombre d'états croît exponentiellement (*explosion combinatoire*).

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 78pt)[
    #arrow-h(35pt, 78pt, 39pt, color: rgb("#1a4a7a"))
    #place(top + left, dx: 12pt, dy: 28pt, text(size: 8pt, fill: rgb("#1a4a7a"))[init])

    #place(
      top + left,
      dx: 78pt,
      dy: 17pt,
      rect(width: 112pt, height: 44pt, radius: 22pt, fill: rgb("#eff8f3"), stroke: 1.5pt + rgb("#1f6f4a"))[
        #align(center + horizon)[#text(font: "Fira Sans", weight: "bold", fill: rgb("#1f6f4a"))[DISPONIBLE]]
      ],
    )

    #arrow-h(190pt, 310pt, 28pt, color: rgb("#1a4a7a"))
    #place(top + left, dx: 222pt, dy: 12pt, text(font: "Fira Code", size: 8.5pt, fill: rgb("#1a4a7a"))[réserver])

    #arrow-h(310pt, 190pt, 50pt, color: rgb("#4b2e83"))
    #place(top + left, dx: 226pt, dy: 55pt, text(font: "Fira Code", size: 8.5pt, fill: rgb("#4b2e83"))[annuler])

    #place(
      top + left,
      dx: 310pt,
      dy: 17pt,
      rect(width: 112pt, height: 44pt, radius: 22pt, fill: rgb("#f0f5fa"), stroke: 1.5pt + rgb("#1a4a7a"))[
        #align(center + horizon)[#text(font: "Fira Sans", weight: "bold", fill: rgb("#1a4a7a"))[RÉSERVÉ]]
      ],
    )
  ],
  caption: [Système de transitions d'une réservation : formalisation des changements d'état autorisés.],
)

=== Automates communicants et algèbres de processus

Pour les systèmes *distribués*, *client-serveur* ou composés de plusieurs entités concurrentes, un automate unique devient illisible :
- *Automates communicants* : chaque composant possède son propre automate et interagit par messages ou synchronisations. On vérifie qu'aucune interaction ne mène à un *interblocage* (*deadlock*) et que les réponses attendues sont bien reçues.
- *Algèbres de processus* (CCS, CSP, $pi$-calcul) : fournissent des opérateurs algébriques pour *composer* des processus concurrents ($P parallel Q$) et comparer formellement leurs comportements (équivalence observationnelle, bisimulation).

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 64pt)[
    #diagram-node(55pt, 8pt, 120pt, 46pt, "Automate Client", subtitle: [Attente / Reçu], fill-col: rgb("#f0f5fa"), stroke-col: rgb("#1a4a7a"))
    #arrow-h(175pt, 315pt, 22pt, color: rgb("#1a4a7a"))
    #place(top + left, dx: 220pt, dy: 8pt, text(font: "Fira Code", size: 8.5pt, fill: rgb("#1a4a7a"))[requête !])
    #arrow-h(315pt, 175pt, 42pt, color: rgb("#4b2e83"))
    #place(top + left, dx: 220pt, dy: 46pt, text(font: "Fira Code", size: 8.5pt, fill: rgb("#4b2e83"))[réponse ?])
    #diagram-node(315pt, 8pt, 120pt, 46pt, "Automate Serveur", subtitle: [Prêt / Traitement], fill-col: rgb("#f5f2fa"), stroke-col: rgb("#4b2e83"))
  ],
  caption: [Automates communicants : synchronisation par envoi (`!`) et réception (`?`) entre composants concurrents.],
)

=== Réseaux de Petri

#definition("Réseau de Petri")[
  Graphe biparti orienté $N = (P, T, F, M_0)$ composé de *places* $P$ (états locaux ou ressources), de *transitions* $T$ (événements), d'arcs $F$ et de *jetons* (marquage $M_0$) circulant lors du franchissement des transitions.
]

Les réseaux de Petri excellent pour la *gestion de ressources*, les *workflows*, la *synchronisation* et les *processus industriels*. Dans l'exemple du billet, la présence d'un jeton dans `Billet libre` autorise une réservation ; le franchissement consomme ce jeton et empêche toute seconde réservation tant qu'il n'est pas restitué.

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 74pt)[
    // Place Billet libre
    #place(top + left, dx: 65pt, dy: 14pt, circle(radius: 22pt, fill: rgb("#eff8f3"), stroke: 1.5pt + rgb("#1f6f4a")))
    #place(top + left, dx: 82pt, dy: 31pt, circle(radius: 5pt, fill: rgb("#1f6f4a")))
    #place(top + left, dx: 52pt, dy: 60pt, text(font: "Fira Sans", size: 8pt, fill: rgb("#1f6f4a"))[Billet libre (1 jeton)])

    #arrow-h(109pt, 175pt, 36pt, color: luma(60))

    // Transition réserver
    #place(top + left, dx: 175pt, dy: 16pt, rect(width: 10pt, height: 40pt, fill: rgb("#14365d")))
    #place(top + left, dx: 158pt, dy: 60pt, text(font: "Fira Code", size: 8pt, fill: rgb("#14365d"))[réserver])

    #arrow-h(185pt, 255pt, 36pt, color: luma(60))

    // Place Billet réservé
    #place(top + left, dx: 255pt, dy: 14pt, circle(radius: 22pt, fill: rgb("#f0f5fa"), stroke: 1.5pt + rgb("#1a4a7a")))
    #place(top + left, dx: 245pt, dy: 60pt, text(font: "Fira Sans", size: 8pt, fill: rgb("#1a4a7a"))[Billet réservé])

    #arrow-h(299pt, 365pt, 36pt, color: luma(60))

    // Transition libérer
    #place(top + left, dx: 365pt, dy: 16pt, rect(width: 10pt, height: 40pt, fill: rgb("#4b2e83")))
    #place(top + left, dx: 350pt, dy: 60pt, text(font: "Fira Code", size: 8pt, fill: rgb("#4b2e83"))[libérer])

    // Arc retour
    #place(top + left, line(start: (370pt, 16pt), end: (370pt, 4pt), stroke: 1pt + rgb("#4b2e83")))
    #place(top + left, line(start: (370pt, 4pt), end: (87pt, 4pt), stroke: 1pt + rgb("#4b2e83")))
    #arrow-v(87pt, 4pt, 14pt, color: rgb("#4b2e83"))
  ],
  caption: [Réseau de Petri de réservation : la conservation du jeton garantit l'exclusion mutuelle sur le billet.],
)

=== Modèles probabilistes

Lorsque l'enjeu porte sur la *fiabilité*, les *délais* ou les *performances* (ex. : probabilité de traiter une requête en moins de $T$ ms, probabilité de défaillance), les transitions sont pondérées par des probabilités ou des taux. On s'appuie alors sur les *chaînes de Markov* et le *model checking probabiliste*.

== Logiques, spécification de données et vérification

=== Logique de Hoare (programmes séquentiels)

#formal("Triplet de Hoare")[
  La logique de Hoare raisonne sur la correction d'un programme séquentiel à l'aide de triplets :
  $ {P} quad C quad {Q} $
  où $P$ est la *précondition* vraie avant exécution, $C$ la *commande* (ou programme) et $Q$ la *postcondition* garantie après exécution.
]

#example-box("Exemple élémentaire")[
  $ {x = 5} quad x := x + 1 quad {x = 6} $
  Si $x = 5$ avant l'affectation, alors $x = 6$ est garanti après. Adaptée aux programmes séquentiels, cette logique reste insuffisante seule pour la concurrence et les propriétés temporelles.
]

#pitfall("Précision sur le support original (diapositive 11)")[
  Dans le support, la formule s'écrit `{P} programme {Q}` tandis que la légende nomme `(C) une commande ou un programme`. Dans la littérature standard, on note uniformément `{P} C {Q}`.
]

=== Logiques temporelles : LTL et CTL

Les logiques temporelles expriment des propriétés sur l'*évolution* du système au fil des exécutions, à l'aide de modalités (sans variable d'horloge explicite).

#pitfall("Temporel ≠ Temporisé")[
  Une logique *temporelle* (LTL, CTL) raisonne sur l'*ordre relatif* des événements (avant, toujours, éventuellement), sans quantifier l'écoulement physique du temps (en ms ou s), contrairement aux logiques *temporisées* (*timed*).
]

- *LTL (Linear Temporal Logic)* : formule évaluée sur chaque *séquence* (chemin linéaire) d'exécutions possible. Ex. : $square not ("A_vert" and "B_vert")$ (toujours pas deux feux verts simultanés) ; $square("req" arrow.r.double diamond.stroked "rep")$ (toute requête finit par recevoir une réponse).
- *CTL (Computation Tree Logic)* : formule évaluée sur l'*arbre des exécutions* (tous les futurs possibles), en combinant quantificateurs de chemins ($A$ : *pour tout chemin*, $E$ : *il existe un chemin*) et opérateurs temporels ($G$, $F$, $X$, $U$).

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 78pt)[
    // LTL (gauche)
    #place(top + left, dx: 10pt, dy: 4pt, text(font: "Fira Sans", weight: "bold", size: 9pt, fill: rgb("#1a4a7a"))[LTL : temps linéaire (une trace $pi$)])
    #place(top + left, dx: 20pt, dy: 35pt, circle(radius: 7pt, fill: rgb("#f0f5fa"), stroke: 1.2pt + rgb("#1a4a7a")))
    #arrow-h(34pt, 68pt, 42pt, color: rgb("#1a4a7a"))
    #place(top + left, dx: 68pt, dy: 35pt, circle(radius: 7pt, fill: rgb("#f0f5fa"), stroke: 1.2pt + rgb("#1a4a7a")))
    #arrow-h(82pt, 116pt, 42pt, color: rgb("#1a4a7a"))
    #place(top + left, dx: 116pt, dy: 35pt, circle(radius: 7pt, fill: rgb("#eff8f3"), stroke: 1.2pt + rgb("#1f6f4a")))
    #arrow-h(130pt, 165pt, 42pt, color: rgb("#1a4a7a"))
    #place(top + left, dx: 170pt, dy: 36pt, text(size: 9pt, fill: luma(80))[...])

    // Séparateur vertical
    #place(top + left, line(start: (225pt, 6pt), end: (225pt, 72pt), stroke: (dash: "dashed", paint: luma(190))))

    // CTL (droite)
    #place(top + left, dx: 245pt, dy: 4pt, text(font: "Fira Sans", weight: "bold", size: 9pt, fill: rgb("#4b2e83"))[CTL : temps arborescent (quantificateurs A / E)])
    #place(top + left, dx: 255pt, dy: 35pt, circle(radius: 7pt, fill: rgb("#f5f2fa"), stroke: 1.2pt + rgb("#4b2e83")))
    #place(top + left, line(start: (269pt, 39pt), end: (322pt, 24pt), stroke: 1.1pt + rgb("#4b2e83")))
    #place(top + left, line(start: (269pt, 45pt), end: (322pt, 60pt), stroke: 1.1pt + rgb("#4b2e83")))
    #place(top + left, dx: 322pt, dy: 16pt, circle(radius: 7pt, fill: rgb("#eff8f3"), stroke: 1.2pt + rgb("#1f6f4a")))
    #place(top + left, dx: 322pt, dy: 52pt, circle(radius: 7pt, fill: rgb("#fef2f2"), stroke: 1.2pt + rgb("#991b1b")))
    #place(top + left, dx: 344pt, dy: 17pt, text(size: 8pt, fill: rgb("#1f6f4a"))[Futur 1 ($E F phi.alt$ ok)])
    #place(top + left, dx: 344pt, dy: 53pt, text(size: 8pt, fill: rgb("#991b1b"))[Futur 2 ($A G phi.alt$ faux)])
  ],
  caption: [Opposition LTL (séquences linéaires) vs. CTL (arbre des exécutions avec branchements).],
)

=== Types abstraits de données (TAD) et langage Z

- *Types abstraits de données* : spécifient les opérations d'une structure de données et leurs lois algébriques indépendamment de toute implémentation.
- *Langage Z* : formalise états, opérations et *invariants* à l'aide de la théorie des ensembles et de la logique des prédicats (ex. : pour un compte bancaire, définir l'état `solde` et l'invariant $mono("solde") >= 0$). Ces formalismes sont particulièrement adaptés aux systèmes centrés sur les *données* et les *contraintes structurelles*.

=== Model Checking

Le *model checking* vérifie automatiquement si un modèle $M$ satisfait une propriété logique $phi.alt$ ($M models phi.alt$). En cas d'échec ($M tack.rr.not phi.alt$), l'outil produit un *contre-exemple* : une séquence concrète de transitions menant à la violation.

#pitfall("Limites pratiques et note éditoriale sur le support")[
  - Le model checking vérifie le *modèle abstrait*, pas directement un programme réel arbitraire sans abstraction ni hypothèses explicites.
  - *Doublon dans le support original* : les diapositives 16 et 17 du PDF source ont un contenu strictement identique (définition du contre-exemple et limites d'abstraction) ; elles sont fusionnées ici.
]

== Comment choisir une méthode formelle ?

Il faut *partir du problème et non du formalisme* (et non choisir une méthode uniquement parce qu'on la maîtrise déjà). Une démarche méthodique suit 4 étapes :

+ *Nature du système* : programme séquentiel, système à états, système concurrent, protocole distribué ou système probabiliste ?
+ *Propriété visée* : pré/postcondition, invariant de données, propriété temporelle, absence de blocage ou probabilité ?
+ *Modèle adapté* : automate pour les états d'un feu, réseau de Petri pour des ressources concurrentes, schéma Z pour des données.
+ *Technique de vérification* : raisonnement logique, preuve déductive, analyse structurelle ou model checking.

#pitfall("Coquilles corrigées dans le support (diapositive 20)")[
  Le support original indique « *ON ne doit pas... parce qu'il nous la connaît. Main plutôt...* » ; lire : « *On ne doit pas choisir une méthode simplement parce qu'on la connaît, mais plutôt identifier d'abord ce qu'il faut représenter et vérifier.* »
]

#figure(
  table(
    columns: (36%, 34%, 30%),
    inset: 6.5pt,
    fill: (_, y) => if y == 0 { rgb("#14365d") } else if calc.odd(y) { rgb("#f8fafc") } else { white },
    stroke: 0.5pt + luma(200),
    table.header(
      text(fill: white, weight: "bold", font: "Fira Sans")[Nature du problème / propriété],
      text(fill: white, weight: "bold", font: "Fira Sans")[Formalisme adapté],
      text(fill: white, weight: "bold", font: "Fira Sans")[Vérification typique],
    ),
    [Préconditions & postconditions (séquentiel)], [Logique de Hoare], [Preuve déductive (`{P} C {Q}`)],
    [États et transitions], [Automates / STS], [Exploration de graphe / atteignabilité],
    [Communication entre composants], [Automates communicants], [Détection d'interblocage],
    [Concurrence, synchronisation & ressources], [Réseaux de Petri], [Analyse de marquage / invariants],
    [Composition & comparaison de processus], [Algèbres de processus], [Équivalence / bisimulation],
    [Évolution temporelle (sans horloge)], [Logiques temporelles (LTL / CTL)], [Spécification de formules],
    [Vérification automatique d'un modèle], [Model checking], [Exploration exhaustive + contre-exemple],
    [Données structurées & invariants], [Types abstraits / langage Z], [Preuve de cohérence d'invariants],
    [Probabilités, délais & fiabilité], [Chaînes de Markov], [Model checking probabiliste],
  ),
  caption: [Matrice de décision : associer le problème et la propriété à la famille formelle adaptée.],
)

== Intégration dans le cycle de vie et niveaux de vérification

Les méthodes formelles *ne remplacent pas* le cycle de développement classique ni les tests : elles renforcent la rigueur des activités de spécification et de vérification à chaque étape.

#figure(
  kind: image,
  supplement: [Fig.],
  box(width: 100%, height: 64pt)[
    #diagram-node(0pt, 8pt, 74pt, 46pt, "Besoins &\nExigences", fill-col: rgb("#f0f5fa"), stroke-col: rgb("#1a4a7a"))
    #arrow-h(74pt, 88pt, 31pt)
    #diagram-node(88pt, 8pt, 90pt, 46pt, "Spécification\n& Modèle", fill-col: rgb("#f5f2fa"), stroke-col: rgb("#4b2e83"))
    #arrow-h(178pt, 192pt, 31pt)
    #diagram-node(192pt, 8pt, 92pt, 46pt, "Vérification\ndu modèle", subtitle: [$M models phi.alt$], fill-col: rgb("#eff8f3"), stroke-col: rgb("#1f6f4a"))
    #arrow-h(284pt, 298pt, 31pt)
    #diagram-node(298pt, 8pt, 102pt, 46pt, "Implémentation\n+ Vérif. + Tests", fill-col: rgb("#fff7ed"), stroke-col: rgb("#b45309"))
    #arrow-h(400pt, 414pt, 31pt)
    #diagram-node(414pt, 8pt, 76pt, 46pt, "Validation &\nDéploiement", fill-col: rgb("#f0f5fa"), stroke-col: rgb("#1a4a7a"))
  ],
  caption: [Intégration des méthodes formelles dans le cycle de vie logiciel (en complément des tests et de la validation).],
)

#figure(
  table(
    columns: (22%, 44%, 34%),
    inset: 6.5pt,
    fill: (_, y) => if y == 0 { rgb("#14365d") } else if calc.odd(y) { rgb("#f8fafc") } else { white },
    stroke: 0.5pt + luma(200),
    table.header(
      text(fill: white, weight: "bold", font: "Fira Sans")[Niveau],
      text(fill: white, weight: "bold", font: "Fira Sans")[Question de vérification],
      text(fill: white, weight: "bold", font: "Fira Sans")[Illustration : feu de circulation],
    ),
    [*Exigences*], [Éliminer ambiguïtés et contradictions ?], [« Deux directions jamais simultanément au vert. »],
    [*Spécification*], [Règles cohérentes et suffisamment précises ?], [Formule de sûreté $square not ("A_vert" and "B_vert")$.],
    [*Modèle*], [Le comportement modélisé respecte-t-il les propriétés ?], [Automate vérifié par model checking.],
    [*Programme*], [L'implémentation respecte-t-elle la spécification ?], [Code du contrôleur conforme au modèle.],
    [*Tests*], [Le système réel se comporte-t-il comme prévu ?], [Tests logiciel et matériel sur banc réel.],
  ),
  caption: [Complémentarité des niveaux de vérification appliquée à l'exemple du feu de circulation.],
)

== Avantages et limites : bilan critique

#grid(
  columns: (1fr, 1fr),
  gutter: 10pt,
  callout("Avantages majeurs", rgb("#1f6f4a"), rgb("#eff8f3"))[
    - *Réduire les ambiguïtés* : formaliser oblige à préciser chaque règle.
    - *Détecter les erreurs tôt* : contradictions identifiées avant le codage complet.
    - *Raisonner sur les propriétés* : invariants, sûreté, vivacité.
    - *Maîtriser la concurrence* : automates communicants, réseaux de Petri.
    - *Renforcer la confiance* : garanties mathématiques sur le modèle ou le code.
  ],
  callout("Limites et points de vigilance", rgb("#b45309"), rgb("#fff7ed"))[
    - *Effort de modélisation* : construire un modèle fidèle demande du temps.
    - *Prérequis mathématiques* : logique, ensembles, automates.
    - *Risque de modèle faux* : un modèle inexact mène à une conclusion erronée sur le système réel.
    - *Explosion d'états* : limite du model checking explicite.
    - *Preuves complexes* : certaines démonstrations exigent une forte expertise.
  ],
)
