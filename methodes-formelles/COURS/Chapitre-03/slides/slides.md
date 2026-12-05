---
theme: default
colorSchema: light
title: Chapitre 3 — Logique de Hoare
info: |
  Méthodes formelles pour le génie logiciel · USTHB · 5e année GL
transition: slide-left
mdc: true
---

<!--
[click] Bienvenue au Chapitre 3 : Logique de Hoare pour la spécification et la vérification formelle de programmes impératifs.
-->

# Chapitre 3 — Logique de Hoare

Spécification et vérification formelle de programmes · USTHB · 5e année GL

<div class="mt-8 p-4 rounded-lg bg-blue-50 border-l-4 border-blue-700 text-sm text-slate-800">

**Objectif :** formaliser l'effet des instructions par des triplets `{P} C {Q}`, appliquer les règles d'inférence (affectation, séquence, conditionnelle, conséquence, boucle), calculer la précondition la plus faible (`wp`) et prouver invariant et terminaison en direct.

</div>

---

# 1. Motivation : système de réservation de places

Un événement propose **10 places**. Comment garantir les règles métier pour *toutes* les exécutions ?

<div class="flex justify-center my-2">

```mermaid {theme: 'default', scale: 0.68}
flowchart LR
    D["Demande (nbPlaces ≥ 0)"] --> G{"nbPlaces > 0 ?"}
    G -->|Oui| A["Attribuer place"] --> M["nbPlaces := nbPlaces - 1"] --> C["Confirmer (nbPlaces ≥ 0)"]
    G -->|Non| R["Rejeter (nbPlaces = 0, aucune confirmation)"]
```

</div>

<div class="grid grid-cols-2 gap-3 text-xs mt-3 text-slate-800">
  <div class="p-3 rounded-lg bg-red-50 border border-red-200">
    <div class="font-bold text-red-900 mb-1">4 défauts possibles sans preuve</div>
    <ul class="list-disc pl-4 space-y-0.5">
      <li>Compteur négatif (<code>places = -1</code>)</li>
      <li>Confirmation sans place disponible</li>
      <li>Compteur non décrémenté (<code>places = 10</code>)</li>
      <li>Confirmation sans attribution effective</li>
    </ul>
  </div>
  <div class="p-3 rounded-lg bg-emerald-50 border border-emerald-200">
    <div class="font-bold text-emerald-900 mb-1">Apport de la logique de Hoare</div>
    Raisonner mathématiquement sur chaque instruction pour prouver qu'aucune exécution ne peut violer ces invariants, au-delà de quelques tests.
  </div>
</div>

---

# 2. État, assertions et triplet de Hoare

Un **état** associe une valeur à chaque variable ; une instruction transforme un état en un autre ($x = 3 \xrightarrow{x := x + 2} x = 5$). Les **assertions** utilisent comparaisons, connecteurs ($\neg, \land, \lor, \Rightarrow, \Leftrightarrow$) et quantificateurs ($\forall, \exists$).

$$ {1|2|3|all}
\begin{aligned}
\text{Partielle} &: \{P\}\; C \;\{Q\} \quad \text{(si } P \text{ est vrai et si } C \text{ termine, alors } Q \text{ est vrai)} \\
\text{Totale} &: [P]\; C \;[Q] \quad \text{(} \{P\}\; C \;\{Q\} \text{ et } C \text{ termine toujours)} \\
\text{Réservation} &: \{0 \le \text{nbPlaces} \le 10 \land \text{nbPlaces} > 0\} \;\texttt{nbPlaces := nbPlaces - 1}\; \{0 \le \text{nbPlaces} \le 10\}
\end{aligned}
$$

<v-click>

<div class="mt-3 p-3 rounded-lg bg-amber-50 border-l-4 border-amber-600 text-xs text-slate-800">

**Nuance sur le support (Diapos 6 & 8) :** « *Q* sera vrai après l'exécution » décrit la **correction partielle** (la terminaison demande une preuve supplémentaire). De plus, la preuve complète des contrats schématiques exige de spécifier `attribuerPlace`, `confirmer` et `rejeter`.

</div>

</v-click>

<!--
[click] Correction partielle : conditionnelle à la terminaison.
[click] Correction totale : résultat + terminaison garantie.
[click] Exemple concret sur le compteur de places.
-->

---

# Vue d'ensemble : triplets, calcul wp et boucle

<div class="flex justify-center mt-2">
  <img src="/hoare-logique-boucle.png" alt="Triplet de Hoare, calcul rétrograde wp sur séquence et cycle d'invariant de boucle" class="max-h-104 rounded-lg shadow-sm border border-slate-200" />
</div>

<!--
De haut en bas : contrat {P} C {Q}, calcul rétrograde wp(C1;C2, Q) de droite à gauche, et cycle d'invariant/variante pour while B do C.
-->

---

# 3. Les quatre règles fondamentales de Hoare

$$ {1|2|3|4|all}
\begin{aligned}
\textbf{[Affectation]} &\quad \frac{}{\{Q[E / x]\}\; x := E \;\{Q\}} \qquad\qquad\quad
\text{ex. } \{x = 8\}\; x := x + 2 \;\{x = 10\} \\[6pt]
\textbf{[Séquence]} &\quad \frac{\{P\}\; C_1 \;\{R\} \qquad \{R\}\; C_2 \;\{Q\}}{\{P\}\; C_1 ; C_2 \;\{Q\}} \quad
\text{ex. } \{x = 2\}\; x := x + 1 ;\, y := x \cdot 2 \;\{x = 3 \land y = 6\} \\[6pt]
\textbf{[Condition]} &\quad \frac{\{P \land B\}\; C_1 \;\{Q\} \qquad \{P \land \neg B\}\; C_2 \;\{Q\}}{\{P\}\; \mathbf{if}\; B \;\mathbf{then}\; C_1 \;\mathbf{else}\; C_2 \;\{Q\}} \\[6pt]
\textbf{[Conséquence]} &\quad \frac{P \Rightarrow P' \qquad \{P'\}\; C \;\{Q'\} \qquad Q' \Rightarrow Q}{\{P\}\; C \;\{Q\}} \quad
\text{ex. } \{x = 5\}\; x := x + 1 \;\{x \ge 0\}
\end{aligned}
$$

<v-click>

<div class="mt-2 p-2.5 rounded-lg bg-amber-50 border-l-4 border-amber-600 text-xs text-slate-800">

**Coquille signalée (Diapo 16) :** pour `if x >= 0 then y := x else y := -x`, le support écrit « si `x >= 0`, donc `y > 0` ». Pour `x = 0`, on a `y = 0` : la conclusion exacte de cette branche est **`y >= 0`**, en accord avec `{true} C {y >= 0}` (Diapo 17).

</div>

</v-click>

---

# 4. Précondition la plus faible (wp / wlp)

Plutôt que de deviner $P$, on calcule **à rebours** depuis $Q$ la condition minimale suffisante :

$$ {1|2|3|4|all}
\begin{aligned}
\text{Caractérisation} &: \{P\}\; C \;\{Q\} \iff (P \Rightarrow \texttt{wp}(C, Q)) \\[4pt]
\text{Affectation} &: \texttt{wp}(x := E,\; Q) = Q[E / x] \qquad \text{ex. } \texttt{wp}(x := x + 3,\; x > 7) = (x > 4) \\[4pt]
\text{Séquence} &: \texttt{wp}(C_1 ; C_2,\; Q) = \texttt{wp}(C_1,\; \texttt{wp}(C_2, Q)) \\[4pt]
\text{Conditionnelle} &: \texttt{wp}(\mathbf{if}\; B \;\mathbf{then}\; C_1 \;\mathbf{else}\; C_2,\; Q) = (B \Rightarrow \texttt{wp}(C_1, Q)) \land (\neg B \Rightarrow \texttt{wp}(C_2, Q))
\end{aligned}
$$

<v-click>

<div class="mt-3 p-3 rounded-lg bg-purple-50 border-l-4 border-purple-700 text-xs text-slate-800">

**Nuance `wp` vs `wlp` (Diapo 21) :** la définition du support (« *si* le programme termine ») correspond formellement à **`wlp`** (*weakest liberal precondition*, correction partielle), alors que **`wp`** exige en plus la terminaison. Sur des programmes sans boucle, `wp` et `wlp` coïncident.

</div>

</v-click>

---

# Laboratoire 1 : Calcul rétrograde `wp` étape par étape

Remontez du but $Q$ jusqu'à la précondition minimale, puis testez différentes valeurs initiales $x_0$ :

<HoareBackwardStepDemo class="mt-2" />

<!--
Faire d'abord l'exemple Séquence (y > 6 -> 2x > 6 -> x > 2), tester x0 = 2 (wp Faux -> y = 6, Q Faux) puis x0 = 3 (wp Vrai -> Q Vrai). Passer ensuite à Conditionnelle (x0 = 0).
-->

---

# 5. Boucles `while` : Invariant & Variante

Pour prouver une boucle sans dérouler une infinité d'itérations, on combine **invariant** $I$ et **variante** $V \in \mathbb{N}$ :

$$ {1|2|all}
\begin{aligned}
\textbf{[Partielle]} &\quad \frac{\{I \land B\}\; C \;\{I\}}{\{I\}\; \mathbf{while}\; B \;\mathbf{do}\; C \;\{I \land \neg B\}} \qquad (P \Rightarrow I \;\text{ et }\; I \land \neg B \Rightarrow Q) \\[4pt]
\textbf{[Totale]} &\quad \frac{[I \land B \land V = v_0]\; C \;[I \land 0 \le V < v_0] \qquad (I \land B) \Rightarrow V \ge 0}{[I]\; \mathbf{while}\; B \;\mathbf{do}\; C \;[I \land \neg B]}
\end{aligned}
$$

<div class="flex justify-center mt-2">

```mermaid {theme: 'default', scale: 0.68}
flowchart LR
    P["Précondition P"] -->|"1. Init: P ⇒ I"| I(("I vrai"))
    I --> B{"Garde B ?"}
    B -->|"Vrai (I ∧ B)"| C["Corps C"]
    C -->|"2. Préservation {I ∧ B} C {I}<br/>3. Variante 0 ≤ V' < V"| I
    B -->|"Faux (¬B)"| Q["4. Clôture : I ∧ ¬B ⇒ Q"]
```

</div>

---

# Laboratoire 2 : Invariant & Variante d'une boucle `while`

Vérifiez en direct les 4 obligations de preuve (initialisation, préservation, décroissance de $V$, clôture) :

<LoopInvariantLab class="mt-2" />

<!--
Tester n = 0 (0 itération : initialisation + clôture directe), puis n = 3 en mode Décompte, et enfin "Boucle buggée" pour observer la variante bloquée.
-->

---

# 6. Synthèse des 13 notions essentielles (Diapo 25)

<div class="text-xs leading-snug [&_td]:py-1 [&_th]:py-1 mt-1">

| Notion | Rôle dans la vérification | Formulation clé |
| --- | --- | --- |
| **Assertion / Prédicat** | Propriété logique sur l'état du programme | $P(x, y),\; \forall, \exists, \land, \lor, \Rightarrow$ |
| **Précondition / Postcondition** | Hypothèse d'entrée / garantie de sortie | $P$ avant $C$, $Q$ après $C$ |
| **Triplet de Hoare** | Contrat formel reliant $P$, $C$ et $Q$ | $\{P\}\; C \;\{Q\}$ / $[P]\; C \;[Q]$ |
| **Affectation / Séquence** | Substitution arrière / composition via pivot $R$ | $\{Q[E/x]\}\; x := E \;\{Q\}$ ; pivot $R$ |
| **Condition / Conséquence** | Preuve par branches / renforcement-affaiblissement | $P \Rightarrow P'$ et $Q' \Rightarrow Q$ |
| **Précondition la plus faible** | Condition minimale garantissant $Q$ | $\texttt{wp}(C, Q)$ / $\texttt{wlp}(C, Q)$ |
| **Invariant / Variante** | Propriété préservée / entier décroissant $\ge 0$ | $\{I \land B\}\; C \;\{I\}$ ; $0 \le V' < V$ |
| **Correction partielle / totale** | Résultat si terminaison / résultat + terminaison | $\{P\}\; C \;\{Q\}$ vs $[P]\; C \;[Q]$ |

</div>

---
layout: end
---

# Fin du Chapitre 3

Support synthétique PDF : `cours-refactored.pdf` · Slides interactives : Slidev
