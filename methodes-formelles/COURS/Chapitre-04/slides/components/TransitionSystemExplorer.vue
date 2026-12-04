<script setup lang="ts">
import { ref, computed } from 'vue'

type StateId = 's0' | 's1' | 's2' | 's3'

interface LtsState {
  id: StateId
  name: string
  ap: string[]
  isInitial?: boolean
}

interface LtsTransition {
  from: StateId
  action: string
  guard?: string
  to: StateId
}

interface TraceEntry {
  from: StateId
  action: string
  to: StateId
}

const preset = ref<'nondet-deadlock' | 'det-safe'>('nondet-deadlock')

const states: Record<StateId, LtsState> = {
  s0: { id: 's0', name: 'EnAttente', ap: ['attente'], isInitial: true },
  s1: { id: 's1', name: 'Traitement', ap: ['en_cours'] },
  s2: { id: 's2', name: 'Rejetee', ap: ['rejet', 'final'] },
  s3: { id: 's3', name: 'Confirmee', ap: ['confirmee', 'final'] },
}

const transitionsByPreset: Record<'nondet-deadlock' | 'det-safe', LtsTransition[]> = {
  'nondet-deadlock': [
    { from: 's0', action: 'verifier', to: 's1' },
    { from: 's0', action: 'verifier', to: 's2' },
    { from: 's1', action: 'confirmer', guard: 'places > 0', to: 's3' },
    { from: 's1', action: 'rejeter', guard: 'places = 0', to: 's2' },
    { from: 's3', action: 'annuler', to: 's0' },
  ],
  'det-safe': [
    { from: 's0', action: 'verifier_ok', guard: 'places > 0', to: 's1' },
    { from: 's0', action: 'verifier_ko', guard: 'places = 0', to: 's2' },
    { from: 's1', action: 'confirmer', to: 's3' },
    { from: 's2', action: 'reinitialiser', to: 's0' },
    { from: 's3', action: 'annuler', to: 's0' },
  ],
}

const currentId = ref<StateId>('s0')
const trace = ref<TraceEntry[]>([])

const activeTransitions = computed(() => transitionsByPreset[preset.value])
const currentState = computed(() => states[currentId.value])

const outgoing = computed(() =>
  activeTransitions.value.filter((t) => t.from === currentId.value)
)

const isDeadlock = computed(() => outgoing.value.length === 0)

const nonDetActions = computed(() => {
  const counts: Record<string, number> = {}
  for (const t of outgoing.value) {
    counts[t.action] = (counts[t.action] ?? 0) + 1
  }
  return Object.entries(counts)
    .filter(([, count]) => count > 1)
    .map(([act, count]) => ({ act, count }))
})

const hasGlobalNonDet = computed(() => {
  const counts: Record<string, number> = {}
  for (const t of activeTransitions.value) {
    const key = `${t.from}::${t.action}`
    counts[key] = (counts[key] ?? 0) + 1
  }
  return Object.values(counts).some((c) => c > 1)
})

const stateSequence = computed(() => {
  const seq: StateId[] = ['s0']
  for (const step of trace.value) seq.push(step.to)
  return seq
})

const apTrace = computed(() =>
  stateSequence.value.map((sid) => `{${states[sid].ap.join(', ')}}`)
)

function fireTransition(t: LtsTransition) {
  trace.value.push({ from: t.from, action: t.action, to: t.to })
  currentId.value = t.to
}

function switchPreset(next: 'nondet-deadlock' | 'det-safe') {
  preset.value = next
  reset()
}

function reset() {
  currentId.value = 's0'
  trace.value = []
}
</script>

<template>
  <div class="p-3.5 rounded-xl border border-slate-300 bg-slate-50 text-slate-800 text-xs shadow-sm">
    <!-- Controls -->
    <div class="flex flex-wrap items-center justify-between gap-2 mb-3">
      <div class="flex gap-1.5">
        <button
          @click="switchPreset('nondet-deadlock')"
          :class="preset === 'nondet-deadlock' ? 'bg-amber-700 text-white' : 'bg-white border border-slate-300 text-slate-700'"
          class="px-2.5 py-1 rounded font-semibold cursor-pointer"
        >
          1. LTS Non-déterministe + Deadlock
        </button>
        <button
          @click="switchPreset('det-safe')"
          :class="preset === 'det-safe' ? 'bg-blue-700 text-white' : 'bg-white border border-slate-300 text-slate-700'"
          class="px-2.5 py-1 rounded font-semibold cursor-pointer"
        >
          2. LTS Déterministe (sans deadlock)
        </button>
      </div>
      <div class="flex items-center gap-2">
        <span
          class="px-2 py-0.5 rounded font-semibold"
          :class="hasGlobalNonDet ? 'bg-amber-100 text-amber-900 border border-amber-300' : 'bg-emerald-100 text-emerald-900 border border-emerald-300'"
        >
          {{ hasGlobalNonDet ? 'Modèle non-déterministe' : 'Modèle action-déterministe' }}
        </span>
        <button
          @click="reset"
          class="px-2.5 py-1 rounded border border-slate-300 bg-white font-semibold cursor-pointer hover:bg-slate-100"
        >
          Réinitialiser (s0)
        </button>
      </div>
    </div>

    <!-- Main 2-col area -->
    <div class="grid grid-cols-12 gap-3 mb-2.5">
      <!-- States & AP -->
      <div class="col-span-7 bg-white rounded-lg border border-slate-200 p-2.5">
        <div class="font-bold text-slate-700 mb-2">États S &amp; propositions atomiques L(s)</div>
        <div class="grid grid-cols-2 gap-2">
          <div
            v-for="s in Object.values(states)"
            :key="s.id"
            class="p-2 rounded-lg border transition-colors"
            :class="
              currentId === s.id
                ? isDeadlock && s.id === 's2'
                  ? 'border-red-500 bg-red-50 ring-2 ring-red-200'
                  : 'border-blue-600 bg-blue-50 ring-2 ring-blue-200'
                : 'border-slate-200 bg-slate-50/70'
            "
          >
            <div class="flex items-center justify-between">
              <span class="font-mono font-bold text-slate-900">{{ s.id }} : {{ s.name }}</span>
              <span v-if="s.isInitial" class="text-[10px] px-1.5 py-0.2 rounded bg-orange-100 text-orange-800 font-semibold">init</span>
              <span
                v-else-if="activeTransitions.filter(t => t.from === s.id).length === 0"
                class="text-[10px] px-1.5 py-0.2 rounded bg-red-100 text-red-800 font-semibold"
              >
                puits
              </span>
            </div>
            <div class="mt-1 font-mono text-[11px] text-blue-800">
              L({{ s.id }}) = &#123;{{ s.ap.join(', ') }}&#125;
            </div>
          </div>
        </div>
      </div>

      <!-- Enabled Transitions & Diagnostics -->
      <div class="col-span-5 bg-white rounded-lg border border-slate-200 p-2.5 flex flex-col justify-between">
        <div>
          <div class="font-bold text-slate-700 mb-1.5">
            Transitions activables depuis <span class="font-mono text-blue-700">{{ currentState.id }}</span>
          </div>

          <div
            v-if="nonDetActions.length > 0"
            class="mb-2 px-2 py-1 rounded bg-amber-50 border border-amber-300 text-amber-900 text-[11px]"
          >
            ⚠️ <strong>Non-déterminisme :</strong> l'action
            <code class="font-bold">{{ nonDetActions[0].act }}</code> mène à {{ nonDetActions[0].count }} états distincts !
          </div>

          <div
            v-if="isDeadlock"
            class="p-2.5 rounded-lg bg-red-50 border border-red-300 text-red-900"
          >
            <div class="font-bold">🛑 Deadlock : post({{ currentState.id }}) = ∅</div>
            <div class="text-[11px] mt-0.5">
              Aucune transition sortante disponible. Cliquez sur « Réinitialiser » pour explorer une autre trace.
            </div>
          </div>

          <div v-else class="space-y-1.5">
            <button
              v-for="(t, idx) in outgoing"
              :key="idx"
              @click="fireTransition(t)"
              class="w-full text-left px-2.5 py-1.5 rounded-md border border-indigo-200 bg-indigo-50/70 hover:bg-indigo-100 flex items-center justify-between cursor-pointer"
            >
              <span class="font-mono font-semibold text-indigo-950">
                {{ t.action }}
                <span v-if="t.guard" class="text-slate-500 font-normal">[{{ t.guard }}]</span>
              </span>
              <span class="font-mono font-bold text-indigo-700">→ {{ t.to }} ({{ states[t.to].name }})</span>
            </button>
          </div>
        </div>

        <div class="mt-2 pt-1.5 border-t border-slate-100 text-[11px] text-slate-600 font-mono">
          L({{ currentState.id }}) = &#123;{{ currentState.ap.join(', ') }}&#125;
        </div>
      </div>
    </div>

    <!-- Execution Trace & AP Trace -->
    <div class="bg-white rounded-lg border border-slate-200 p-2 font-mono text-[11px] space-y-1">
      <div class="flex items-center gap-1.5 flex-wrap">
        <span class="font-sans font-bold text-slate-700">Exécution :</span>
        <span class="px-1.5 py-0.5 rounded bg-orange-100 text-orange-900 font-bold">s0</span>
        <template v-for="(step, idx) in trace" :key="idx">
          <span class="text-slate-500">--{{ step.action }}→</span>
          <span
            class="px-1.5 py-0.5 rounded font-bold"
            :class="step.to === 's2' ? 'bg-red-100 text-red-900' : step.to === 's3' ? 'bg-emerald-100 text-emerald-900' : 'bg-blue-100 text-blue-900'"
          >
            {{ step.to }}
          </span>
        </template>
        <span v-if="trace.length === 0" class="text-slate-400 font-sans italic">(cliquez sur une transition ci-dessus)</span>
      </div>
      <div class="text-blue-800 truncate">
        <span class="font-sans font-bold text-slate-700">Trace AP :</span>
        {{ apTrace.join(' → ') }}
      </div>
    </div>
  </div>
</template>
