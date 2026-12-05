<script setup lang="ts">
import { ref, computed } from 'vue'

type StateId = 's0' | 's1' | 's2' | 's3'
type CaseId = 'ef_conf' | 'ex_conf' | 'eg_noconf'

interface StepFrame {
  title: string
  formulaNote: string
  sat: StateId[]
  added: StateId[]
  removed: StateId[]
  isFixedPoint: boolean
}

const selectedCase = ref<CaseId>('ef_conf')
const withWaitLoop = ref(false)
const stepIndex = ref(0)

const states: { id: StateId; label: string; prop: string; x: number; y: number }[] = [
  { id: 's0', label: 's₀', prop: 'libre', x: 55, y: 95 },
  { id: 's1', label: 's₁', prop: 'u1_conf', x: 155, y: 42 },
  { id: 's2', label: 's₂', prop: 'u2_att', x: 155, y: 145 },
  { id: 's3', label: 's₃', prop: 'u2_conf', x: 285, y: 145 },
]

const transitions = computed<Record<StateId, StateId[]>>(() => ({
  s0: ['s1', 's2'],
  s1: ['s2'],
  s2: withWaitLoop.value ? ['s2', 's3'] : ['s3'],
  s3: ['s3'],
}))

const stateMap = Object.fromEntries(states.map((s) => [s.id, s]))

const frames = computed<StepFrame[]>(() => {
  const R = transitions.value
  const all: StateId[] = ['s0', 's1', 's2', 's3']
  const pre = (set: Set<StateId>) => all.filter((s) => R[s].some((nxt) => set.has(nxt)))

  if (selectedCase.value === 'ex_conf') {
    return [
      {
        title: 'Étape 0 : sous-formule atomique u2_conf',
        formulaNote: 'Sat(u2_conf) = { s ∈ S | u2_conf ∈ L(s) }',
        sat: ['s3'],
        added: ['s3'],
        removed: [],
        isFixedPoint: false,
      },
      {
        title: 'Étape 1 : Pre(Sat(u2_conf))',
        formulaNote: 'Sat(EX u2_conf) = Pre({s₃}) = {s₂, s₃}',
        sat: ['s2', 's3'],
        added: ['s2'],
        removed: [],
        isFixedPoint: true,
      },
    ]
  }

  if (selectedCase.value === 'ef_conf') {
    const out: StepFrame[] = []
    let z = new Set<StateId>(['s3'])
    out.push({
      title: 'Init Z₀ = Sat(u2_conf)',
      formulaNote: 'EF u2_conf ≡ E[⊤ U u2_conf] · Point de départ = {s₃}',
      sat: [...z],
      added: ['s3'],
      removed: [],
      isFixedPoint: false,
    })
    let iter = 1
    while (iter <= 5) {
      const nextArr = [...new Set([...z, ...pre(z)])] as StateId[]
      const added = nextArr.filter((s) => !z.has(s))
      const fixed = added.length === 0
      out.push({
        title: fixed ? `Itération ${iter} : Z_${iter} = Z_${iter - 1} (Point fixe !)` : `Itération ${iter} : Z_${iter} = Z_${iter - 1} ∪ Pre(Z_${iter - 1})`,
        formulaNote: fixed
          ? `Aucun nouvel état ajouté : Sat(EF u2_conf) = {${nextArr.join(', ')}}`
          : `Ajout des prédécesseurs : + {${added.join(', ')}}`,
        sat: nextArr,
        added,
        removed: [],
        isFixedPoint: fixed,
      })
      if (fixed) break
      z = new Set(nextArr)
      iter++
    }
    return out
  }

  // eg_noconf: greatest fixed point
  const out: StepFrame[] = []
  let z = new Set<StateId>(['s0', 's1', 's2'])
  out.push({
    title: 'Init Z₀ = Sat(¬u2_conf)',
    formulaNote: 'Plus grand point fixe : on part de S \\ {s₃} = {s₀, s₁, s₂}',
    sat: [...z],
    added: ['s0', 's1', 's2'],
    removed: [],
    isFixedPoint: false,
  })
  let iter = 1
  while (iter <= 5) {
    const p = new Set(pre(z))
    const nextArr = [...z].filter((s) => p.has(s))
    const removed = [...z].filter((s) => !p.has(s))
    const fixed = removed.length === 0
    out.push({
      title: fixed ? `Itération ${iter} : Z_${iter} = Z_${iter - 1} (Point fixe !)` : `Itération ${iter} : Z_${iter} = Z_${iter - 1} ∩ Pre(Z_${iter - 1})`,
      formulaNote: fixed
        ? `Plus aucun état sans successeur dans Z : Sat(EG ¬u2_conf) = {${nextArr.join(', ') || '∅'}}`
        : `Éliminés (aucun successeur dans Z_${iter - 1}) : - {${removed.join(', ')}}`,
      sat: nextArr,
      added: [],
      removed,
      isFixedPoint: fixed,
    })
    if (fixed) break
    z = new Set(nextArr)
    iter++
  }
  return out
})

const currentFrame = computed(() => frames.value[Math.min(stepIndex.value, frames.value.length - 1)])

function selectCase(c: CaseId) {
  selectedCase.value = c
  stepIndex.value = 0
}

function toggleLoop() {
  withWaitLoop.value = !withWaitLoop.value
  stepIndex.value = 0
}

const edges = computed(() => {
  const list: { from: StateId; to: StateId; self: boolean }[] = []
  for (const from of Object.keys(transitions.value) as StateId[]) {
    for (const to of transitions.value[from]) {
      list.push({ from, to, self: from === to })
    }
  }
  return list
})
</script>

<template>
  <div class="p-3.5 rounded-xl border border-slate-300 bg-slate-50 text-slate-800 text-xs shadow-sm">
    <div class="flex flex-wrap items-center justify-between gap-2 mb-2.5">
      <div class="flex gap-1.5">
        <button
          @click="selectCase('ef_conf')"
          :class="selectedCase === 'ef_conf' ? 'bg-indigo-700 text-white' : 'bg-white border border-slate-300 text-slate-800'"
          class="px-2.5 py-1 rounded font-mono font-bold cursor-pointer"
        >
          EF u2_conf (EU)
        </button>
        <button
          @click="selectCase('ex_conf')"
          :class="selectedCase === 'ex_conf' ? 'bg-indigo-700 text-white' : 'bg-white border border-slate-300 text-slate-800'"
          class="px-2.5 py-1 rounded font-mono font-bold cursor-pointer"
        >
          EX u2_conf (Pre)
        </button>
        <button
          @click="selectCase('eg_noconf')"
          :class="selectedCase === 'eg_noconf' ? 'bg-indigo-700 text-white' : 'bg-white border border-slate-300 text-slate-800'"
          class="px-2.5 py-1 rounded font-mono font-bold cursor-pointer"
        >
          EG ¬u2_conf (EG)
        </button>
      </div>

      <div class="flex items-center gap-1.5">
        <button
          @click="toggleLoop"
          :class="withWaitLoop ? 'bg-amber-600 text-white' : 'bg-white border border-slate-300 text-slate-700'"
          class="px-2 py-1 rounded font-semibold cursor-pointer"
        >
          {{ withWaitLoop ? 'Boucle s₂ → s₂ : ON' : 'Boucle s₂ → s₂ : OFF' }}
        </button>
        <button
          @click="stepIndex = Math.max(0, stepIndex - 1)"
          :disabled="stepIndex === 0"
          class="px-2 py-1 rounded bg-white border border-slate-300 disabled:opacity-40 cursor-pointer"
        >
          ← Préc.
        </button>
        <button
          @click="stepIndex = Math.min(frames.length - 1, stepIndex + 1)"
          :disabled="stepIndex >= frames.length - 1"
          class="px-2.5 py-1 rounded bg-emerald-700 text-white font-bold disabled:opacity-40 cursor-pointer"
        >
          Suiv. →
        </button>
      </div>
    </div>

    <div class="grid grid-cols-12 gap-3 items-stretch">
      <div class="col-span-5 bg-white rounded-lg border border-slate-200 p-2">
        <svg viewBox="0 0 340 190" class="w-full h-44">
          <defs>
            <marker id="ctlArr" markerWidth="7" markerHeight="7" refX="6" refY="3.5" orient="auto">
              <polygon points="0 0, 7 3.5, 0 7" fill="#475569" />
            </marker>
          </defs>
          <g v-for="(e, idx) in edges" :key="idx">
            <path
              v-if="e.self"
              :d="`M ${stateMap[e.from].x + 12} ${stateMap[e.from].y - 14} C ${stateMap[e.from].x + 36} ${stateMap[e.from].y - 38}, ${stateMap[e.from].x + 36} ${stateMap[e.from].y + 18}, ${stateMap[e.from].x + 16} ${stateMap[e.from].y + 8}`"
              fill="none"
              stroke="#64748b"
              stroke-width="1.5"
              marker-end="url(#ctlArr)"
            />
            <line
              v-else
              :x1="stateMap[e.from].x"
              :y1="stateMap[e.from].y"
              :x2="stateMap[e.to].x - (stateMap[e.to].x - stateMap[e.from].x) * 0.19"
              :y2="stateMap[e.to].y - (stateMap[e.to].y - stateMap[e.from].y) * 0.19"
              stroke="#475569"
              stroke-width="1.7"
              marker-end="url(#ctlArr)"
            />
          </g>
          <g v-for="st in states" :key="st.id">
            <circle
              :cx="st.x"
              :cy="st.y"
              r="18"
              :fill="currentFrame.sat.includes(st.id) ? (currentFrame.added.includes(st.id) ? '#fde68a' : '#bbf7d0') : currentFrame.removed.includes(st.id) ? '#fecaca' : '#f1f5f9'"
              :stroke="currentFrame.sat.includes(st.id) ? '#15803d' : currentFrame.removed.includes(st.id) ? '#b91c1c' : '#64748b'"
              :stroke-width="currentFrame.added.includes(st.id) || currentFrame.removed.includes(st.id) ? 3 : 1.8"
            />
            <text :x="st.x" :y="st.y + 4" text-anchor="middle" class="text-xs font-bold fill-slate-800">
              {{ st.label }}
            </text>
            <text :x="st.x" :y="st.y + 30" text-anchor="middle" class="text-[10px] font-mono fill-slate-600">
              {{ st.prop }}
            </text>
          </g>
        </svg>
      </div>

      <div class="col-span-7 flex flex-col justify-between gap-2">
        <div class="bg-white rounded-lg border border-slate-200 p-2.5 space-y-1.5">
          <div class="font-bold text-indigo-900">{{ currentFrame.title }}</div>
          <div class="text-[11px] font-mono text-slate-700 bg-slate-50 p-1.5 rounded border border-slate-200">
            {{ currentFrame.formulaNote }}
          </div>
          <div class="space-y-1 pt-1">
            <div
              v-for="(fr, idx) in frames"
              :key="idx"
              @click="stepIndex = idx"
              :class="idx === stepIndex ? 'bg-indigo-50 border-indigo-400 font-semibold' : 'bg-white border-slate-200 opacity-75'"
              class="px-2 py-1 rounded border font-mono text-[11px] flex justify-between cursor-pointer"
            >
              <span>{{ idx }}. {{ fr.title }}</span>
              <span>{ {{ fr.sat.join(', ') || '∅' }} }</span>
            </div>
          </div>
        </div>

        <div
          class="rounded-lg border p-2 font-semibold flex items-center justify-between"
          :class="currentFrame.isFixedPoint
            ? (currentFrame.sat.includes('s0') ? 'bg-emerald-50 border-emerald-300 text-emerald-900' : 'bg-red-50 border-red-300 text-red-900')
            : 'bg-blue-50 border-blue-200 text-blue-900'"
        >
          <span v-if="!currentFrame.isFixedPoint">
            En cours d'étiquetage… cliquez sur « Suiv. → » pour propager.
          </span>
          <span v-else>
            Verdict initial (s₀ ∈ Sat(φ) ?) :
            {{ currentFrame.sat.includes('s0') ? '✅ OUI — M, s₀ ⊨ φ' : '❌ NON — M, s₀ ⊭ φ' }}
          </span>
          <span class="font-mono text-[11px]">Étape {{ stepIndex + 1 }}/{{ frames.length }}</span>
        </div>
      </div>
    </div>
  </div>
</template>
