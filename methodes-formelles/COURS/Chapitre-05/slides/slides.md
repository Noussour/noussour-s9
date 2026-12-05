---
theme: default
colorSchema: light
title: Chapitre 5 — Réseaux de Petri
info: |
  Méthodes formelles pour le génie logiciel · USTHB · 5e année GL
transition: slide-left
mdc: true
---

<!--
[click] Bienvenue au Chapitre 5 consacré aux Réseaux de Petri (RdP). Ce support combine formalisme mathématique, schémas conceptuels et deux laboratoires interactifs.
-->

# Chapitre 5 — Réseaux de Petri

Méthodes formelles pour le génie logiciel · USTHB · 5e année GL

<div class="mt-8 p-4 rounded-lg bg-blue-50 border-l-4 border-blue-700 text-sm text-slate-800">

**Objectif :** modéliser la concurrence et les ressources par graphe biparti *(P, T, Pre, Post, M₀)*, analyser l'équation d'état *M' = M₀ + C · S*, vérifier les propriétés sur le graphe des marquages *G = (V, E)* et manipuler les extensions (arcs inhibiteurs, RdP colorés, temporels, stochastiques, hiérarchiques).

</div>

---
layout: two-cols
---

# 1. Motivation & concepts modélisés

<div class="text-sm leading-snug">

Créés en **1962** par **C. A. Petri**, les RdP représentent les **états**, les **ressources** et les **interactions concurrentes** :

1. **Parallélisme** : activités indépendantes sans attente mutuelle.
2. **Synchronisation** : coordination requise pour déclencher une action.
3. **Choix non déterministe** : plusieurs transitions possibles sans priorité.
4. **Partage de ressources** : accès concurrent à une capacité limitée.
5. **Communication** : échange de messages entre processus.
6. **Causalité** : un événement rend possibles les suivants.

</div>

::right::

<div class="ml-4 mt-10 p-4 rounded-lg bg-emerald-50 border border-emerald-200 text-sm text-slate-800">

### Atouts de l'analyse formelle

- **Visuel & intuitif** : flux de jetons et conflits lisibles graphiquement.
- **Propriétés vérifiables** :
  - absence de blocage (*deadlock*) ;
  - réversibilité vers l'état initial ;
  - disponibilité permanente des services (*vivacité*).
- **Trois appuis mathématiques** : théorie des graphes, algèbre linéaire et théorie des langages.

</div>

---
layout: two-cols
---

# 2. Syntaxe : graphe biparti orienté

<div class="text-sm leading-snug">

Un **réseau de Petri marqué** est $R = (P, T, \text{Pre}, \text{Post}, M_0)$ avec $P \cap T = \emptyset$ :

- $P = \{p_1, \dots, p_n\}$ : ensemble fini de **places** (cercles)
- $T = \{t_1, \dots, t_m\}$ : ensemble fini de **transitions** (rectangles)
- $\text{Pre}, \text{Post} : P \times T \to \mathbb{N}$ : poids des arcs ($1$ par défaut)
- $M_0 : P \to \mathbb{N}$ : **marquage initial** (jetons)

</div>

<div class="mt-2 p-2 rounded bg-amber-50 border-l-4 border-amber-600 text-xs text-slate-800">

**Note de cours (diapo 6) :** le support note parfois <i>T × P</i> et réutilise l'indice <i>n</i> pour <i>T</i> ; les matrices des diapos 18–29 confirment bien <i>P × T → ℕ</i> et <i>|T| = m</i>.

</div>

::right::

<div class="ml-4 mt-4 text-xs text-slate-800">

### Les 5 éléments constitutifs

| Élément | Rôle | Exemple (réservation) |
| --- | --- | --- |
| **Place** | Condition ou ressource | `PlacesDisponibles`, `DemandesEnAttente` |
| **Transition** | Événement atomique | `ConfirmerReservation`, `RejeterDemande` |
| **Arc orienté** | Pré/postcondition | `P_disp → t_confirmer → P_conf` |
| **Jeton** | Unité anonyme de ressource | 1 jeton = 1 place libre (pas un ID client) |
| **Marquage** | Vecteur d'état global | <i>M₀</i> = (3, 2, 0, 0)ᵀ |

</div>

---

# Structure, dynamique & analyse des RdP

<div class="flex justify-center mt-2">
  <img src="/reseau-petri-dynamique.png" alt="Synthèse des réseaux de Petri : franchissement, matrice d'incidence, arc inhibiteur et graphe des marquages" class="max-h-104 rounded-lg shadow-sm border border-slate-200" />
</div>

<!--
Vue unifiée : (1) règle locale de franchissement, (2) équation d'état C = Post - Pre, (3) test à zéro par arc inhibiteur, (4) graphe des marquages G = (V, E).
-->

---
layout: two-cols
---

# 3. Règle de franchissement

Une transition $t \in T$ est **sensibilisée** (franchissable) sous $M$ si et seulement si :

$$
\forall p \in P, \quad M(p) \ge \text{Pre}(p, t)
$$

Lors du **franchissement** $M[t\rangle M'$, les jetons requis sont retirés en entrée et déposés en sortie :

$$
\forall p \in P, \quad M'(p) = M(p) - \text{Pre}(p, t) + \text{Post}(p, t)
$$

::right::

<div class="ml-4 mt-6 space-y-3 text-xs text-slate-800">

<div class="p-3 rounded-lg bg-emerald-50 border-l-4 border-emerald-700">

**Cas franchissable :** sur *(P<sub>disp</sub>, P<sub>att</sub>, P<sub>conf</sub>)* avec *M₀* = (1, 1, 0)ᵀ, la transition *t₂* (`ConfirmerReservation`) exige (1, 1, 0)ᵀ :
- *M₀ ≥ Pre(·, t₂)* → **sensibilisée**
- Après tir : *M₁* = (1, 1, 0)ᵀ − (1, 1, 0)ᵀ + (0, 0, 1)ᵀ = **(0, 0, 1)ᵀ**

</div>

<div class="p-3 rounded-lg bg-red-50 border-l-4 border-red-700">

**Cas bloqué :** si *M₀* = (0, 1, 0)ᵀ, *M₀(P<sub>disp</sub>)* = 0 &lt; 1.
Le réseau empêche structurellement de consommer une place inexistante.

</div>

</div>

---

# Simulateur interactif : Système de réservation

Franchissez les transitions, activez ou désactivez l'**arc inhibiteur** sur `Rejeter` et observez la conservation et les blocages :

<PetriNetSimulator class="mt-2" />

<!--
Faire d'abord t2 (Confirmer) jusqu'à P_disp = 0 pour voir t4 (Rejeter) se débloquer grâce à l'arc inhibiteur, puis désactiver "Guichet t1 ouvert" et vider P_att/P_conf pour provoquer un deadlock.
-->

---

# 4. Matrice d'incidence & équation d'état

Pour $n = |P|$ places et $m = |T|$ transitions, on définit $C = \text{Post} - \text{Pre} \in \mathbb{Z}^{n \times m}$ et pour une séquence $\sigma$ de vecteur caractéristique $S \in \mathbb{N}^m$ :

$$
C = \begin{pmatrix} -1 & 1 & 0 \\ 1 & -1 & 0 \\ 0 & 1 & -1 \\ 0 & -1 & 1 \end{pmatrix}, \qquad M' = M_0 + C \cdot S
$$

Pour $M_0 = (1, 0, 0, 1)^T$ et $\sigma = t_1 t_2 t_1$ ($S = (2, 1, 0)^T$) : $M' = (0, 1, 1, 0)^T$.

<div class="grid grid-cols-2 gap-3 mt-3 text-xs text-slate-800">
  <div class="p-3 rounded-lg bg-purple-50 border-l-4 border-purple-700">
    <div class="font-bold text-purple-900 mb-1">P-invariants (wᵀ · C = 0) & T-invariants (C · v = 0)</div>
    <i>M(p₁) + M(p₂) = 1</i> et <i>M(p₃) + M(p₄) = 1</i> restent constants pour tout marquage accessible ; <i>v</i> = (1, 1, 1)ᵀ correspond au cycle <i>t₂ t₁ t₃</i>.
  </div>
  <div class="p-3 rounded-lg bg-amber-50 border-l-4 border-amber-700">
    <div class="font-bold text-amber-900 mb-1">Condition nécessaire, NON suffisante</div>
    <i>C</i> ignore l'ordre des tirs et masque les boucles (<i>Pre(p₂, t₃) = Post(p₂, t₃) = 1 ⇒ C(p₂, t₃) = 0</i>).
  </div>
</div>

---

# Laboratoire algébrique : M' = M₀ + C · S

Testez la séquence du cours `t1 t2 t1`, le cycle `t1 t2 t1 t3` et le piège `t3 seule` (irréalisable malgré l'équation algébrique) :

<IncidenceMatrixLab class="mt-2" />

---

# 5. Graphe des marquages G = (V, E)

Le graphe des marquages explore l'ensemble exact des marquages accessibles $V = \text{Reach}(M_0) = M_0[\rangle$ depuis $M_0 = (1, 0, 0, 1)^T$ :

<div class="flex justify-center my-3">

```mermaid {theme: 'default', scale: 0.85}
flowchart LR
    M0["M0: (1, 0, 0, 1)"] -->|t1| M1["M1: (0, 1, 0, 1)"]
    M1 -->|t2| M2["M2: (1, 0, 1, 0)"]
    M2 -->|t1| M3["M3: (0, 1, 1, 0)"]
    M3 -->|t3| M1
```

</div>

<div class="grid grid-cols-2 gap-3 text-xs text-slate-800 mt-3">
  <div class="p-3 rounded-lg bg-emerald-50 border border-emerald-200">
    <strong>Ce que montre le graphe :</strong> une fois <i>t₁</i> franchie, le réseau cycle indéfiniment entre <i>M₁</i>, <i>M₂</i> et <i>M₃</i> (aucun blocage, toutes les transitions restent vivantes).
  </div>
  <div class="p-3 rounded-lg bg-red-50 border border-red-200">
    <strong>Nuance clé :</strong> aucun arc ne revient vers <i>M₀</i> = (1, 0, 0, 1). Ce réseau est donc sûr et vivant, mais <strong>non réversible</strong> (note : la diapo 31 imprime par coquille <i>M₀</i> au lieu de <i>M₁</i>).
  </div>
</div>

---

# Les sept propriétés comportementales vérifiables

<div class="text-xs leading-snug [&_td]:py-1 [&_th]:py-1 mt-1">

| Propriété | Formulation formelle | Signification | Ex. cours (4 places) |
| --- | --- | --- | --- |
| **Accessibilité** | $\exists \sigma,\; M_0 \xrightarrow{\sigma} M$ | L'état cible $M$ est-il atteignable ? | $4$ états dans $M_0[\rangle$ |
| **Bornitude** ($k$-borné) | $\forall M \in \text{Reach}(M_0), \forall p,\; M(p) \le k$ | Aucune place ne croît à l'infini | Borné ($k = 1$) |
| **Sûreté** (Safeness) | $\forall M \in \text{Reach}(M_0), \forall p,\; M(p) \le 1$ | Exclusion mutuelle ($1$-borné) | **Oui** (sûr) |
| **Conservation** | $\sum w_p M(p) = \text{cste}$ | Capacité constante ($P_{\text{disp}} + P_{\text{conf}} = K$) | **Oui** ($\sum M = 2$) |
| **Vivacité** (Liveness) | $\forall M, \forall t, \exists M' \in M[\rangle : \text{Enabled}(M', t)$ | Toute action reste réactivable | **Oui** (cycle $t_2 t_1 t_3$) |
| **Blocage** (Deadlock) | $\forall t \in T,\; \neg\text{Enabled}(M, t)$ | État puits sans transition tirable | **Aucun** blocage |
| **Réversibilité** | $\forall M \in \text{Reach}(M_0),\; M \xrightarrow{\sigma} M_0$ | Retour toujours possible à $M_0$ | **Non réversible** |

</div>

---
layout: two-cols
---

# 6. Extensions des réseaux de Petri

Un RdP classique teste uniquement la **présence** de jetons ($M(p) \ge \text{Pre}(p, t)$), pas leur **absence**.

L'**arc inhibiteur** (`---o`) réalise un **test à zéro** :
- actif ssi $M(p) = 0$ (ou $< \text{seuil}$) ;
- bloque $t$ si $M(p) \ge 1$ ;
- **ne consomme aucun jeton** au tir.

<div class="mt-3 p-2.5 rounded bg-red-50 border-l-4 border-red-700 text-xs text-slate-800">

**Application :** `RejeterReservation` ne devient franchissable que lorsque `PlacesDisponibles` = 0.

</div>

::right::

<div class="ml-4 mt-4 text-xs text-slate-800">

### Panorama des extensions (diapo 53)

| Extension | Besoin adressé |
| --- | --- |
| **Arcs inhibiteurs** | Tester l'absence de jetons (test à zéro) |
| **RdP colorés** | Jetons typés portant des données (ID utilisateur) |
| **RdP temporels** | Délais, échéances (expiration après 10 min) |
| **RdP stochastiques** | Durées aléatoires, performance, abandon |
| **RdP hiérarchiques** | Modulariser un grand système en sous-réseaux |

</div>

---
layout: end
---

# Fin du Chapitre 5

Support synthétique PDF : `cours-refactored.pdf` · Slides interactives : Slidev
