<script setup lang="ts">
import { ref, computed } from 'vue'

type TName = 't1' | 't2' | 't3'

const M0 = [1, 0, 0, 1] as const
const PRE: Record<TName, [number, number, number, number]> = {
  t1: [1, 0, 0, 0],
  t2: [0, 1, 0, 1],
  t3: [0, 1, 1, 0],
}
const POST: Record<TName, [number, number, number, number]> = {
  t1: [0, 1, 0, 0],
  t2: [1, 0, 1, 0],
  t3: [0, 1, 0, 1],
}
const C = [
  [-1, 1, 0],
  [1, -1, 0],
  [0, 1, -1],
  [0, -1, 1],
]

const seq = ref<TName[]>(['t1', 't2', 't1'])

const charVec = computed<[number, number, number]>(() => [
  seq.value.filter((t) => t === 't1').length,
  seq.value.filter((t) => t === 't2').length,
  seq.value.filter((t) => t === 't3').length,
])

const deltaC = computed(() =>
  C.map((row) => row[0] * charVec.value[0] + row[1] * charVec.value[1] + row[2] * charVec.value[2]),
)

const finalM = computed(() => M0.map((v, i) => v + deltaC.value[i]))

const hasNegative = computed(() => finalM.value.some((v) => v < 0))

const stepTrace = computed(() => {
  let cur = [...M0]
  let allRealizable = true
  const rows: Array<{ step: number; t: TName; from: number[]; to: number[]; enabled: boolean }> = []
  seq.value.forEach((t, idx) => {
    const pre = PRE[t]
    const post = POST[t]
    const ok = allRealizable && cur.every((val, i) => val >= pre[i])
    if (!ok) allRealizable = false
    const next = cur.map((val, i) => val - pre[i] + post[i])
    rows.push({ step: idx + 1, t, from: [...cur], to: next, enabled: ok })
    cur = next
  })
  return { rows, allRealizable }
})

const pInv1 = computed(() => finalM.value[0] + finalM.value[1])
const pInv2 = computed(() => finalM.value[2] + finalM.value[3])
const totalTokens = computed(() => finalM.value.reduce((a, b) => a + b, 0))

function addT(t: TName) {
  if (seq.value.length < 7) seq.value.push(t)
}
function popT() {
  seq.value.pop()
}
function setPreset(list: TName[]) {
  seq.value = [...list]
}
</script>

<template>
  <div class="p-3 rounded-xl border border-slate-300 bg-slate-50 text-slate-800 text-xs shadow-sm">
    <!-- Top builder & presets -->
    <div class="flex flex-wrap items-center justify-between gap-2 mb-2.5">
      <div class="flex flex-wrap items-center gap-1">
        <span class="font-semibold text-slate-600 mr-1">Construire σ :</span>
        <button @click="addT('t1')" class="px-2 py-1 rounded bg-blue-700 text-white font-mono font-bold cursor-pointer">+ t1</button>
        <button @click="addT('t2')" class="px-2 py-1 rounded bg-blue-700 text-white font-mono font-bold cursor-pointer">+ t2</button>
        <button @click="addT('t3')" class="px-2 py-1 rounded bg-blue-700 text-white font-mono font-bold cursor-pointer">+ t3</button>
        <button @click="popT" :disabled="seq.length === 0" class="px-2 py-1 rounded bg-white border border-slate-300 disabled:opacity-40 cursor-pointer">
          ⌫ Retirer
        </button>
        <button @click="setPreset([])" class="px-2 py-1 rounded bg-white border border-slate-300 cursor-pointer">Vider</button>
      </div>

      <div class="flex flex-wrap gap-1">
        <button @click="setPreset(['t1', 't2', 't1'])" class="px-2 py-1 rounded bg-emerald-50 border border-emerald-300 text-emerald-900 font-semibold cursor-pointer">
          Cours : t1 t2 t1
        </button>
        <button @click="setPreset(['t1', 't2', 't1', 't3'])" class="px-2 py-1 rounded bg-indigo-50 border border-indigo-300 text-indigo-900 font-semibold cursor-pointer">
          Cycle T-inv : t1 t2 t1 t3
        </button>
        <button @click="setPreset(['t3'])" class="px-2 py-1 rounded bg-red-50 border border-red-300 text-red-900 font-semibold cursor-pointer">
          Piège : t3 seule
        </button>
      </div>
    </div>

    <!-- Matrix equation M' = M0 + C * S -->
    <div class="grid grid-cols-12 gap-3">
      <div class="col-span-7 bg-white rounded-lg border border-slate-200 p-2.5">
        <div class="flex items-center justify-between mb-2">
          <span class="font-mono font-bold text-slate-700">
            σ = {{ seq.length ? seq.join(' · ') : 'ε (vide)' }}
          </span>
          <span class="font-mono text-indigo-800 font-semibold">
            S = ({{ charVec.join(', ') }})ᵀ
          </span>
        </div>

        <div class="flex items-center justify-center gap-1.5 font-mono text-xs bg-slate-900 text-slate-100 rounded-lg p-2.5 overflow-x-auto">
          <span class="text-slate-400">M' =</span>
          <!-- M0 -->
          <div class="border-l-2 border-r-2 border-slate-400 px-1.5 rounded text-center leading-5">
            <div v-for="(v, i) in M0" :key="'m0'+i">{{ v }}</div>
          </div>
          <span>+</span>
          <!-- C -->
          <div class="border-l-2 border-r-2 border-blue-400 px-2 rounded text-center leading-5">
            <div v-for="(row, r) in C" :key="'c'+r" class="grid grid-cols-3 gap-2">
              <span v-for="(val, c) in row" :key="c" :class="val > 0 ? 'text-emerald-400' : val < 0 ? 'text-amber-300' : 'text-slate-500'">
                {{ val >= 0 ? ' ' + val : val }}
              </span>
            </div>
          </div>
          <span>·</span>
          <!-- S -->
          <div class="border-l-2 border-r-2 border-indigo-400 px-1.5 rounded text-center leading-5 text-indigo-300 font-bold">
            <div v-for="(v, i) in charVec" :key="'s'+i">{{ v }}</div>
          </div>
          <span>=</span>
          <!-- Result M' -->
          <div
            class="border-l-2 border-r-2 px-2 rounded text-center leading-5 font-bold"
            :class="hasNegative ? 'border-red-400 text-red-400' : 'border-emerald-400 text-emerald-400'"
          >
            <div v-for="(v, i) in finalM" :key="'f'+i">{{ v }}</div>
          </div>
        </div>

        <!-- P-invariants -->
        <div class="grid grid-cols-3 gap-1.5 mt-2 text-center">
          <div class="p-1.5 rounded bg-purple-50 border border-purple-200 text-purple-900">
            <div class="text-[10px]">P-inv 1 : M(p₁)+M(p₂)</div>
            <div class="font-mono font-bold">{{ pInv1 }} = 1 ✅</div>
          </div>
          <div class="p-1.5 rounded bg-purple-50 border border-purple-200 text-purple-900">
            <div class="text-[10px]">P-inv 2 : M(p₃)+M(p₄)</div>
            <div class="font-mono font-bold">{{ pInv2 }} = 1 ✅</div>
          </div>
          <div class="p-1.5 rounded bg-emerald-50 border border-emerald-200 text-emerald-900">
            <div class="text-[10px]">Somme ∑ M(pᵢ)</div>
            <div class="font-mono font-bold">{{ totalTokens }} = 2 ✅</div>
          </div>
        </div>
      </div>

      <!-- Step-by-step realizability check -->
      <div class="col-span-5 flex flex-col gap-2">
        <div
          class="p-2 rounded-lg border font-semibold"
          :class="stepTrace.allRealizable && !hasNegative ? 'bg-emerald-50 border-emerald-300 text-emerald-900' : 'bg-red-100 border-red-400 text-red-900'"
        >
          <span v-if="stepTrace.allRealizable && !hasNegative">
            ✅ Séquence σ réalisable pas à pas depuis M₀
          </span>
          <span v-else>
            ❌ Irréalisable ! M' = M₀ + C·S est nécessaire mais pas suffisante.
          </span>
        </div>

        <div class="bg-white rounded-lg border border-slate-200 p-2 flex-1 font-mono text-[11px] space-y-1 overflow-y-auto max-h-36">
          <div class="text-slate-400 font-sans text-[10px] uppercase">Trace pas à pas (test M ≥ Pre(·, t))</div>
          <div v-if="stepTrace.rows.length === 0" class="text-slate-400 italic">Séquence vide : M = (1, 0, 0, 1)</div>
          <div
            v-for="row in stepTrace.rows"
            :key="row.step"
            :class="row.enabled ? 'text-slate-700' : 'text-red-700 font-bold'"
          >
            {{ row.step }}. ({{ row.from.join(',') }}) [{{ row.t }}⟩ ({{ row.to.join(',') }})
            <span>{{ row.enabled ? '✓' : '✗ bloqué' }}</span>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
