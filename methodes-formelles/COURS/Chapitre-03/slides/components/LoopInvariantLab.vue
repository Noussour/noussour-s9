<script setup lang="ts">
import { ref, computed } from 'vue'

type ModeId = 'countdown' | 'sum' | 'buggy'

interface TraceRow {
  iter: number
  phase: string
  varsLabel: string
  guard: boolean
  invariantOk: boolean
  variantVal: number
  variantDelta: string
}

const mode = ref<ModeId>('countdown')
const n = ref(3)
const iter = ref(0)
const k = ref(3)
const iVar = ref(0)
const s = ref(0)
const initialized = ref(false)
const terminated = ref(false)
const abortedInfinite = ref(false)
const rows = ref<TraceRow[]>([])

const spec = computed(() => {
  if (mode.value === 'countdown') {
    return {
      code: 'k := n; s := 0; while k > 0 do (s := s + 1; k := k - 1)',
      invText: 'I ≡ (s + k = n ∧ k ≥ 0)',
      guardText: 'B ≡ (k > 0)',
      varText: 'V = k',
      postText: 'Q ≡ (s = n)',
    }
  }
  if (mode.value === 'sum') {
    return {
      code: 'i := 0; s := 0; while i < n do (i := i + 1; s := s + i)',
      invText: 'I ≡ (s = i(i+1)/2 ∧ 0 ≤ i ≤ n)',
      guardText: 'B ≡ (i < n)',
      varText: 'V = n - i',
      postText: 'Q ≡ (s = n(n+1)/2)',
    }
  }
  return {
    code: 'k := n; s := 0; while k > 0 do (s := s + 1)  /* oubli k := k - 1 */',
    invText: 'I ≡ (s + k = n ∧ k ≥ 0)',
    guardText: 'B ≡ (k > 0)',
    varText: 'V = k',
    postText: 'Q ≡ (s = n)',
  }
})

function checkInv(curS: number, curK: number, curI: number): boolean {
  if (mode.value === 'sum') {
    return curS === (curI * (curI + 1)) / 2 && curI >= 0 && curI <= n.value
  }
  return curS + curK === n.value && curK >= 0
}

function checkGuard(curK: number, curI: number): boolean {
  return mode.value === 'sum' ? curI < n.value : curK > 0
}

function computeVar(curK: number, curI: number): number {
  return mode.value === 'sum' ? n.value - curI : curK
}

function checkPost(curS: number): boolean {
  if (mode.value === 'sum') {
    return curS === (n.value * (n.value + 1)) / 2
  }
  return curS === n.value
}

function formatVars(curS: number, curK: number, curI: number): string {
  return mode.value === 'sum' ? `i=${curI}, s=${curS}` : `k=${curK}, s=${curS}`
}

function reset() {
  iter.value = 0
  k.value = n.value
  iVar.value = 0
  s.value = 0
  initialized.value = false
  terminated.value = false
  abortedInfinite.value = false
  rows.value = []
}

function selectMode(m: ModeId) {
  mode.value = m
  reset()
}

function initLoop() {
  reset()
  initialized.value = true
  const g = checkGuard(k.value, iVar.value)
  const inv = checkInv(s.value, k.value, iVar.value)
  const v = computeVar(k.value, iVar.value)
  rows.value.push({
    iter: 0,
    phase: 'Initialisation',
    varsLabel: formatVars(s.value, k.value, iVar.value),
    guard: g,
    invariantOk: inv,
    variantVal: v,
    variantDelta: '—',
  })
  if (!g) {
    terminated.value = true
  }
}

function stepOnce() {
  if (!initialized.value) {
    initLoop()
    return
  }
  if (terminated.value || abortedInfinite.value) return

  const prevV = computeVar(k.value, iVar.value)
  if (!checkGuard(k.value, iVar.value)) {
    terminated.value = true
    return
  }

  iter.value += 1
  if (mode.value === 'countdown') {
    s.value += 1
    k.value -= 1
  } else if (mode.value === 'sum') {
    iVar.value += 1
    s.value += iVar.value
  } else {
    // buggy: oubli de décrémenter k
    s.value += 1
  }

  const nextV = computeVar(k.value, iVar.value)
  const g = checkGuard(k.value, iVar.value)
  const inv = checkInv(s.value, k.value, iVar.value)
  const delta = nextV - prevV

  rows.value.push({
    iter: iter.value,
    phase: `Itération ${iter.value}`,
    varsLabel: formatVars(s.value, k.value, iVar.value),
    guard: g,
    invariantOk: inv,
    variantVal: nextV,
    variantDelta: delta < 0 ? `${prevV} → ${nextV} (↘)` : `${prevV} → ${nextV} (bloqué !)`,
  })

  if (!g) {
    terminated.value = true
  } else if (delta >= 0 && iter.value >= 3) {
    abortedInfinite.value = true
  }
}

function runAll() {
  if (!initialized.value) initLoop()
  let guard = 0
  while (!terminated.value && !abortedInfinite.value && guard < 10) {
    stepOnce()
    guard += 1
  }
}

const initOk = computed(() => (rows.value.length > 0 ? rows.value[0].invariantOk : null))
const presOk = computed(() => {
  const loopRows = rows.value.slice(1)
  if (loopRows.length === 0) return null
  return loopRows.every((r) => r.invariantOk)
})
const varOk = computed(() => {
  if (rows.value.length <= 1) return null
  for (let idx = 1; idx < rows.value.length; idx++) {
    if (rows.value[idx].variantVal >= rows.value[idx - 1].variantVal || rows.value[idx].variantVal < 0) {
      return false
    }
  }
  return true
})
const postOk = computed(() => {
  if (!terminated.value) return null
  return checkPost(s.value) && checkInv(s.value, k.value, iVar.value) && !checkGuard(k.value, iVar.value)
})
</script>

<template>
  <div class="p-3.5 rounded-xl border border-slate-300 bg-slate-50 text-slate-800 text-xs shadow-sm">
    <!-- En-tête & contrôles -->
    <div class="flex flex-wrap items-center justify-between gap-2 mb-2.5">
      <div class="flex flex-wrap gap-1.5">
        <button
          @click="selectMode('countdown')"
          :class="mode === 'countdown' ? 'bg-indigo-700 text-white border-indigo-700' : 'bg-white border-slate-300 text-slate-700'"
          class="px-2.5 py-1 rounded border font-semibold cursor-pointer"
        >
          1. Décompte (places)
        </button>
        <button
          @click="selectMode('sum')"
          :class="mode === 'sum' ? 'bg-indigo-700 text-white border-indigo-700' : 'bg-white border-slate-300 text-slate-700'"
          class="px-2.5 py-1 rounded border font-semibold cursor-pointer"
        >
          2. Somme 1..n
        </button>
        <button
          @click="selectMode('buggy')"
          :class="mode === 'buggy' ? 'bg-amber-700 text-white border-amber-700' : 'bg-white border-slate-300 text-slate-700'"
          class="px-2.5 py-1 rounded border font-semibold cursor-pointer"
        >
          3. Boucle buggée (variante bloquée)
        </button>
      </div>

      <div class="flex items-center gap-2">
        <label class="flex items-center gap-1.5 bg-white px-2 py-1 rounded border border-slate-300">
          <span class="font-semibold">n =</span>
          <input type="range" min="0" max="5" step="1" v-model.number="n" @input="reset" class="w-20" />
          <span class="font-mono font-bold text-indigo-700 w-3">{{ n }}</span>
        </label>
        <button
          @click="stepOnce"
          :disabled="terminated || abortedInfinite"
          class="px-2.5 py-1 rounded bg-indigo-600 text-white font-bold disabled:opacity-40 cursor-pointer"
        >
          {{ initialized ? 'Itération +1 →' : 'Initialiser' }}
        </button>
        <button
          @click="runAll"
          :disabled="terminated || abortedInfinite"
          class="px-2.5 py-1 rounded bg-emerald-700 text-white font-semibold disabled:opacity-40 cursor-pointer"
        >
          Tout exécuter
        </button>
        <button @click="reset" class="px-2 py-1 rounded bg-white border border-slate-300 cursor-pointer">
          Reset
        </button>
      </div>
    </div>

    <!-- Spécification formelle de la boucle -->
    <div class="bg-slate-900 text-slate-100 rounded-lg px-3 py-2 font-mono mb-2.5 flex flex-wrap justify-between gap-2">
      <span class="text-emerald-300">{{ spec.code }}</span>
      <span class="text-amber-200">{{ spec.invText }} · {{ spec.varText }} · {{ spec.postText }}</span>
    </div>

    <!-- 4 obligations de preuve -->
    <div class="grid grid-cols-4 gap-2 mb-2.5">
      <div
        class="p-2 rounded border"
        :class="initOk === null ? 'bg-white border-slate-200' : initOk ? 'bg-emerald-50 border-emerald-300 text-emerald-900' : 'bg-red-50 border-red-300 text-red-900'"
      >
        <div class="font-bold">1. Initialisation</div>
        <div class="font-mono text-[11px]">P ⇒ I : {{ initOk === null ? 'En attente' : initOk ? 'Vrai ✅' : 'Faux ❌' }}</div>
      </div>
      <div
        class="p-2 rounded border"
        :class="presOk === null ? 'bg-white border-slate-200' : presOk ? 'bg-emerald-50 border-emerald-300 text-emerald-900' : 'bg-red-50 border-red-300 text-red-900'"
      >
        <div class="font-bold">2. Préservation</div>
        <div class="font-mono text-[11px]">{I ∧ B} C {I} : {{ presOk === null ? '— (0 tour)' : presOk ? 'Vrai ✅' : 'Violé ❌' }}</div>
      </div>
      <div
        class="p-2 rounded border"
        :class="varOk === null ? 'bg-white border-slate-200' : varOk ? 'bg-emerald-50 border-emerald-300 text-emerald-900' : 'bg-red-50 border-red-300 text-red-900'"
      >
        <div class="font-bold">3. Variante V ≥ 0</div>
        <div class="font-mono text-[11px]">0 ≤ V' &lt; V : {{ varOk === null ? '—' : varOk ? 'Décroît ✅' : 'Ne décroît pas ❌' }}</div>
      </div>
      <div
        class="p-2 rounded border"
        :class="postOk === null ? 'bg-white border-slate-200' : postOk ? 'bg-emerald-100 border-emerald-400 text-emerald-900' : 'bg-red-50 border-red-300 text-red-900'"
      >
        <div class="font-bold">4. Clôture (I ∧ ¬B)</div>
        <div class="font-mono text-[11px]">⇒ Q : {{ postOk === null ? (abortedInfinite ? 'Non terminée ❌' : 'En cours') : postOk ? 'Prouvé ✅' : 'Échec ❌' }}</div>
      </div>
    </div>

    <!-- Trace d'exécution -->
    <div class="bg-white rounded-lg border border-slate-200 overflow-hidden max-h-36 overflow-y-auto">
      <table class="w-full text-left border-collapse font-mono text-[11px]">
        <thead class="bg-slate-100 text-slate-700 border-b border-slate-200">
          <tr>
            <th class="px-2 py-1">Étape</th>
            <th class="px-2 py-1">État</th>
            <th class="px-2 py-1">Garde ({{ spec.guardText }})</th>
            <th class="px-2 py-1">Invariant I</th>
            <th class="px-2 py-1">Variante ({{ spec.varText }})</th>
          </tr>
        </thead>
        <tbody>
          <tr v-if="rows.length === 0">
            <td colspan="5" class="px-2 py-3 text-center text-slate-400 italic">
              Cliquez sur « Initialiser » ou « Tout exécuter » pour tracer l'invariant et la variante...
            </td>
          </tr>
          <tr v-for="r in rows" :key="r.iter" class="border-b border-slate-100">
            <td class="px-2 py-1 font-semibold">{{ r.phase }}</td>
            <td class="px-2 py-1">{{ r.varsLabel }}</td>
            <td class="px-2 py-1">{{ r.guard ? 'Vrai (continue)' : 'Faux (sortie)' }}</td>
            <td class="px-2 py-1" :class="r.invariantOk ? 'text-emerald-700 font-bold' : 'text-red-700 font-bold'">
              {{ r.invariantOk ? 'Vrai ✅' : 'Violé ❌' }}
            </td>
            <td class="px-2 py-1" :class="r.variantDelta.includes('bloqué') ? 'text-red-700 font-bold' : 'text-slate-700'">
              {{ r.variantVal }} ({{ r.variantDelta }})
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>
