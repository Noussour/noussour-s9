<script setup lang="ts">
import { ref, computed } from 'vue'

const s = ref(1000)
const m = ref(300)

const c1 = computed(() => s.value >= 0)
const c2 = computed(() => m.value > 0)
const c3 = computed(() => m.value <= s.value)
const preValid = computed(() => c1.value && c2.value && c3.value)

const nextS = computed(() => s.value - m.value)
const invariantHolds = computed(() => nextS.value >= 0)

function setPreset(solde: number, montant: number) {
  s.value = solde
  m.value = montant
}
</script>

<template>
  <div class="p-4 rounded-xl border border-slate-300 bg-slate-50 text-slate-800 text-sm shadow-sm">
    <div class="flex flex-wrap gap-2 mb-3 items-center justify-between">
      <div class="text-xs font-bold uppercase tracking-wide text-indigo-800">
        Simulateur du contrat : { s ≥ 0 ∧ m &gt; 0 ∧ m ≤ s } retrait(s, m) { s' = s − m }
      </div>
      <div class="flex gap-1.5">
        <button @click="setPreset(1000, 300)" class="px-2 py-0.5 text-xs rounded bg-white border border-slate-300 cursor-pointer">
          Valide (1000, 300)
        </button>
        <button @click="setPreset(1000, 1200)" class="px-2 py-0.5 text-xs rounded bg-white border border-slate-300 cursor-pointer">
          Découvert (1000, 1200)
        </button>
        <button @click="setPreset(500, 0)" class="px-2 py-0.5 text-xs rounded bg-white border border-slate-300 cursor-pointer">
          Nul (500, 0)
        </button>
      </div>
    </div>

    <div class="grid grid-cols-2 gap-4 mb-3">
      <label class="block bg-white p-2.5 rounded border border-slate-200">
        <div class="flex justify-between text-xs font-semibold mb-1">
          <span>Solde initial (s)</span>
          <span class="font-mono text-indigo-700">{{ s }} DA</span>
        </div>
        <input type="range" min="-200" max="1500" step="100" v-model.number="s" class="w-full" />
      </label>

      <label class="block bg-white p-2.5 rounded border border-slate-200">
        <div class="flex justify-between text-xs font-semibold mb-1">
          <span>Montant demandé (m)</span>
          <span class="font-mono text-indigo-700">{{ m }} DA</span>
        </div>
        <input type="range" min="-100" max="1500" step="100" v-model.number="m" class="w-full" />
      </label>
    </div>

    <div class="grid grid-cols-3 gap-2 mb-3 font-mono text-xs">
      <div class="p-2 rounded border" :class="c1 ? 'bg-emerald-50 border-emerald-300 text-emerald-800' : 'bg-red-50 border-red-300 text-red-800'">
        s ≥ 0 : {{ c1 ? 'Vrai ✅' : 'Faux ❌' }}
      </div>
      <div class="p-2 rounded border" :class="c2 ? 'bg-emerald-50 border-emerald-300 text-emerald-800' : 'bg-red-50 border-red-300 text-red-800'">
        m &gt; 0 : {{ c2 ? 'Vrai ✅' : 'Faux ❌' }}
      </div>
      <div class="p-2 rounded border" :class="c3 ? 'bg-emerald-50 border-emerald-300 text-emerald-800' : 'bg-red-50 border-red-300 text-red-800'">
        m ≤ s : {{ c3 ? 'Vrai ✅' : 'Faux ❌' }}
      </div>
    </div>

    <div
      class="p-2.5 rounded border text-xs flex items-center justify-between"
      :class="preValid ? 'bg-emerald-100 border-emerald-400 text-emerald-900' : 'bg-amber-50 border-amber-400 text-amber-900'"
    >
      <div v-if="preValid">
        <strong>Précondition satisfaite :</strong> retrait autorisé → Postcondition :
        <span class="font-mono font-bold">s' = {{ s }} − {{ m }} = {{ nextS }} DA</span>
        (invariant s' ≥ 0 préservé ✅)
      </div>
      <div v-else>
        <strong>Précondition non satisfaite :</strong> le contrat bloque l'appel.
        Sans garde, s' deviendrait <span class="font-mono font-bold">{{ nextS }} DA</span>
        ({{ invariantHolds ? 'opération invalide (m ≤ 0)' : 'violation de s ≥ 0 ❌' }}).
      </div>
    </div>
  </div>
</template>
