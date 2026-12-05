---
theme: default
colorSchema: light
title: Chapitre 2 — Les principales familles de méthodes formelles
info: |
  Méthodes formelles pour le génie logiciel · USTHB · 5e année GL
transition: slide-left
mdc: true
---

<!--
[click] Bienvenue au Chapitre 2. L'objectif est de comprendre quelle famille de méthodes formelles choisir selon la nature du système et la propriété recherchée.
-->

# Chapitre 2 — Les principales familles de méthodes formelles

Méthodes formelles pour le génie logiciel · USTHB · 5e année GL

<div class="mt-8 p-4 rounded-lg bg-blue-50 border-l-4 border-blue-700 text-sm text-slate-800">

**Idée directrice :** il n'existe pas une méthode universelle. On choisit le formalisme à partir **du problème, de la nature du système et de la propriété visée** ($M \models \varphi$, invariants, contrats, probabilités).

</div>

---

# Panorama : Automatisation vs. Expressivité / Échelle

<div class="flex justify-center mt-2">
  <img src="/familles-methodes-formelles.png" alt="Comparaison des principales familles de méthodes formelles : Model Checking, Interprétation Abstraite, Spécification Formelle et Vérification Déductive" class="max-h-104 rounded-lg shadow-sm border border-slate-200" />
</div>

<!--
Observer le compromis fondamental : plus la logique est expressive (domaines infinis, invariants arbitraires), plus l'effort humain de preuve augmente ; à l'inverse, l'exploration automatique ou l'interprétation abstraite passent à l'échelle moyennant un modèle fini ou une sur-approximation.
-->

---
layout: two-cols
---

# 1. Automates & Systèmes de transitions

Un **système de transitions** $S = (Q, \Sigma, \delta, q_0)$ modélise :
- les **états** possibles ($Q$) ;
- les **actions** ($\Sigma$) et **transitions** ($\delta$).

**Quand l'utiliser ?**
- Systèmes de contrôle, protocoles à états, interfaces réactives.

<v-click>

<div class="mt-4 p-3 rounded bg-amber-50 border-l-4 border-amber-600 text-xs text-slate-800">

**Limite :** si le système comporte beaucoup de variables ou composants, le nombre d'états explose (*explosion combinatoire*).

</div>

</v-click>

::right::

<div class="ml-4 mt-8">

```mermaid {theme: 'default', scale: 1.0}
stateDiagram-v2
    [*] --> DISPONIBLE
    DISPONIBLE --> RÉSERVÉ : réserver
    RÉSERVÉ --> DISPONIBLE : annuler
```

<div class="mt-4 p-3 rounded-lg bg-slate-50 border border-slate-200 text-xs text-slate-800">
  Permet de vérifier clairement les changements d'état autorisés dès la conception.
</div>

</div>

---

# 2. Concurrence : Automates communicants, Petri & Algèbres

<div class="grid grid-cols-3 gap-3 text-xs my-3 text-slate-800">
  <div class="p-3 rounded-lg bg-blue-50 border border-blue-200">
    <div class="font-bold text-blue-900 mb-1">Automates communicants</div>
    Plusieurs composants avec leurs états interagissant par messages ou synchronisations.
    <div class="mt-2 font-semibold text-blue-800">Usage : client-serveur, protocoles, détection d'interblocages.</div>
  </div>
  <div class="p-3 rounded-lg bg-emerald-50 border border-emerald-200">
    <div class="font-bold text-emerald-900 mb-1">Réseaux de Petri</div>
    Places, transitions et <strong>jetons</strong> modélisant la synchronisation et le partage de ressources.
    <div class="mt-2 font-semibold text-emerald-800">Usage : workflows, ressources, processus industriels.</div>
  </div>
  <div class="p-3 rounded-lg bg-purple-50 border border-purple-200">
    <div class="font-bold text-purple-900 mb-1">Algèbres de processus</div>
    Notations mathématiques (<i>P</i> ‖ <i>Q</i>) pour composer et comparer des comportements concurrents.
    <div class="mt-2 font-semibold text-purple-800">Usage : composition, équivalence / bisimulation.</div>
  </div>
</div>

<div class="flex justify-center mt-4">

```mermaid {theme: 'default', scale: 0.8}
flowchart LR
    C["Client"] -->|requête !| S["Serveur"]
    S -->|réponse ?| C
    P1(("Billet libre (●)")) --> T1["réserver"]
    T1 --> P2(("Billet réservé"))
    P2 --> T2["libérer"]
    T2 --> P1
```

</div>

---
layout: two-cols
---

# 3. Logique de Hoare (séquentiel)

Raisonnement sur les programmes par **préconditions** et **postconditions** :

$$\{P\} \; C \; \{Q\}$$

- $P$ : précondition avant exécution
- $C$ : commande ou programme
- $Q$ : postcondition après exécution

**Exemple :**

$$\{x = 5\} \; x := x + 1 \; \{x = 6\}$$

::right::

<div class="ml-4 mt-10 space-y-3 text-xs text-slate-800">
  <div class="p-3.5 rounded-lg bg-blue-50 border border-blue-200">
    <div class="font-bold text-blue-900 mb-1">Domaine privilégié</div>
    Vérification déductive de programmes séquentiels (boucles, invariants, contrats).
  </div>
  <div class="p-3.5 rounded-lg bg-amber-50 border-l-4 border-amber-600">
    <div class="font-bold text-amber-900 mb-1">Limites & précision du cours</div>
    Ne suffit pas seule pour la concurrence ni le comportement temporel.
    <div class="mt-1 text-slate-600">Note : le support original écrit <i>programme</i> en diapo 11 et légende <i>(C)</i> ; on uniformise ici avec <code>{P} C {Q}</code>.</div>
  </div>
</div>

---
layout: two-cols
---

# 4. Logiques temporelles : LTL et CTL

Expriment des propriétés sur l'**évolution** du système sans variable de temps explicite (**temporel ≠ temporisé**) :

- **LTL (Linear Temporal Logic)** : propriétés sur chaque *séquence* d'exécution (futur linéaire).
  - $\Box \neg(\text{A\_vert} \land \text{B\_vert})$
  - $\Box(\text{req} \implies \Diamond \text{rep})$
- **CTL (Computation Tree Logic)** : propriétés sur l'*arbre* des exécutions ($A$ = tout chemin, $E$ = au moins un chemin).

::right::

<div class="ml-4 mt-6">

```mermaid {theme: 'default', scale: 0.85}
flowchart TD
    Q0((q0)) -->|LTL : trace linéaire| Q1((q1))
    Q1 --> Q2((q2))
    R0((r0)) -->|CTL : branche A| R1((r1 ok))
    R0 -->|CTL : branche B| R2((r2 err))
```

<div class="mt-3 p-3 rounded-lg bg-purple-50 border border-purple-200 text-xs text-slate-800">
  <strong>Temporel ≠ temporisé :</strong> LTL/CTL portent sur l'ordre des états, sans mesurer les millisecondes.
</div>

</div>

---

# 5. Model Checking, Données (Z / TAD) & Probabilités

<div class="grid grid-cols-3 gap-3 text-xs mt-3 text-slate-800">
  <div class="p-3.5 rounded-lg bg-blue-50 border border-blue-200">
    <div class="font-bold text-blue-900 mb-1">Model Checking</div>
    Vérification automatique d'un modèle <i>M</i> vis-à-vis d'une formule <i>φ</i>.
    <ul class="mt-2 space-y-1 list-disc pl-4">
      <li>Si <i>M</i> ⊨ <i>φ</i> : propriété garantie sur le modèle.</li>
      <li>Si <i>M</i> ⊭ <i>φ</i> : produit un <strong>contre-exemple</strong> (trace d'erreur).</li>
      <li>Exige une abstraction adaptée.</li>
    </ul>
  </div>
  <div class="p-3.5 rounded-lg bg-purple-50 border border-purple-200">
    <div class="font-bold text-purple-900 mb-1">Types abstraits & Langage Z</div>
    Spécification des données et contraintes structurelles hors implémentation.
    <ul class="mt-2 space-y-1 list-disc pl-4">
      <li><strong>TAD :</strong> opérations + axiomes algébriques.</li>
      <li><strong>Langage Z :</strong> états, opérations, invariants via ensembles & prédicats.</li>
      <li>Ex. : compte bancaire avec <code>solde ≥ 0</code>.</li>
    </ul>
  </div>
  <div class="p-3.5 rounded-lg bg-rose-50 border border-rose-200">
    <div class="font-bold text-rose-900 mb-1">Modèles probabilistes</div>
    Quantifier fiabilité, délais et risques de défaillance.
    <ul class="mt-2 space-y-1 list-disc pl-4">
      <li>Chaînes de Markov & model checking probabiliste.</li>
      <li>Ex. : probabilité de répondre en &lt; <i>T</i> ms ou d'atteindre une panne.</li>
    </ul>
  </div>
</div>

<div class="mt-4 p-3 rounded-lg bg-slate-100 border border-slate-300 text-xs text-slate-800">
  <strong>Note éditoriale :</strong> dans le support PDF d'origine, les diapositives 16 et 17 sur le contre-exemple en model checking sont un doublon exact (fusionné ici).
</div>

---

# Laboratoire 1 : Automatisation vs. Expressivité & Échelle

Comparez concrètement quatre approches sur trois défis de vérification :

<AutomationVsExpressivenessLab class="mt-3" />

<!--
Inviter les étudiants à tester les 3 défis : sur le feu de circulation, le model checking excelle ; sur une boucle ∀n ∈ N, la preuve déductive (Hoare) est requise ; sur 1 M de lignes C, l'interprétation abstraite passe à l'échelle.
-->

---

# 6. Comment choisir une méthode formelle ?

**Règle d'or :** partir **du problème**, et non du formalisme que l'on connaît déjà.

<div class="text-xs [&_td]:py-1.5 [&_th]:py-1.5 mt-2">

| Problème / Propriété visée | Formalisme & technique adaptés |
| --- | --- |
| Préconditions & postconditions (séquentiel) | Logique de Hoare ($\{P\}\; C\; \{Q\}$) |
| États et transitions simples | Automates / Systèmes de transitions |
| Communication entre composants | Automates communicants |
| Concurrence, synchronisation & ressources | Réseaux de Petri |
| Composition & comparaison de processus | Algèbres de processus |
| Évolution temporelle (sans horloge) | LTL / CTL + Model checking |
| Données structurées & invariants | Types abstraits de données / Langage Z |
| Probabilités, délais & fiabilité | Chaînes de Markov & model checking probabiliste |

</div>

---

# Laboratoire 2 : Sélecteur interactif de méthode formelle

Appliquez la démarche en **4 étapes** (Nature → Propriété → Modèle → Vérification) :

<MethodFamilySelector class="mt-3" />

---

# 7. Intégration dans le cycle de vie & Niveaux de vérification

Les méthodes formelles **ne suppriment pas les tests** : elles renforcent les phases amont avant l'implémentation et la validation.

<div class="flex justify-center my-2">

```mermaid {theme: 'default', scale: 0.54}
flowchart LR
    B["Besoins & Exigences"] --> S["Spécification & Modèle"]
    S --> V["Vérification du modèle (M ⊨ φ)"]
    V --> I["Conception & Implémentation"]
    I --> VT["Vérification impl. + Tests"]
    VT --> VAL["Validation & Déploiement"]
```

</div>

| Niveau | Ce que l'on vérifie (Exemple : feu de circulation) |
| --- | --- |
| **Exigences & Spécification** | Lever les ambiguïtés ; formaliser $\Box \neg(\text{A\_vert} \land \text{B\_vert})$ |
| **Modèle** | Prouver par model checking que le graphe d'états respecte la sûreté |
| **Programme & Tests** | Vérifier le contrôleur implémenté + tester sur logiciel et matériel réel |

---

# 8. Synthèse : Avantages et limites des méthodes formelles

<div class="grid grid-cols-2 gap-4 mt-4 text-xs text-slate-800">
  <div class="p-4 rounded-xl bg-emerald-50 border border-emerald-300">
    <div class="font-bold text-sm text-emerald-900 mb-2">Avantages majeurs</div>
    <ul class="space-y-1.5 list-disc pl-4">
      <li><strong>Réduire les ambiguïtés</strong> grâce à une spécification précise.</li>
      <li><strong>Détecter les erreurs plus tôt</strong>, avant le codage complet.</li>
      <li><strong>Raisonner sur les propriétés</strong> (invariants, sûreté, vivacité).</li>
      <li><strong>Étudier la concurrence</strong> (automates communicants, Petri).</li>
      <li><strong>Renforcer la confiance</strong> par des garanties mathématiques.</li>
    </ul>
  </div>
  <div class="p-4 rounded-xl bg-amber-50 border border-amber-300">
    <div class="font-bold text-sm text-amber-900 mb-2">Limites & vigilance</div>
    <ul class="space-y-1.5 list-disc pl-4">
      <li><strong>Effort de modélisation</strong> non négligeable.</li>
      <li><strong>Prérequis mathématiques</strong> selon les formalismes.</li>
      <li><strong>Modèle incorrect</strong> ⇒ conclusion inadaptée au système réel.</li>
      <li><strong>Explosion du nombre d'états</strong> sur grands modèles explicites.</li>
      <li><strong>Preuves coûteuses</strong> en temps et en expertise spécialisée.</li>
    </ul>
  </div>
</div>

---
layout: end
---

# Fin du Chapitre 2

Support synthétique PDF : `cours-refactored.pdf` · Slides interactives : Slidev
