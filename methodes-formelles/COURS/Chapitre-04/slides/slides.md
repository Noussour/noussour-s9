---
theme: default
colorSchema: light
title: Chapitre 4 — Automates et systèmes de transitions
info: |
  Méthodes formelles pour le génie logiciel · USTHB · 5e année GL
transition: slide-left
mdc: true
---

<!--
[click] Bienvenue au Chapitre 4 : Automates et systèmes de transitions. Ce support synthétise les définitions formelles (AFD, AFN, STE/LTS, Kripke, traces, accessibilité, composition parallèle) et propose deux simulateurs interactifs.
-->

# Chapitre 4 — Automates et systèmes de transitions

Méthodes formelles pour le génie logiciel · USTHB · 5e année GL

<div class="mt-8 p-4 rounded-lg bg-blue-50 border-l-4 border-blue-700 text-sm text-slate-800">

**Fil rouge :** modéliser un *système de réservation de places* afin de garantir qu'une demande confirmée ne soit jamais confirmée deux fois et qu'aucun état interdit (double attribution) ne soit atteignable.

</div>

---
layout: two-cols
---

# 1. Briques de base : État, Événement, Garde

Modéliser le comportement d'un logiciel exige quatre concepts complémentaires :

- **État** ($s \in S$) : situation abstraite (combinaison pertinente de variables, sans détails techniques superflus).
- **Événement / Action** ($e \in \text{Act}$) : occurrence qui déclenche une évolution (`soumettre`, `verifier`, `confirmer`, `rejeter`, `annuler`).
- **Garde** ($g$) : condition logique autorisant le tir d'une transition (`placesDisponibles > 0`).
- **Transition** : changement d'état autorisé $s \xrightarrow{e\;[g]} s'$.

::right::

<div class="ml-4 mt-8 p-4 rounded-lg bg-slate-50 border border-slate-200 text-sm text-slate-800 space-y-3">

### Propositions atomiques & Invariants

- **Proposition atomique** (<i>p</i> ∈ AP) : variable booléenne ∈ {vrai, faux} qualifiant un état.
- **Invariant d'état** : propriété vraie dans tout état valide :
  - `0 ≤ placesDisponibles ≤ capacite`
  - `placesDisponibles + reservationsConfirmees = capacite`

</div>

<!--
Distinguer clairement l'état (situation : EnAttente) de l'événement (action : confirmer). Rappeler que les invariants doivent être adaptés en cas d'annulations ou de réservations temporaires.
-->

---
layout: two-cols
---

# 2. Automates finis : AFD et AFN

Un **automate fini** reconnaît un langage $\mathcal{L}(A) \subseteq \Sigma^*$ à partir d'un mot d'entrée $w \in \Sigma^*$ :

$$
A = (Q, \Sigma, \delta, q_0, F)
$$

- $Q$ : ensemble fini d'états ($q_0 \in Q$ initial, $F \subseteq Q$ finaux).
- $\Sigma$ : alphabet des événements / symboles d'entrée.
- **AFD complet** : $\delta : Q \times \Sigma \to Q$ (fonction totale).
- **AFD partiel** : au plus un successeur par couple $(q, a)$.
- **AFN** : $\delta : Q \times \Sigma \to \mathcal{P}(Q)$ (plusieurs transitions possibles).

::right::

<div class="ml-4 mt-6">

```mermaid {theme: 'default', scale: 0.92}
stateDiagram-v2
    [*] --> EnAttente : Début
    EnAttente --> Confirmee : placesDisponibles > 0
    EnAttente --> Rejetee : placesDisponibles = 0
```

<div class="mt-4 p-3 rounded-lg bg-amber-50 border-l-4 border-amber-600 text-xs text-slate-800">

**Attention :** un état *terminal* métier (`Confirmee`) peut avoir des transitions sortantes dans un modèle étendu (ex. `annuler`). De plus, **non-déterminisme ≠ probabilités**.

</div>

</div>

---

# 3. Du Système de Transitions au LTS & Structure de Kripke

Les systèmes réactifs et concurrents dépassent le cadre d'un mot d'entrée fini :

<div class="grid grid-cols-3 gap-3 text-xs my-4 text-slate-800">
  <div class="p-3 rounded-lg bg-blue-50 border border-blue-200">
    <div class="font-bold text-blue-900 mb-1">Système de transitions <i>T</i></div>
    <i>T</i> = (<i>S</i>, →, <i>S</i><sub>0</sub>)<br/>
    Relation → ⊆ <i>S</i> × <i>S</i> sans alphabet obligatoire (diapos 33–34).
  </div>
  <div class="p-3 rounded-lg bg-purple-50 border border-purple-200">
    <div class="font-bold text-purple-900 mb-1">STE / LTS complet</div>
    Cours : ⟨<i>S</i>, <i>S</i><sub>0</sub>, <i>E</i>, <i>R</i>⟩<br/>
    Général : (<i>S</i>, Act, →, <i>I</i>, AP, <i>L</i>) avec étiquetage <i>L</i> : <i>S</i> → 2<sup>AP</sup>.
  </div>
  <div class="p-3 rounded-lg bg-emerald-50 border border-emerald-200">
    <div class="font-bold text-emerald-900 mb-1">Structure de Kripke</div>
    (<i>S</i>, →, <i>I</i>, AP, <i>L</i>)<br/>
    Cas orienté états où Act est omis et → est totale (base de CTL/LTL).
  </div>
</div>

<div class="mt-2 p-3 rounded-lg bg-slate-50 border border-slate-200 text-xs text-slate-800">

**Note sur le support (diapo 16) :** la notation $\langle S, S_0, E, R \rangle$ avec $S_0 \subset S$ et $R \subset S \times E \times S$ utilise $\subset$ au sens large ($\subseteq$).

</div>

---

# Vue d'ensemble : LTS → Traces, Non-déterminisme & Composition

<div class="flex justify-center mt-2">
  <img src="/systeme-transitions-traces.png" alt="LTS vers traces, non-déterminisme, deadlocks et composition parallèle" class="max-h-104 rounded-lg shadow-sm border border-slate-200" />
</div>

<!--
Expliquer la chaîne complète : un LTS (S, Act, ->, I, AP, L) à gauche engendre des traces d'états et de propositions atomiques L(s), peut présenter du non-déterminisme sur une même action, des puits (deadlocks), et se composer en parallèle.
-->

---
layout: two-cols
---

# 4. Exécutions, Traces & Deadlock

- **Exécution** ($\pi$) : séquence finie ou infinie $s_0 \xrightarrow{a_1} s_1 \xrightarrow{a_2} s_2 \dots$ avec $s_0 \in I$.
- **Trace observable** : projection $\text{trace}(\pi) = L(s_0) L(s_1) L(s_2) \dots$
- **Traces finies vs. infinies** : indispensables pour les logiciels fonctionnant en continu.
- **Utilité** : scénarios valides, transitions manquantes, séquences interdites, **contre-exemples**.

::right::

<div class="ml-4 mt-6 space-y-3 text-xs text-slate-800">

<div class="p-3 rounded-lg bg-emerald-50 border border-emerald-200">
  <div class="font-bold text-emerald-900 mb-1">Traces valides (modèle à 4 états E, A, C, R)</div>
  <code>E → A → C</code> (confirmation) · <code>E → A → R</code> (rejet)
</div>

<div class="p-3 rounded-lg bg-red-50 border border-red-300">
  <div class="font-bold text-red-900 mb-1">Séquence invalide &amp; Deadlock</div>
  • <code>E → C</code> est <strong>invalide</strong> (absente de → dans ce modèle).<br/>
  • <strong>Deadlock (puits)</strong> : état <i>s</i> tel que post(<i>s</i>) = ∅ (aucune transition sortante).
</div>

<div class="p-3 rounded-lg bg-amber-50 border border-amber-300">
  <div class="font-bold text-amber-900 mb-1">Action-déterminisme</div>
  |post(<i>s</i>, <i>a</i>)| ≤ 1 pour tout <i>s</i>, <i>a</i>. Dès qu'une même action mène à ≥ 2 états, le modèle est non-déterministe.
</div>

</div>

---

# Labo interactif 1 : Explorateur de LTS, Traces & Deadlock

Cliquez sur les transitions activables pour construire une trace, observer $L(s)$, détecter le non-déterminisme et atteindre un deadlock :

<TransitionSystemExplorer class="mt-2" />

<!--
Faire tester : 1) Mode non-déterministe depuis s0 : l'action verifier apparaît deux fois (-> s1 et -> s2). Cliquer verifier -> s2 montre un deadlock post(s2) = vide. 2) Basculer vers le LTS déterministe pour voir un système sans deadlock.
-->

---

# 5. Accessibilité et Vérification d'États Interdits

Un état $s$ est **accessible** depuis $s_0 \in S_0$ s'il existe une séquence de $0, 1$ ou plusieurs transitions menant de $s_0$ à $s$ ($s_0 \to^* s$) :

$$
\text{Reach}(S_0) = \{ s \in S \mid \exists s_0 \in S_0,\; s_0 \to^* s \}
$$

<div class="flex justify-center my-2">

```mermaid {theme: 'default', scale: 0.78}
flowchart LR
    S0["s₀ ∈ S₀ (0 pas : s₀ →* s₀)"] --> A["A : Traitement"]
    A --> C["C : Confirmée"]
    A --> R["R : Rejetée"]
    D["D : Double attribution (Interdit)"]
    style D fill:#fee2e2,stroke:#b91c1c,stroke-dasharray: 5 5,color:#7f1d1d
```

</div>

<div class="grid grid-cols-2 gap-3 text-xs mt-2 text-slate-800">
  <div class="p-3 rounded-lg bg-blue-50 border border-blue-200">
    <strong>États inaccessibles :</strong> révèlent une transition manquante, une garde impossible à satisfaire ou du code mort.
  </div>
  <div class="p-3 rounded-lg bg-emerald-50 border border-emerald-200">
    <strong>Sûreté par état interdit <i>D</i> :</strong> vérifier ∀ <i>s</i> ∈ Reach(<i>S</i><sub>0</sub>), <i>s</i> ≠ <i>D</i> (soit <i>D</i> ∉ Reach(<i>S</i><sub>0</sub>)).
  </div>
</div>

---

# 6. Composition parallèle : Entrelacement vs. Synchronisation

Pour modéliser plusieurs composants concurrents ($TS_1 \parallel_H TS_2$), les états sont des paires $(s_1, s_2) \in S_1 \times S_2$ et $L(s_1, s_2) = L_1(s_1) \cup L_2(s_2)$ :

<div class="grid grid-cols-2 gap-4 text-xs my-3 text-slate-800">
  <div class="p-3.5 rounded-lg bg-blue-50 border border-blue-200">
    <div class="font-bold text-blue-900 text-sm mb-1">🔀 Entrelacement (<i>a</i> ∉ <i>H</i>)</div>
    Un seul composant progresse pour une action locale :<br/>
    <code>(s₁, s₂) --a→ (s₁', s₂)</code> &nbsp;ou&nbsp; <code>(s₁, s₂) --b→ (s₁, s₂')</code>
  </div>
  <div class="p-3.5 rounded-lg bg-purple-50 border border-purple-300">
    <div class="font-bold text-purple-900 text-sm mb-1">🔗 Synchronisation (<i>a</i> ∈ <i>H</i>)</div>
    Rendez-vous simultané sur une action partagée <i>H</i> :<br/>
    <code>(s₁, s₂) --a→ (s₁', s₂')</code> &nbsp;ssi&nbsp; <i>s</i>₁ →<sub>1</sub><sup><i>a</i></sup> <i>s</i>₁' et <i>s</i>₂ →<sub>2</sub><sup><i>a</i></sup> <i>s</i>₂'
  </div>
</div>

<v-click>

<div class="p-3 rounded-lg bg-amber-50 border-l-4 border-amber-600 text-xs text-slate-800">

**Conséquences :** l'espace d'états atteint jusqu'à $|S_1| \times |S_2|$ (**explosion combinatoire**), et une attente mutuelle sur $H$ peut provoquer un **deadlock synchronisé**.

</div>

</v-click>

---

# Labo interactif 2 : Composition parallèle $TS_1 \parallel_H TS_2$

Comparez la composition synchronisée sur $H = \{\text{lock}\}$ et l'entrelacement pur ($H = \emptyset$) :

<ParallelCompositionDemo class="mt-2" />

<!--
En mode synchronisé, montrer que 'lock' est bloqué tant que T1 n'est pas en Prete ET T2 en Verifiee. En mode entrelacement pur, T1 peut passer à Confirmee alors que T2 est encore Libre (incohérence).
-->

---

# 7. Synthèse des modèles du Chapitre 4

| Modèle | Signature formelle | Usage principal |
| --- | --- | --- |
| **AFD / AFN** | $(Q, \Sigma, \delta, q_0, F)$ | Reconnaissance de mots sur $\Sigma^*$, cycle de vie isolé |
| **Système de transitions** | $T = (S, \to, S_0)$ | Évolutions générales, traces et accessibilité |
| **STE / LTS** | $\langle S, S_0, E, R\rangle$ / $(S, \text{Act}, \to, I, \text{AP}, L)$ | Actions étiquetées, observations $\text{AP}$, deadlocks |
| **Structure de Kripke** | $(S, \to, I, \text{AP}, L)$ ($\to$ totale) | Vérification CTL / LTL orientée états |
| **Composition parallèle** | $TS_1 \parallel_H TS_2$ sur $S_1 \times S_2$ | Systèmes concurrents (entrelacement + synchro) |

---
layout: end
---

# Fin du Chapitre 4

Support synthétique PDF : `cours-refactored.pdf` · Slides interactives : Slidev
