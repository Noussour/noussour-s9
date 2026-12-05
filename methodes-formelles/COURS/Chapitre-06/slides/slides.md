---
theme: default
colorSchema: light
title: Chapitre 6 — Logiques temporelles et technique de model-checking
info: |
  Méthodes formelles pour le génie logiciel · USTHB · 5e année GL
transition: slide-left
mdc: true
---

<!--
[click] Bienvenue au Chapitre 6 (numéroté Chapter 5 sur la diapo titre du support). Nous passons de la modélisation (RdP) à la spécification et vérification temporelle (LTL, CTL, Model Checking).
-->

# Chapitre 6 — Logiques temporelles & Model Checking

Méthodes formelles pour le génie logiciel · USTHB · 5e année GL

<div class="mt-8 p-4 rounded-lg bg-blue-50 border-l-4 border-blue-700 text-sm text-slate-800">

**Objectif :** formaliser le comportement dynamique dans le temps (**LTL** et **CTL**), comparer temps linéaire et temps arborescent, et maîtriser les algorithmes de **Model Checking** (*M* ⊨ *φ*).

</div>

---
layout: two-cols
---

# 1. Pourquoi les logiques temporelles ?

Un réseau de Petri montre les transitions **activables**, mais pas ce qui est **garanti** à l'exécution :

- **Scénario :** 1 place, $U_1$ confirmé, $U_2$ en attente.
- $U_1$ annule $\implies$ `Confirmer_U2` est activable, mais $U_3$ peut passer devant $U_2$ !
- **Règle de vivacité (LTL) :**

$$G\big((\text{Annul}_{U_1} \land \text{Att}_{U_2}) \to F\,\text{Conf}_{U_2}\big)$$

- **Temps qualitatif** (LTL/CTL) vs **métrique** (délais `< 5 min` $\implies$ RdP temporisé).

::right::

<div class="ml-4 mt-6 p-4 rounded-lg bg-slate-50 border border-slate-200 text-xs text-slate-800">

### Les 4 contraintes du système de réservation

| Contrainte | Classe | Exigence |
| --- | --- | --- |
| **C1** | Sûreté | Pas de double réservation |
| **C2** | Vivacité | Réattribution à *U2* après annulation de *U1* |
| **C3** | Conservation | Une place libérée n'est jamais perdue |
| **C4** | Vivacité globale | Toute demande finit par être traitée |

<div class="mt-3 p-2.5 rounded bg-amber-50 border-l-4 border-amber-600 text-slate-800">
  <strong>Complémentarité :</strong> les RdP décrivent le <em>modèle</em> ; les logiques temporelles expriment les <em>propriétés</em> sur ses exécutions.
</div>

</div>

---
layout: two-cols
---

# 2. Structures de Kripke

<div class="text-sm leading-snug">

On représente le système par un quintuplet $K = (S, S_0, R, \text{AP}, L)$ :

- $S$ : ensemble fini d'états.
- $S_0 \subseteq S$ : états initiaux.
- $R \subseteq S \times S$ : transition totale (tout état a un successeur).
- $\text{AP}$ : propositions atomiques.
- $L : S \to 2^{\text{AP}}$ : propositions vraies par état.

Exécution : chemin infini $\sigma = s_0, s_1, s_2, \dots$ avec $(s_i, s_{i+1}) \in R$.

</div>

::right::

<div class="ml-4 mt-1 text-xs text-slate-800">

```mermaid {theme: 'default', scale: 0.65}
flowchart TD
    S0(("s0 : Annul_U1, Att_U2")) --> S1(("s1 : Att_U2"))
    S0 --> S2(("s2 : Branche 2"))
    S1 --> S3(("s3 : Conf_U2"))
    S1 --> S4(("s4 : Att_U2"))
    S2 --> S5(("s5 : Autre"))
    S3 --> S3
    S4 --> S4
    S5 --> S5
    style S3 fill:#d1fae5,stroke:#047857,color:#065f46
    style S4 fill:#fee2e2,stroke:#dc2626,color:#991b1b
```

<div class="mt-2 p-2 rounded bg-blue-50 border border-blue-200 text-slate-800">
  <strong>Note de notation :</strong> la diapo 55 écrit <i>K</i> = (<i>S</i>, <i>s</i><sub>0</sub>, <i>R</i>, <i>AP</i>, <i>L</i>,) ; on distingue rigoureusement <i>S</i><sub>0</sub> ⊆ <i>S</i> (ensemble) d'un état unique <i>s</i><sub>0</sub> ∈ <i>S</i>.
</div>

</div>

---

# 3. Logique Temporelle Linéaire (LTL)

LTL raisonne sur **une exécution infinie à la fois** $\sigma = s_0 \to s_1 \to s_2 \to \dots$ ($\forall \sigma,\, \sigma \models \varphi$).

<div class="text-xs leading-snug [&_td]:py-1 [&_th]:py-1 mt-1">

| Opérateur | Sémantique ($\sigma, i \models \dots$) | Signification |
| --- | --- | --- |
| $X\varphi$ (**Next**) | $\sigma, i+1 \models \varphi$ | Vraie à l'état suivant |
| $F\varphi$ (**Eventually**) | $\exists j \ge i,\; \sigma, j \models \varphi$ | Vraie à un instant futur (ou actuel) |
| $G\varphi$ (**Globally**) | $\forall j \ge i,\; \sigma, j \models \varphi$ | Toujours vraie à partir de $i$ |
| $\varphi\, U\, \psi$ (**Until**) | $\exists j \ge i,\; (\sigma, j \models \psi \land \forall k \in [i, j),\, \sigma, k \models \varphi)$ | $\varphi$ reste vraie jusqu'à ce que $\psi$ survienne |
| $\varphi\, R\, \psi$ / $\varphi\, W\, \psi$ | $\neg(\neg\varphi\, U\, \neg\psi)$ / $(\varphi\, U\, \psi) \lor G\varphi$ | *Release* (dual) / *Weak Until* |

</div>

<div class="grid grid-cols-3 gap-2.5 mt-2 text-xs text-slate-800">
  <div class="p-2 rounded-lg bg-emerald-50 border border-emerald-200">
    <div class="font-bold text-emerald-900">Sûreté (Safety)</div>
    <code>G ¬p</code> : rien de mauvais n'arrive jamais.
  </div>
  <div class="p-2 rounded-lg bg-blue-50 border border-blue-200">
    <div class="font-bold text-blue-900">Vivacité (Liveness)</div>
    <code>F p</code> ou <code>G(req → F rep)</code> : le bon événement arrive.
  </div>
  <div class="p-2 rounded-lg bg-purple-50 border border-purple-200">
    <div class="font-bold text-purple-900">Équité (Fairness)</div>
    <code>GF p</code> (infiniment souvent) et <code>FG p</code> (persistance).
  </div>
</div>

<!--
Attention à la coquille de la diapo 29 sur p U q : c'est q qui devient vraie (et non p), tandis que p reste vraie jusqu'à cette position.
-->

---
layout: two-cols
---

# 4. Logique Temporelle Arborescente (CTL)

CTL déroule $K$ en un **arbre de calcul** infini et associe obligatoirement un **quantificateur** à un **opérateur temporel** :

- **Formules d'état** $\Phi$ : $p \mid \neg \Phi \mid \Phi_1 \land \Phi_2 \mid A\Psi \mid E\Psi$
- **Formules de chemin** $\Psi$ : $X\Phi \mid F\Phi \mid G\Phi \mid \Phi_1 U \Phi_2$

<div class="mt-3 p-3 rounded bg-indigo-50 border-l-4 border-indigo-700 text-xs text-slate-800">

**Capacité vs. Garantie :**
- **E (∃)** : *au moins un* chemin (ce que le système **peut** faire).
- **A (∀)** : *tous* les chemins (ce que le système **garantit**).

</div>

::right::

<div class="ml-4 mt-4 text-xs text-slate-800">

| Paire | Équiv. | Lecture depuis l'état courant $s$ |
| --- | --- | --- |
| $EX\,\varphi$ / $AX\,\varphi$ | $\exists X$ / $\forall X$ | $\varphi$ vraie au prochain état (un / tous) |
| $EF\,\varphi$ / $AF\,\varphi$ | $\exists F$ / $\forall F$ | $\varphi$ atteignable dans le futur (un / tous) |
| $EG\,\varphi$ / $AG\,\varphi$ | $\exists G$ / $\forall G$ | $\varphi$ invariante le long d'un / tout chemin |
| $E[\varphi\, U\, \mu]$ / $A[\varphi\, U\, \mu]$ | $\exists U$ / $\forall U$ | $\varphi$ tient jusqu'à ce que $\mu$ devienne vraie |

<div class="mt-3 p-2.5 rounded bg-amber-50 border border-amber-300 text-slate-800">
  <strong>Sur la réservation :</strong> <i>EF</i> Conf<sub>U2</sub> est <strong>Vrai</strong> (branche <i>s</i><sub>3</sub>), mais <i>AF</i> Conf<sub>U2</sub> est <strong>Faux</strong> (boucle d'attente <i>s</i><sub>4</sub>).
</div>

</div>

---

# LTL vs. CTL & Architecture du Model Checking

<div class="flex justify-center mt-2">
  <img src="/ltl-vs-ctl-model-checking.png" alt="Temps linéaire LTL vs Temps arborescent CTL et pipeline de Model Checking" class="max-h-104 rounded-lg shadow-sm border border-slate-200" />
</div>

---

# Pouvoir d'expression : LTL et CTL sont incomparables

Aucune des deux logiques ne contient l'autre ; toutes deux sont incluses dans $\text{CTL}^*$.

<div class="grid grid-cols-2 gap-3 mt-2 text-xs text-slate-800">
  <div class="p-2.5 rounded-lg bg-blue-50 border border-blue-200">
    <div class="font-bold text-blue-900 mb-1">En LTL mais pas en CTL</div>
    <strong>Persistance :</strong> <code>FG p</code> (« sur toute trace, <i>p</i> finit par rester toujours vraie »).<br />
    La formule CTL <code>AF AG p</code> est <em>strictement plus forte</em> que <code>FG p</code>.
  </div>
  <div class="p-2.5 rounded-lg bg-purple-50 border border-purple-200">
    <div class="font-bold text-purple-900 mb-1">En CTL mais pas en LTL</div>
    <strong>Réinitialisabilité :</strong> <code>AG EF p</code> (« depuis tout état atteignable, on peut toujours revenir à <i>p</i> »).<br />
    LTL ne peut pas quantifier existentiellement sur les branches.
  </div>
</div>

<div class="text-xs leading-snug [&_td]:py-1 [&_th]:py-1 mt-2">

| Critère | LTL | CTL |
| --- | --- | --- |
| **Temps** | Linéaire (séquences $\sigma$) | Arborescent (arbre des chemins) |
| **Syntaxe** | $X, F, G, U$ librement imbriqués | Paires $\{A, E\} \times \{X, F, G, U\}$ |
| **Algorithme** | Automate de Büchi / modèles ultimement périodiques | Algorithme d'étiquetage par points fixes |
| **Complexité combinée** | **PSPACE-complet** | **P-complet** : $O(\lvert R\rvert \cdot \lvert\varphi\rvert)$ |

</div>

---

# Laboratoire 1 : Explorateur interactif LTL & CTL

Cliquez sur un état de la structure de Kripke, comparez les formules et testez l'effet de l'équité :

<TemporalLogicExplorer class="mt-2" />

---

# 5. Technique de Model Checking : $M \models \varphi$

<div class="flex justify-center mt-3 mb-4">

```mermaid {theme: 'default', scale: 0.78}
flowchart LR
    S1["1. Modélisation\nStructure K"] --> S2["2. Spécification\nFormule LTL / CTL"]
    S2 --> S3["3. Algorithme\nBüchi / Étiquetage"]
    S3 --> OK["4a. M ⊨ φ\nSatisfait"]
    S3 --> KO["4b. M ⊭ φ\nContre-exemple"]
    KO --> S5["5. Analyse & Correction\ndu modèle"]
```

</div>

<div class="grid grid-cols-3 gap-3 text-xs text-slate-800">
  <div class="p-3 rounded-lg bg-slate-50 border border-slate-200">
    <div class="font-bold text-slate-900 mb-1">Satisfiabilité (SAT φ)</div>
    Existe-t-il <em>au moins un</em> modèle où <i>φ</i> est vraie ?
  </div>
  <div class="p-3 rounded-lg bg-slate-50 border border-slate-200">
    <div class="font-bold text-slate-900 mb-1">Validité (⊨ φ)</div>
    La formule <i>φ</i> est-elle vraie dans <em>tous</em> les modèles ?
  </div>
  <div class="p-3 rounded-lg bg-emerald-50 border border-emerald-200">
    <div class="font-bold text-emerald-900 mb-1">Model Checking (M ⊨ φ)</div>
    Le modèle <em>donné M</em> satisfait-il <i>φ</i> ?
  </div>
</div>

---
layout: two-cols
---

# 6. Algorithmes : LTL vs. CTL

### LTL : modèles ultimement périodiques & Büchi

- Toute formule LTL satisfiable admet un modèle en **lasso** $u \cdot v^\omega$ (préfixe fini + boucle infinie).
- **Méthode :** construire l'automate de Büchi $\mathcal{A}_{\neg\varphi}$, faire le produit $M \times \mathcal{A}_{\neg\varphi}$, chercher un cycle acceptant (= contre-exemple).
- **Complexité :** **PSPACE-complet** (taille de $\mathcal{A}_{\neg\varphi}$ en $2^{O(|\varphi|)}$).

::right::

<div class="ml-4 mt-4 text-xs text-slate-800">

### CTL : algorithme d'étiquetage

- Calcule *bottom-up* l'ensemble `Sat(ψ)` des états satisfaisant chaque sous-formule $\psi$ de $\varphi$.
- Vérifie en sortie que tous les états initiaux appartiennent à `Sat(φ)` ($S_0 \subseteq \text{Sat}(\varphi)$).
- **Complexité :** **P-complet**, en temps linéaire combiné **$O(|R| \cdot |\varphi|)$**.

<div class="mt-3 p-2.5 rounded bg-blue-50 border-l-4 border-blue-700 text-slate-800">
  <strong>Variantes LTL :</strong> vérification d'un chemin (étiquetage sur <i>u</i> · <i>v</i><sup>ω</sup>), existentielle (∃<i>σ</i>) et universelle (∀<i>σ</i>).
</div>

</div>

---

# Algorithme d'étiquetage CTL : base `{EX, EU, EG}`

Tout opérateur CTL se réduit à `{¬, ∧, EX, EU, EG}` :

$$AX\varphi \equiv \neg EX(\neg\varphi) \qquad EF\varphi \equiv E[\top\, U\, \varphi] \qquad AF\varphi \equiv \neg EG(\neg\varphi) \qquad AG\varphi \equiv \neg EF(\neg\varphi)$$

<div class="grid grid-cols-3 gap-3 mt-3 text-xs text-slate-800">
  <div class="p-3 rounded-lg bg-blue-50 border border-blue-200">
    <div class="font-bold text-blue-900 mb-1">1. Prédécesseurs EX α</div>
    <code>Sat(EX α) = Pre(Sat(α))</code><br />
    États ayant au moins un successeur dans <code>Sat(α)</code>.
  </div>
  <div class="p-3 rounded-lg bg-emerald-50 border border-emerald-200">
    <div class="font-bold text-emerald-900 mb-1">2. Point fixe croissant EU</div>
    Départ <code>Z₀ = Sat(β)</code>.<br />
    <code>Z ← Z ∪ (Sat(α) ∩ Pre(Z))</code> jusqu'à stabilisation.
  </div>
  <div class="p-3 rounded-lg bg-purple-50 border border-purple-200">
    <div class="font-bold text-purple-900 mb-1">3. Point fixe décroissant EG</div>
    Départ <code>Z₀ = Sat(α)</code>.<br />
    <code>Z ← Z ∩ Pre(Z)</code> (élague les impasses) jusqu'au point fixe.
  </div>
</div>

<div class="mt-3 p-2.5 rounded bg-slate-100 border border-slate-300 text-xs font-mono text-slate-800">
  A[φ U ψ] ≡ ¬E[¬ψ U (¬φ ∧ ¬ψ)] ∧ ¬EG(¬ψ) &nbsp;|&nbsp; Condition d'acceptation : S₀ ⊆ Sat(φ)
</div>

---

# Laboratoire 2 : Étiquetage CTL pas à pas

Observez `Sat(φ)` se propager (point fixe croissant pour `EF` / `EU`, décroissant pour `EG`) :

<CtlLabelingStepper class="mt-2" />

---
layout: two-cols
---

# 7. Explosion d'états & Contre-exemples

Même si CTL est en $O(|R| \cdot |\varphi|)$, le nombre d'états $|S|$ explose exponentiellement avec la concurrence (**State Space Explosion**).

- **Maîtriser $|S|$ :**
  1. Abstraction pertinente du modèle.
  2. Réduction par **symétrie** (processus identiques).
  3. Réduction par **ordre partiel** (entrelacements indépendants).
  4. Simplification des formules.

::right::

<div class="ml-4 mt-6 p-4 rounded-lg bg-red-50 border border-red-200 text-xs text-slate-800">

### Valeur pratique du contre-exemple

Quand *M* ⊭ *φ*, le model-checker exhibe une trace (ou un sous-arbre) témoin permettant de :
1. **Localiser** la transition ou le conflit fautif.
2. **Comprendre** l'enchaînement indésirable.
3. **Corriger** le modèle (ex. garde, priorité, arc inhibiteur).
4. **Relancer** la vérification jusqu'à obtenir *M* ⊨ *φ*.

</div>

---
layout: end
---

# Fin du Chapitre 6

Support synthétique PDF : `cours-refactored.pdf` · Slides interactives : Slidev
