<script setup lang="ts">
import { ref, computed } from 'vue'

type Light = 'Rouge' | 'Orange' | 'Vert'

const lightA = ref<Light>('Rouge')
const lightB = ref<Light>('Vert')
const buggyAllowBothGreen = ref(false)
const printerQueue = ref<string[]>(['P1', 'P2'])
const fairMode = ref(true)
const history = ref<string[]>([])

const safetyOk = computed(() => !(lightA.value === 'Vert' && lightB.value === 'Vert'))

function cycleA() {
  if (lightA.value === 'Rouge') {
    if (!buggyAllowBothGreen.value && lightB.value !== 'Rouge') {
      history.value.unshift('Sécurité : A attend que B soit Rouge avant de passer au Vert.')
      return
    }
    lightA.value = 'Vert'
  } else if (lightA.value === 'Vert') {
    lightA.value = 'Orange'
  } else {
    lightA.value = 'Rouge'
  }
}

function cycleB() {
  if (lightB.value === 'Rouge') {
    if (!buggyAllowBothGreen.value && lightA.value !== 'Rouge') {
      history.value.unshift('Sécurité : B attend que A soit Rouge avant de passer au Vert.')
      return
    }
    lightB.value = 'Vert'
  } else if (lightB.value === 'Vert') {
    lightB.value = 'Orange'
  } else {
    lightB.value = 'Rouge'
  }
}

function servePrinter() {
  if (fairMode.value) {
    const next = printerQueue.value.shift()!
    printerQueue.value.push(next)
    history.value.unshift(`Équité (FIFO) : ${next} accède à l'imprimante → vivacité garantie.`)
  } else {
    history.value.unshift("Inéquitable : P1 garde toujours la priorité → famine pour P2 (vivacité violée) !")
  }
  if (history.value.length > 4) history.value.pop()
}

function colorBadge(c: Light) {
  if (c === 'Vert') return 'bg-emerald-500 text-white'
  if (c === 'Orange') return 'bg-amber-400 text-slate-900'
  return 'bg-red-600 text-white'
}
</script>

<template>
  <div class="grid grid-cols-2 gap-3 text-xs text-slate-800">
    <!-- Feux: Sûreté & Accessibilité -->
    <div class="p-3 rounded-xl border border-slate-300 bg-slate-50">
      <div class="font-bold text-indigo-900 mb-2">1. Sûreté &amp; Accessibilité (Feux A / B)</div>
      <div class="flex gap-2 mb-2">
        <button @click="cycleA" class="flex-1 p-2 rounded bg-white border border-slate-300 cursor-pointer">
          <div>Direction A</div>
          <span :class="colorBadge(lightA)" class="inline-block mt-1 px-2 py-0.5 rounded font-bold">{{ lightA }}</span>
        </button>
        <button @click="cycleB" class="flex-1 p-2 rounded bg-white border border-slate-300 cursor-pointer">
          <div>Direction B</div>
          <span :class="colorBadge(lightB)" class="inline-block mt-1 px-2 py-0.5 rounded font-bold">{{ lightB }}</span>
        </button>
      </div>
      <label class="flex items-center gap-1.5 mb-2 cursor-pointer">
        <input type="checkbox" v-model="buggyAllowBothGreen" />
        <span>Désactiver la garde (simuler un bug)</span>
      </label>
      <div
        class="p-2 rounded border font-semibold"
        :class="safetyOk ? 'bg-emerald-50 border-emerald-300 text-emerald-800' : 'bg-red-100 border-red-400 text-red-800'"
      >
        Sûreté ¬(A_vert ∧ B_vert) : {{ safetyOk ? '✅ Respectée' : '❌ COLLISION !' }}
      </div>
    </div>

    <!-- Imprimante: Vivacité & Équité -->
    <div class="p-3 rounded-xl border border-slate-300 bg-slate-50">
      <div class="font-bold text-indigo-900 mb-2">2. Vivacité &amp; Équité (Imprimante P1 / P2)</div>
      <div class="flex items-center justify-between mb-2">
        <label class="flex items-center gap-1.5 cursor-pointer">
          <input type="checkbox" v-model="fairMode" />
          <span>Ordonnanceur équitable (FIFO)</span>
        </label>
        <button @click="servePrinter" class="px-2.5 py-1 rounded bg-indigo-600 text-white font-bold cursor-pointer">
          Traiter requête
        </button>
      </div>
      <div class="mb-2 font-mono bg-white p-1.5 rounded border border-slate-200">
        File d'attente : [ {{ printerQueue.join(' → ') }} ]
      </div>
      <div class="bg-white rounded border border-slate-200 p-1.5 min-h-14 space-y-0.5 font-mono text-[11px]">
        <div v-if="history.length === 0" class="text-slate-400">Interagissez avec un système...</div>
        <div v-for="(h, i) in history" :key="i">{{ h }}</div>
      </div>
    </div>
  </div>
</template>
