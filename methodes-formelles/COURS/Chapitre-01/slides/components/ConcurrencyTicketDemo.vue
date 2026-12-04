<script setup lang="ts">
import { ref, computed } from 'vue'

type StepLog = { actor: string; action: string; ok: boolean }

const mode = ref<'sequential' | 'concurrent-buggy' | 'concurrent-safe'>('concurrent-buggy')
const tickets = ref(1)
const userAHasTicket = ref(false)
const userBHasTicket = ref(false)
const step = ref(0)
const logs = ref<StepLog[]>([])

const invariantViolated = computed(() => userAHasTicket.value && userBHasTicket.value)

function reset(newMode?: 'sequential' | 'concurrent-buggy' | 'concurrent-safe') {
  if (newMode) mode.value = newMode
  tickets.value = 1
  userAHasTicket.value = false
  userBHasTicket.value = false
  step.value = 0
  logs.value = []
}

function nextStep() {
  if (mode.value === 'sequential') {
    if (step.value === 0) {
      logs.value.push({ actor: 'Test 1 (User A)', action: 'Lit places = 1 → réserve et décrémente (places = 0)', ok: true })
      tickets.value = 0
      userAHasTicket.value = true
    } else if (step.value === 1) {
      logs.value.push({ actor: 'Test 2 (User B)', action: 'Lit places = 0 → réservation refusée', ok: true })
    }
    step.value = Math.min(step.value + 1, 2)
  } else if (mode.value === 'concurrent-buggy') {
    if (step.value === 0) {
      logs.value.push({ actor: 'User A', action: 'Lit places = 1 (condition vraie)', ok: true })
    } else if (step.value === 1) {
      logs.value.push({ actor: 'User B', action: 'Lit places = 1 avant la mise à jour de A !', ok: false })
    } else if (step.value === 2) {
      tickets.value = 0
      userAHasTicket.value = true
      logs.value.push({ actor: 'User A', action: 'Attribue le billet et écrit places = 0', ok: true })
    } else if (step.value === 3) {
      tickets.value = -1
      userBHasTicket.value = true
      logs.value.push({ actor: 'User B', action: 'Attribue LE MÊME billet et écrit places = -1 !', ok: false })
    }
    step.value = Math.min(step.value + 1, 4)
  } else {
    if (step.value === 0) {
      logs.value.push({ actor: 'Verrou atomique', action: 'User A acquiert la section critique : places = 1 ≥ 1', ok: true })
      tickets.value = 0
      userAHasTicket.value = true
    } else if (step.value === 1) {
      logs.value.push({ actor: 'Verrou atomique', action: 'User B entre ensuite : places = 0 < 1 → rejeté', ok: true })
    }
    step.value = Math.min(step.value + 1, 2)
  }
}

const maxSteps = computed(() => (mode.value === 'concurrent-buggy' ? 4 : 2))
</script>

<template>
  <div class="p-4 rounded-xl border border-slate-300 bg-slate-50/90 text-slate-800 text-sm shadow-sm">
    <div class="flex flex-wrap gap-2 mb-3 items-center justify-between">
      <div class="flex gap-1.5">
        <button
          @click="reset('sequential')"
          :class="mode === 'sequential' ? 'bg-blue-700 text-white' : 'bg-white border border-slate-300'"
          class="px-2.5 py-1 rounded text-xs font-semibold cursor-pointer"
        >
          1. Test séquentiel
        </button>
        <button
          @click="reset('concurrent-buggy')"
          :class="mode === 'concurrent-buggy' ? 'bg-amber-700 text-white' : 'bg-white border border-slate-300'"
          class="px-2.5 py-1 rounded text-xs font-semibold cursor-pointer"
        >
          2. Concurrence sans garde
        </button>
        <button
          @click="reset('concurrent-safe')"
          :class="mode === 'concurrent-safe' ? 'bg-emerald-700 text-white' : 'bg-white border border-slate-300'"
          class="px-2.5 py-1 rounded text-xs font-semibold cursor-pointer"
        >
          3. Avec invariant vérifié
        </button>
      </div>
      <div class="flex gap-1.5">
        <button
          @click="nextStep"
          :disabled="step >= maxSteps"
          class="px-3 py-1 rounded text-xs font-bold bg-indigo-600 text-white disabled:opacity-40 cursor-pointer"
        >
          Étape suivante →
        </button>
        <button
          @click="reset()"
          class="px-2.5 py-1 rounded text-xs border border-slate-300 bg-white cursor-pointer"
        >
          Réinitialiser
        </button>
      </div>
    </div>

    <div class="grid grid-cols-3 gap-2 mb-3 text-center">
      <div class="p-2 rounded bg-white border" :class="tickets < 0 ? 'border-red-500 bg-red-50' : 'border-slate-200'">
        <div class="text-xs text-slate-500">places_disponibles</div>
        <div class="text-xl font-mono font-bold" :class="tickets < 0 ? 'text-red-600' : 'text-slate-800'">
          {{ tickets }}
        </div>
      </div>
      <div class="p-2 rounded bg-white border border-slate-200">
        <div class="text-xs text-slate-500">Billet User A / User B</div>
        <div class="text-sm font-mono font-bold mt-1">
          A: {{ userAHasTicket ? '🎟️ Oui' : '—' }} | B: {{ userBHasTicket ? '🎟️ Oui' : '—' }}
        </div>
      </div>
      <div
        class="p-2 rounded border font-semibold flex flex-col justify-center"
        :class="invariantViolated || tickets < 0 ? 'bg-red-100 border-red-400 text-red-800' : 'bg-emerald-50 border-emerald-300 text-emerald-800'"
      >
        <div class="text-xs">Sûreté : ¬(A ∧ B) ∧ places ≥ 0</div>
        <div class="text-sm mt-0.5">
          {{ invariantViolated || tickets < 0 ? '❌ VIOLÉE' : '✅ RESPECTÉE' }}
        </div>
      </div>
    </div>

    <div class="bg-white rounded border border-slate-200 p-2 min-h-20 space-y-1 font-mono text-xs">
      <div v-if="logs.length === 0" class="text-slate-400 italic">
        Cliquez sur « Étape suivante » pour dérouler l'exécution...
      </div>
      <div v-for="(item, idx) in logs" :key="idx" :class="item.ok ? 'text-slate-700' : 'text-red-700 font-semibold'">
        [{{ idx + 1 }}] {{ item.actor }} : {{ item.action }}
      </div>
    </div>
  </div>
</template>
