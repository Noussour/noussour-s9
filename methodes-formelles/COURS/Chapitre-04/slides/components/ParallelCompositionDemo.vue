<script setup lang="ts">
import { ref, computed } from 'vue'

type S1 = 'Attente' | 'Prete' | 'Confirmee'
type S2 = 'Libre' | 'Verifiee' | 'Occupee'

interface GlobalMove {
  id: string
  kind: 'interleave-1' | 'interleave-2' | 'sync'
  action: string
  next1: S1
  next2: S2
  enabled: boolean
  reason?: string
}

const syncEnabled = ref(true)
const s1 = ref<S1>('Attente')
const s2 = ref<S2>('Libre')
const history = ref<{ from: string; action: string; to: string; kind: string }[]>([])

const t1Moves: Record<S1, { action: string; to: S1 }> = {
  Attente: { action: 'prep', to: 'Prete' },
  Prete: { action: 'lock', to: 'Confirmee' },
  Confirmee: { action: 'fin', to: 'Attente' },
}

const t2Moves: Record<S2, { action: string; to: S2 }> = {
  Libre: { action: 'audit', to: 'Verifiee' },
  Verifiee: { action: 'lock', to: 'Occupee' },
  Occupee: { action: 'liberer', to: 'Libre' },
}

const availableMoves = computed<GlobalMove[]>(() => {
  const m1 = t1Moves[s1.value]
  const m2 = t2Moves[s2.value]
  const moves: GlobalMove[] = []

  if (!syncEnabled.value) {
    // Pure interleaving: H = empty
    moves.push({
      id: 'i1',
      kind: 'interleave-1',
      action: `T1.${m1.action}`,
      next1: m1.to,
      next2: s2.value,
      enabled: true,
    })
    moves.push({
      id: 'i2',
      kind: 'interleave-2',
      action: `T2.${m2.action}`,
      next1: s1.value,
      next2: m2.to,
      enabled: true,
    })
    return moves
  }

  // Synchronized on H = { 'lock' }
  if (m1.action !== 'lock') {
    moves.push({
      id: 'i1',
      kind: 'interleave-1',
      action: m1.action,
      next1: m1.to,
      next2: s2.value,
      enabled: true,
    })
  }
  if (m2.action !== 'lock') {
    moves.push({
      id: 'i2',
      kind: 'interleave-2',
      action: m2.action,
      next1: s1.value,
      next2: m2.to,
      enabled: true,
    })
  }

  if (m1.action === 'lock' || m2.action === 'lock') {
    const bothReady = m1.action === 'lock' && m2.action === 'lock'
    moves.push({
      id: 'sync-lock',
      kind: 'sync',
      action: 'lock',
      next1: bothReady ? m1.to : s1.value,
      next2: bothReady ? m2.to : s2.value,
      enabled: bothReady,
      reason: bothReady
        ? 'Rendez-vous prêt : T1 et T2 avancent ensemble'
        : 'En attente : les deux composants doivent proposer lock',
    })
  }

  return moves
})

const inconsistencyWarning = computed(
  () => s1.value === 'Confirmee' && s2.value !== 'Occupee'
)

function executeMove(move: GlobalMove) {
  if (!move.enabled) return
  const fromLabel = `(${s1.value}, ${s2.value})`
  s1.value = move.next1
  s2.value = move.next2
  const toLabel = `(${s1.value}, ${s2.value})`
  const kindLabel = move.kind === 'sync' ? 'Synchronisation (H)' : 'Entrelacement'
  history.value.unshift({ from: fromLabel, action: move.action, to: toLabel, kind: kindLabel })
  if (history.value.length > 4) history.value.pop()
}

function setMode(sync: boolean) {
  syncEnabled.value = sync
  reset()
}

function reset() {
  s1.value = 'Attente'
  s2.value = 'Libre'
  history.value = []
}
</script>

<template>
  <div class="p-3.5 rounded-xl border border-slate-300 bg-slate-50 text-slate-800 text-xs shadow-sm">
    <!-- Top Controls -->
    <div class="flex flex-wrap items-center justify-between gap-2 mb-3">
      <div class="flex gap-1.5">
        <button
          @click="setMode(true)"
          :class="syncEnabled ? 'bg-purple-700 text-white' : 'bg-white border border-slate-300 text-slate-700'"
          class="px-2.5 py-1 rounded font-semibold cursor-pointer"
        >
          1. Composition synchronisée (H = &#123;lock&#125;)
        </button>
        <button
          @click="setMode(false)"
          :class="!syncEnabled ? 'bg-amber-700 text-white' : 'bg-white border border-slate-300 text-slate-700'"
          class="px-2.5 py-1 rounded font-semibold cursor-pointer"
        >
          2. Entrelacement pur (H = ∅)
        </button>
      </div>
      <button
        @click="reset"
        class="px-2.5 py-1 rounded border border-slate-300 bg-white font-semibold cursor-pointer hover:bg-slate-100"
      >
        Réinitialiser
      </button>
    </div>

    <!-- Components + Global State -->
    <div class="grid grid-cols-3 gap-2.5 mb-3">
      <div class="p-2.5 rounded-lg bg-white border border-blue-200">
        <div class="font-bold text-blue-900 mb-1">T1 : Demande</div>
        <div class="flex items-center gap-1 font-mono text-[11px]">
          <span
            v-for="st in ['Attente', 'Prete', 'Confirmee']"
            :key="st"
            class="px-1.5 py-0.5 rounded"
            :class="s1 === st ? 'bg-blue-600 text-white font-bold' : 'bg-slate-100 text-slate-500'"
          >
            {{ st }}
          </span>
        </div>
        <div class="mt-1.5 text-[11px] text-slate-600 font-mono">
          Suivant : {{ t1Moves[s1].action }} → {{ t1Moves[s1].to }}
        </div>
      </div>

      <div class="p-2.5 rounded-lg bg-white border border-emerald-200">
        <div class="font-bold text-emerald-900 mb-1">T2 : Ressource Place</div>
        <div class="flex items-center gap-1 font-mono text-[11px]">
          <span
            v-for="st in ['Libre', 'Verifiee', 'Occupee']"
            :key="st"
            class="px-1.5 py-0.5 rounded"
            :class="s2 === st ? 'bg-emerald-600 text-white font-bold' : 'bg-slate-100 text-slate-500'"
          >
            {{ st }}
          </span>
        </div>
        <div class="mt-1.5 text-[11px] text-slate-600 font-mono">
          Suivant : {{ t2Moves[s2].action }} → {{ t2Moves[s2].to }}
        </div>
      </div>

      <div
        class="p-2.5 rounded-lg border flex flex-col justify-center text-center"
        :class="inconsistencyWarning ? 'bg-red-50 border-red-400 text-red-900' : 'bg-purple-50 border-purple-300 text-purple-950'"
      >
        <div class="text-[11px] font-semibold">État composé (s1, s2)</div>
        <div class="font-mono font-bold text-sm mt-0.5">({{ s1 }}, {{ s2 }})</div>
        <div class="text-[10px] mt-0.5 font-semibold">
          {{ inconsistencyWarning ? '⚠️ Confirmee sans Place Occupee !' : '✅ Cohérence respectée' }}
        </div>
      </div>
    </div>

    <!-- Available Global Transitions -->
    <div class="bg-white rounded-lg border border-slate-200 p-2.5 mb-2.5">
      <div class="font-bold text-slate-700 mb-1.5">Transitions dans T1 || T2 :</div>
      <div class="flex flex-wrap gap-2">
        <button
          v-for="m in availableMoves"
          :key="m.id"
          @click="executeMove(m)"
          :disabled="!m.enabled"
          class="px-2.5 py-1.5 rounded-md border font-mono text-[11px] text-left cursor-pointer disabled:opacity-45 disabled:cursor-not-allowed"
          :class="
            m.kind === 'sync'
              ? 'bg-purple-50 border-purple-400 text-purple-950 hover:bg-purple-100'
              : 'bg-blue-50 border-blue-300 text-blue-950 hover:bg-blue-100'
          "
        >
          <div class="font-bold">
            {{ m.kind === 'sync' ? '🔗 Synchro' : '🔀 Entrelacement' }} : {{ m.action }} → ({{ m.next1 }}, {{ m.next2 }})
          </div>
          <div v-if="m.reason" class="text-[10px] font-sans text-purple-800">{{ m.reason }}</div>
        </button>
      </div>
    </div>

    <!-- Trace Log -->
    <div class="bg-white rounded-lg border border-slate-200 p-2 font-mono text-[11px] min-h-16 space-y-0.5">
      <div v-if="history.length === 0" class="text-slate-400 font-sans italic">
        Exécutez des transitions pour comparer entrelacement (1 composant) et synchronisation (2 composants)...
      </div>
      <div v-for="(item, idx) in history" :key="idx" class="flex items-center justify-between">
        <span>{{ item.from }} <strong class="text-indigo-700">--{{ item.action }}→</strong> {{ item.to }}</span>
        <span
          class="px-1.5 py-0.2 rounded text-[10px] font-sans font-semibold"
          :class="item.kind.startsWith('Synchro') ? 'bg-purple-100 text-purple-900' : 'bg-blue-100 text-blue-900'"
        >
          {{ item.kind }}
        </span>
      </div>
    </div>
  </div>
</template>
