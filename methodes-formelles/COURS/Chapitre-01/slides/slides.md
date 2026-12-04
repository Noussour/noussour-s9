---
theme: default
colorSchema: light
title: Chapitre 1 — Introduction aux méthodes formelles
info: |
  Méthodes formelles pour le génie logiciel · USTHB · 5e année GL
transition: slide-left
mdc: true
---

<!--
[click] Bienvenue au Chapitre 1. Ce support combine rigueur formelle (formules, modèles, contrats) et laboratoires interactifs pour manipuler chaque concept en direct.
-->

# Chapitre 1 — Introduction aux méthodes formelles

Méthodes formelles pour le génie logiciel · USTHB · 5e année GL

<div class="mt-8 p-4 rounded-lg bg-blue-50 border-l-4 border-blue-700 text-sm text-slate-800">

**Objectif :** condenser l'essentiel, visualiser les mécanismes clés (Excalidraw & Mermaid), préserver la notation formelle ($M \models \varphi$, contrats) et tester les exemples en direct.

</div>

---
layout: two-cols
---

# 1. Pourquoi les tests ne suffisent pas ?

- **Test logiciel :** vérifie *un* scénario concret.
- **Limites :** non exhaustif (concurrence, interruptions, états rares).
- **Coût :** 60–80 % en maintenance ; un bug en production coûte **20× plus cher** qu'en conception.

<v-click>

> « Program testing can be used to show the presence of bugs, but never show their absence. » — *Edsger W. Dijkstra*

</v-click>

::right::

<div class="ml-4 mt-8 p-4 rounded-lg bg-slate-50 border border-slate-200 text-sm text-slate-800">

### Test vs Vérification vs Validation

| Activité | Question clé |
| --- | --- |
| **Test** | Quel résultat pour *ce* scénario ? |
| **Vérification** | Construisons-nous **correctement** le système ? ($M \models \varphi$) |
| **Validation** | Construisons-nous **le bon** système ? (besoin réel) |

</div>

<!--
Insister sur la différence entre vérification ("build the system right") et validation ("build the right system").
-->

---

# Tests classiques vs. Méthodes formelles

<div class="flex justify-center mt-2">
  <img src="/test-vs-model-checking.png" alt="Tests classiques vs Méthodes formelles" class="max-h-104 rounded-lg shadow-sm border border-slate-200" />
</div>

<!--
À gauche : 10 tests séquentiels réussissent, mais un entrelacement concurrent laisse passer places = -1.
À droite : le model-checker explore tous les états et prouve M |= φ ou exhibe le contre-exemple exact.
-->

---

# Exemple interactif : Concurrence sur le dernier billet

Deux utilisateurs tentent de réserver **simultanément** le dernier billet disponible (`places = 1`) :

<ConcurrencyTicketDemo class="mt-3" />

<!--
Faire d'abord "Test séquentiel" (tout passe), puis "Concurrence sans garde" (places = -1), puis "Avec invariant vérifié".
-->

---

# 2. Piliers & Architecture du Model Checking

<div class="grid grid-cols-3 gap-3 text-xs my-4 text-slate-800">
  <div class="p-3 rounded-lg bg-blue-50 border border-blue-200">
    <div class="font-bold text-blue-900 mb-1">Description formelle</div>
    Modèle mathématique <i>M</i> du comportement.
  </div>
  <div class="p-3 rounded-lg bg-purple-50 border border-purple-200">
    <div class="font-bold text-purple-900 mb-1">Spécification formelle</div>
    Propriété logique <i>φ</i> (LTL, CTL, contrats).
  </div>
  <div class="p-3 rounded-lg bg-emerald-50 border border-emerald-200">
    <div class="font-bold text-emerald-900 mb-1">Vérification formelle</div>
    Prouver ou explorer si <i>M</i> ⊨ <i>φ</i>.
  </div>
</div>

<div class="flex justify-center mt-4">

```mermaid {theme: 'default', scale: 0.78}
flowchart LR
    S["Système réel"] -->|Modélisation| M["Modèle M"]
    Phi["Spécification φ (LTL/CTL)"] --> MC["Model-Checker"]
    M --> MC
    MC -->|Oui| OK["M ⊨ φ (Satisfait)"]
    MC -->|Non| KO["M ⊭ φ + Contre-exemple"]
```

</div>

---
layout: two-cols
---

# Modéliser le cycle de vie d'un billet

Exigence : *« Un billet déjà réservé ne peut pas être attribué une deuxième fois. »*

- États : $Q = \{\text{Disponible}, \text{Réservé}\}$
- Actions : $\Sigma = \{\text{réserver}, \text{annuler}\}$
- Initial : $q_0 = \text{Disponible}$

<v-click>

<div class="mt-4 p-3 rounded bg-amber-50 border-l-4 border-amber-600 text-xs text-slate-800">

**Modéliser ≠ tout vérifier :** il faut encore prouver que l'implémentation (Java, SQL, verrous) respecte ce modèle.

</div>

</v-click>

::right::

<div class="ml-4 mt-8">

```mermaid {theme: 'default', scale: 1.0}
stateDiagram-v2
    [*] --> Disponible
    Disponible --> Réservé : réserver
    Réservé --> Disponible : annuler
```

<div class="mt-4 p-2.5 rounded border border-dashed border-red-400 bg-red-50 text-xs text-red-800 text-center">
  Aucune transition <code>réserver</code> depuis <strong>Réservé</strong>
</div>

</div>

---

# 3. Spécification formelle par contrat

On spécifie **ce que** garantit `retrait(s, m)` étape par étape sans imposer d'algorithme :

$$ {1|2|3|all}
\begin{aligned}
\text{Pre}(s, m) &\equiv (s \ge 0) \land (m > 0) \land (m \le s) \\
\text{Contrat} &: \{ \text{Pre}(s, m) \} \;\texttt{retrait}(s, m)\; \{ \text{Post}(s, m, s') \} \\
\text{Post}(s, m, s') &\equiv (s' = s - m)
\end{aligned}
$$

<WithdrawContractDemo class="mt-2" />

<!--
[click] Précondition avant exécution (note : m <= s corrige la coquille m >= s de la diapo 32).
[click] Contrat de Hoare.
[click] Postcondition garantie en sortie.
-->

---
layout: two-cols
---

# 4. Le rôle de l'abstraction

**Principe :** ne conserver dans $M$ que les états pertinents pour la propriété $\varphi$.

Exemple du **feu de circulation** ($A$ et $B$) :
- **Conservé :** $Q_A = \{\text{Vert}, \text{Orange}, \text{Rouge}\}$
- **Ignoré :** boîtier, tension des LED, température.

::right::

<div class="ml-4 mt-10 p-4 rounded-lg bg-amber-50 border border-amber-300 text-sm text-slate-800">

### Risque de sur-abstraction

Si le modèle omet une contrainte critique (ex. délai de commutation ou panne capteur), une preuve $M \models \varphi$ peut être **fausse sur le système réel**.

Il faut toujours expliciter les **hypothèses de modélisation**.

</div>

---

# 5. Les cinq propriétés fondamentales

| Propriété | Question centrale | Formulation / Intuition |
| --- | --- | --- |
| **Accessibilité** | Un état cible est-il atteignable ? | $\exists$ chemin fini $q_0 \to^* q_{\text{cible}}$ |
| **Invariance** | Une condition reste-t-elle vraie partout ? | $\forall q \in \text{Att}(M),\; P(q)$ |
| **Sûreté (Safety)** | Rien de *mauvais* n'arrive jamais | $\forall q \in \text{Att}(M),\; \neg \text{Bad}(q)$ |
| **Vivacité (Liveness)** | Quelque chose de *bon* finit par arriver | Toute requête persistante est traitée |
| **Équité (Fairness)** | Aucun processus n'est négligé indéfiniment | Pas de famine (imprimante $P_1, P_2$) |

<v-click>

<div class="mt-3 p-3 rounded bg-blue-50 border-l-4 border-blue-700 text-xs text-slate-800">

**À retenir :** l'*invariance* est un cas particulier de *sûreté*, et la *vivacité* dépend souvent d'hypothèses d'*équité* sur l'ordonnanceur.

</div>

</v-click>

---

# Laboratoire interactif : Sûreté, Vivacité & Équité

Testez l'effet d'une garde de sécurité et d'un ordonnanceur FIFO équitable en direct :

<PropertiesPlayground class="mt-3" />

---
layout: end
---

# Fin du Chapitre 1

Support synthétique PDF : `cours-refactored.pdf` · Slides interactives : Slidev
