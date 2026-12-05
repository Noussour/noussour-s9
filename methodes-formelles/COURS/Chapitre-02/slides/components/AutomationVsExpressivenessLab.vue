<script setup lang="ts">
import { ref, computed } from 'vue'

type ApproachKey = 'testing' | 'model-checking' | 'abstract-interp' | 'deductive'

type Challenge = {
  id: string
  title: string
  context: string
  outcomes: Record<
    ApproachKey,
    {
      verdict: string
      status: 'ok' | 'warn' | 'fail'
      detail: string
    }
  >
}

const approaches: {
  key: ApproachKey
  name: string
  automation: number
  expressiveness: number
  scale: number
  tagline: string
}[] = [
  {
    key: 'testing',
    name: 'Tests classiques',
    automation: 85,
    expressiveness: 30,
    scale: 90,
    tagline: 'Rapide sur scénarios choisis, non exhaustif',
  },
  {
    key: 'model-checking',
    name: 'Model Checking',
    automation: 95,
    expressiveness: 65,
    scale: 45,
    tagline: 'Exploration exhaustive sur états finis + contre-exemple',
  },
  {
    key: 'abstract-interp',
    name: 'Interprétation Abstraite',
    automation: 95,
    expressiveness: 50,
    scale: 95,
    tagline: 'Analyse statique saine sur grands programmes réels',
  },
  {
    key: 'deductive',
    name: 'Vérification Déductive',
    automation: 30,
    expressiveness: 100,
    scale: 60,
    tagline: 'Preuve mathématique générale (Hoare / assistants)',
  },
]

const challenges: Challenge[] = [
  {
    id: 'mutex',
    title: 'Feu de circulation (sûreté temporelle)',
    context: 'Vérifier AG !(A_vert && B_vert) sur un contrôleur à 9 états joints.',
    outcomes: {
      testing: {
        verdict: 'Couverture partielle',
        status: 'warn',
        detail: 'Teste quelques transitions ; une séquence rare de panne peut échapper.',
      },
      'model-checking': {
        verdict: 'M ⊨ φ prouvé (100 %)',
        status: 'ok',
        detail: 'Explore les 9 états en <10 ms ou retourne le chemin exact d’erreur.',
      },
      'abstract-interp': {
        verdict: 'Peu adapté aux traces LTL',
        status: 'warn',
        detail: 'Conçu pour les invariants numériques de code plutôt que les propriétés temporelles.',
      },
      deductive: {
        verdict: 'Prouvé mais lourd',
        status: 'ok',
        detail: 'Possible par invariant inductif, mais plus coûteux qu’un model checker.',
      },
    },
  },
  {
    id: 'unbounded',
    title: 'Boucle & domaine infini (∀n ∈ ℕ)',
    context: 'Prouver {n ≥ 0} somme(n) {res = n(n+1)/2} pour tout entier n non borné.',
    outcomes: {
      testing: {
        verdict: 'Non généralisable',
        status: 'warn',
        detail: 'Valide n = 0, 1, 100, mais ne prouve rien pour tout n ∈ ℕ.',
      },
      'model-checking': {
        verdict: 'Explosion d’états',
        status: 'fail',
        detail: 'Espace d’états infini sans borner artificiellement n (ex. n ≤ 10).',
      },
      'abstract-interp': {
        verdict: 'Sur-approximation grossière',
        status: 'warn',
        detail: 'Trouve res ≥ 0, mais pas la relation quadratique exacte n(n+1)/2.',
      },
      deductive: {
        verdict: 'Preuve complète ∀n ∈ ℕ',
        status: 'ok',
        detail: 'Invariant de boucle + logique de Hoare prouvent le contrat sans borner n.',
      },
    },
  },
  {
    id: 'large-c',
    title: 'Code C embarqué (1 M lignes)',
    context: 'Garantir l’absence d’erreur d’exécution (division par 0, débordement).',
    outcomes: {
      testing: {
        verdict: 'Risque résiduel',
        status: 'warn',
        detail: 'Ne garantit pas l’absence d’un débordement sur une combinaison rare d’entrées.',
      },
      'model-checking': {
        verdict: 'Inapplicable brut',
        status: 'fail',
        detail: 'Explosion combinatoire immédiate sur la mémoire complète d’1 M lignes.',
      },
      'abstract-interp': {
        verdict: '0 faux négatif (à l’échelle)',
        status: 'ok',
        detail: 'Calcule des intervalles abstraits automatiquement ; quelques fausses alarmes à trier.',
      },
      deductive: {
        verdict: 'Coût d’annotation élevé',
        status: 'warn',
        detail: 'Exigerait des milliers de pré/postconditions écrites à la main.',
      },
    },
  },
]

const selectedChallenge = ref<string>('mutex')
const selectedApproach = ref<ApproachKey>('model-checking')

const currentChallenge = computed(
  () => challenges.find((c) => c.id === selectedChallenge.value) ?? challenges[0],
)
const currentApproach = computed(
  () => approaches.find((a) => a.key === selectedApproach.value) ?? approaches[0],
)
const currentOutcome = computed(() => currentChallenge.value.outcomes[selectedApproach.value])

const statusClass = computed(() => {
  if (currentOutcome.value.status === 'ok') return 'bg-emerald-50 border-emerald-400 text-emerald-900'
  if (currentOutcome.value.status === 'warn') return 'bg-amber-50 border-amber-400 text-amber-900'
  return 'bg-red-50 border-red-400 text-red-900'
})
</script>

<template>
  <div class="p-3.5 rounded-xl border border-slate-300 bg-slate-50 text-slate-800 text-xs shadow-sm">
    <div class="flex flex-wrap items-center gap-1.5 mb-2.5">
      <span class="font-bold text-slate-600 mr-1">Défi :</span>
      <button
        v-for="ch in challenges"
        :key="ch.id"
        @click="selectedChallenge = ch.id"
        :class="
          selectedChallenge === ch.id
            ? 'bg-blue-700 text-white border-blue-700'
            : 'bg-white text-slate-700 border-slate-300 hover:bg-slate-100'
        "
        class="px-2.5 py-1 rounded border font-semibold cursor-pointer"
      >
        {{ ch.title }}
      </button>
    </div>

    <div class="mb-2.5 px-2.5 py-1.5 rounded bg-white border border-slate-200 text-slate-700">
      <span class="font-semibold">Objectif :</span> {{ currentChallenge.context }}
    </div>

    <div class="grid grid-cols-4 gap-1.5 mb-2.5">
      <button
        v-for="ap in approaches"
        :key="ap.key"
        @click="selectedApproach = ap.key"
        :class="
          selectedApproach === ap.key
            ? 'bg-slate-900 text-white border-slate-900'
            : 'bg-white text-slate-700 border-slate-300 hover:bg-slate-100'
        "
        class="p-2 rounded-lg border text-left cursor-pointer transition-colors"
      >
        <div class="font-bold truncate">{{ ap.name }}</div>
        <div class="text-[10px] opacity-80 leading-tight mt-0.5">{{ ap.tagline }}</div>
      </button>
    </div>

    <div class="grid grid-cols-2 gap-2.5 items-stretch">
      <div class="p-2.5 rounded-lg bg-white border border-slate-200 space-y-1.5">
        <div class="font-bold text-slate-700 mb-1">Profil · {{ currentApproach.name }}</div>
        <div>
          <div class="flex justify-between text-[11px]">
            <span>Automatisation</span><span>{{ currentApproach.automation }} %</span>
          </div>
          <div class="h-1.5 bg-slate-200 rounded overflow-hidden">
            <div class="h-full bg-blue-600" :style="{ width: currentApproach.automation + '%' }"></div>
          </div>
        </div>
        <div>
          <div class="flex justify-between text-[11px]">
            <span>Expressivité logique</span><span>{{ currentApproach.expressiveness }} %</span>
          </div>
          <div class="h-1.5 bg-slate-200 rounded overflow-hidden">
            <div class="h-full bg-purple-600" :style="{ width: currentApproach.expressiveness + '%' }"></div>
          </div>
        </div>
        <div>
          <div class="flex justify-between text-[11px]">
            <span>Passage à l’échelle</span><span>{{ currentApproach.scale }} %</span>
          </div>
          <div class="h-1.5 bg-slate-200 rounded overflow-hidden">
            <div class="h-full bg-emerald-600" :style="{ width: currentApproach.scale + '%' }"></div>
          </div>
        </div>
      </div>

      <div :class="statusClass" class="p-2.5 rounded-lg border flex flex-col justify-center">
        <div class="text-[11px] uppercase tracking-wide font-bold opacity-80">Verdict sur ce défi</div>
        <div class="text-sm font-bold mt-0.5">{{ currentOutcome.verdict }}</div>
        <div class="mt-1 leading-snug">{{ currentOutcome.detail }}</div>
      </div>
    </div>
  </div>
</template>
