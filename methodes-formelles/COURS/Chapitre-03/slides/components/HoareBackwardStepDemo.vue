<script setup lang="ts">
import { ref, computed } from 'vue'

type PresetId = 'assign' | 'seq' | 'cond'

interface StepInfo {
  lineIdx: number | 'all'
  label: string
  rule: string
  formula: string
  simplified: string
}

interface Preset {
  id: PresetId
  title: string
  code: string[]
  postcondition: string
  steps: StepInfo[]
  wpSummary: string
  evalWp: (x: number) => boolean
  execForward: (x: number) => { x: number; y?: number }
  evalPost: (res: { x: number; y?: number }) => boolean
}

const presets: Record<PresetId, Preset> = {
  assign: {
    id: 'assign',
    title: '1. Affectation (Diapo 22)',
    code: ['x := x + 3'],
    postcondition: 'x > 7',
    steps: [
      {
        lineIdx: 0,
        label: 'Objectif final Q',
        rule: 'Postcondition cible',
        formula: 'Q ≡ (x > 7)',
        simplified: 'x > 7',
      },
      {
        lineIdx: 0,
        label: 'Substitution Q[x + 3 / x]',
        rule: 'wp(x := E, Q) = Q[E / x]',
        formula: '(x > 7)[x + 3 / x] = (x + 3 > 7)',
        simplified: 'x > 4',
      },
    ],
    wpSummary: 'x > 4',
    evalWp: (x) => x > 4,
    execForward: (x) => ({ x: x + 3 }),
    evalPost: (res) => res.x > 7,
  },
  seq: {
    id: 'seq',
    title: '2. Séquence (C₁ ; C₂)',
    code: ['x := x + 1;', 'y := x * 2;'],
    postcondition: 'y > 6',
    steps: [
      {
        lineIdx: 1,
        label: 'Objectif final Q',
        rule: 'Postcondition cible',
        formula: 'Q ≡ (y > 6)',
        simplified: 'y > 6',
      },
      {
        lineIdx: 1,
        label: 'Remonter C₂ : wp(y := x * 2, y > 6)',
        rule: 'Règle de séquence (C₂ d’abord)',
        formula: '(y > 6)[2x / y] = (2x > 6)',
        simplified: 'x > 3',
      },
      {
        lineIdx: 0,
        label: 'Remonter C₁ : wp(x := x + 1, x > 3)',
        rule: 'wp(C₁ ; C₂, Q) = wp(C₁, wp(C₂, Q))',
        formula: '(x > 3)[x + 1 / x] = (x + 1 > 3)',
        simplified: 'x > 2',
      },
    ],
    wpSummary: 'x > 2',
    evalWp: (x) => x > 2,
    execForward: (x) => {
      const nx = x + 1
      return { x: nx, y: nx * 2 }
    },
    evalPost: (res) => (res.y ?? 0) > 6,
  },
  cond: {
    id: 'cond',
    title: '3. Conditionnelle (valAbs)',
    code: ['if x ≥ 0 then', '  y := x', 'else', '  y := -x'],
    postcondition: 'y ≥ 0',
    steps: [
      {
        lineIdx: 'all',
        label: 'Objectif final Q',
        rule: 'Postcondition cible',
        formula: 'Q ≡ (y ≥ 0)',
        simplified: 'y ≥ 0',
      },
      {
        lineIdx: 1,
        label: 'Branche then : wp(y := x, y ≥ 0)',
        rule: 'Garde x ≥ 0 ⇒ Q[x / y]',
        formula: 'x ≥ 0 ⇒ (y ≥ 0)[x / y] ≡ (x ≥ 0 ⇒ x ≥ 0)',
        simplified: 'true (attention : y = 0 si x = 0 !)',
      },
      {
        lineIdx: 3,
        label: 'Branche else : wp(y := -x, y ≥ 0)',
        rule: 'Garde x < 0 ⇒ Q[-x / y]',
        formula: 'x < 0 ⇒ (-x ≥ 0) ≡ (x < 0 ⇒ x ≤ 0)',
        simplified: 'true',
      },
      {
        lineIdx: 'all',
        label: 'Conjonction des deux branches',
        rule: '(B ⇒ wp(C₁, Q)) ∧ (¬B ⇒ wp(C₂, Q))',
        formula: 'true ∧ true',
        simplified: 'true (toujours valide)',
      },
    ],
    wpSummary: 'true',
    evalWp: () => true,
    execForward: (x) => ({ x, y: x >= 0 ? x : -x }),
    evalPost: (res) => (res.y ?? -1) >= 0,
  },
}

const activeId = ref<PresetId>('seq')
const stepIdx = ref(0)
const testX = ref(3)

const preset = computed(() => presets[activeId.value])
const currentStep = computed(() => preset.value.steps[stepIdx.value])
const maxStep = computed(() => preset.value.steps.length - 1)

const wpHolds = computed(() => preset.value.evalWp(testX.value))
const forwardRes = computed(() => preset.value.execForward(testX.value))
const postHolds = computed(() => preset.value.evalPost(forwardRes.value))

function selectPreset(id: PresetId) {
  activeId.value = id
  stepIdx.value = 0
  testX.value = id === 'assign' ? 5 : id === 'seq' ? 3 : 0
}
</script>

<template>
  <div class="p-3.5 rounded-xl border border-slate-300 bg-slate-50 text-slate-800 text-xs shadow-sm">
    <!-- Barre de sélection -->
    <div class="flex flex-wrap items-center justify-between gap-2 mb-2.5">
      <div class="flex flex-wrap gap-1.5">
        <button
          v-for="p in Object.values(presets)"
          :key="p.id"
          @click="selectPreset(p.id)"
          :class="activeId === p.id ? 'bg-indigo-700 text-white border-indigo-700' : 'bg-white text-slate-700 border-slate-300'"
          class="px-2.5 py-1 rounded border font-semibold cursor-pointer"
        >
          {{ p.title }}
        </button>
      </div>
      <div class="flex gap-1.5">
        <button
          @click="stepIdx = Math.max(0, stepIdx - 1)"
          :disabled="stepIdx === 0"
          class="px-2 py-1 rounded bg-white border border-slate-300 disabled:opacity-40 cursor-pointer"
        >
          ← Avant
        </button>
        <button
          @click="stepIdx = Math.min(maxStep, stepIdx + 1)"
          :disabled="stepIdx >= maxStep"
          class="px-2.5 py-1 rounded bg-purple-700 text-white font-bold disabled:opacity-40 cursor-pointer"
        >
          Remonter wp ↑ ({{ stepIdx + 1 }}/{{ maxStep + 1 }})
        </button>
      </div>
    </div>

    <!-- Corps principal : Code vs Trace wp -->
    <div class="grid grid-cols-12 gap-3 mb-2.5">
      <div class="col-span-5 bg-slate-900 text-slate-100 rounded-lg p-2.5 font-mono">
        <div class="text-[10px] uppercase tracking-wide text-slate-400 mb-1">Programme C</div>
        <div
          v-for="(line, idx) in preset.code"
          :key="idx"
          :class="
            currentStep.lineIdx === idx || currentStep.lineIdx === 'all'
              ? 'bg-purple-700/60 text-amber-200 border-l-2 border-amber-400 pl-1.5'
              : 'text-slate-300 pl-2'
          "
          class="py-0.5 rounded-r whitespace-pre"
        >
          {{ line }}
        </div>
        <div class="mt-2 pt-1.5 border-t border-slate-700 text-emerald-300">
          But Q : &#123; {{ preset.postcondition }} &#125;
        </div>
      </div>

      <div class="col-span-7 bg-white rounded-lg border border-slate-200 p-2.5 flex flex-col justify-between">
        <div>
          <div class="flex items-center justify-between mb-1">
            <span class="font-bold text-purple-800">{{ currentStep.label }}</span>
            <span class="px-1.5 py-0.5 rounded bg-purple-50 border border-purple-200 text-purple-800 font-mono text-[11px]">
              {{ currentStep.rule }}
            </span>
          </div>
          <div class="p-2 rounded bg-slate-50 border border-slate-200 font-mono text-slate-800 mb-1.5">
            {{ currentStep.formula }}
          </div>
          <div class="flex items-center gap-2">
            <span class="text-slate-500 font-semibold">Forme simplifiée :</span>
            <span class="px-2 py-0.5 rounded bg-amber-50 border border-amber-300 font-mono font-bold text-amber-900">
              {{ currentStep.simplified }}
            </span>
          </div>
        </div>

        <!-- Historique compact des étapes remontées -->
        <div class="mt-2 pt-1.5 border-t border-slate-100 flex flex-wrap gap-1.5">
          <span
            v-for="(st, i) in preset.steps"
            :key="i"
            @click="stepIdx = i"
            :class="i === stepIdx ? 'bg-purple-700 text-white' : i < stepIdx ? 'bg-purple-100 text-purple-800' : 'bg-slate-100 text-slate-400'"
            class="px-2 py-0.5 rounded font-mono text-[11px] cursor-pointer"
          >
            {{ i + 1 }}. {{ st.simplified }}
          </span>
        </div>
      </div>
    </div>

    <!-- Vérification sur un état concret -->
    <div class="bg-white rounded-lg border border-slate-200 p-2.5 flex flex-wrap items-center justify-between gap-3">
      <div class="flex items-center gap-2">
        <span class="font-semibold text-slate-700">Tester x₀ =</span>
        <input type="range" min="-3" max="8" step="1" v-model.number="testX" class="w-28" />
        <span class="font-mono font-bold text-indigo-700 w-6 text-center">{{ testX }}</span>
      </div>

      <div class="flex flex-wrap items-center gap-2 font-mono">
        <span
          :class="wpHolds ? 'bg-emerald-50 border-emerald-300 text-emerald-800' : 'bg-red-50 border-red-300 text-red-800'"
          class="px-2 py-0.5 rounded border"
        >
          wp ({{ preset.wpSummary }}) : {{ wpHolds ? 'Vrai ✅' : 'Faux ❌' }}
        </span>
        <span class="text-slate-400">→</span>
        <span class="px-2 py-0.5 rounded bg-slate-100 border border-slate-300 text-slate-800">
          Sortie : x={{ forwardRes.x }}<template v-if="forwardRes.y !== undefined">, y={{ forwardRes.y }}</template>
        </span>
        <span class="text-slate-400">→</span>
        <span
          :class="postHolds ? 'bg-emerald-100 border-emerald-400 text-emerald-900 font-bold' : 'bg-red-100 border-red-400 text-red-900 font-bold'"
          class="px-2 py-0.5 rounded border"
        >
          Q ({{ preset.postcondition }}) : {{ postHolds ? 'Vrai ✅' : 'Faux ❌' }}
        </span>
      </div>
    </div>
  </div>
</template>
