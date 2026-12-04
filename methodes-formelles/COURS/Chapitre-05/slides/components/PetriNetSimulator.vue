<script setup lang="ts">
import { ref, computed } from 'vue'

type Marking = { disp: number; att: number; conf: number; rej: number }
type TransitionId = 't1' | 't2' | 't3' | 't4'

const m = ref<Marking>({ disp: 2, att: 1, conf: 0, rej: 0 })
const useInhibitor = ref(true)
const queueOpen = ref(true)
const maxObserved = ref(2)
const logs = ref<string[]>([])

const enabled = computed<Record<TransitionId, boolean>>(() => ({
  t1: queueOpen.value,
  t2: m.value.disp >= 1 && m.value.att >= 1,
  t3: m.value.conf >= 1,
  t4: m.value.att >= 1 && (!useInhibitor.value || m.value.disp === 0),
}))

const enabledCount = computed(() =>
  (['t1', 't2', 't3', 't4'] as TransitionId[]).filter((t) => enabled.value[t]).length,
)

const isDeadlock = computed(() => enabledCount.value === 0)
const conservedCapacity = computed(() => m.value.disp + m.value.conf)

function formatM(mk: Marking) {
  return `(${mk.disp}, ${mk.att}, ${mk.conf}, ${mk.rej})`
}

function updateMax() {
  const curMax = Math.max(m.value.disp, m.value.att, m.value.conf, m.value.rej)
  if (curMax > maxObserved.value) maxObserved.value = curMax
}

function fire(t: TransitionId) {
  if (!enabled.value[t]) return
  const before = formatM(m.value)
  if (t === 't1') {
    m.value.att += 1
  } else if (t === 't2') {
    m.value.disp -= 1
    m.value.att -= 1
    m.value.conf += 1
  } else if (t === 't3') {
    m.value.conf -= 1
    m.value.disp += 1
  } else if (t === 't4') {
    m.value.att -= 1
    m.value.rej += 1
  }
  updateMax()
  const labels: Record<TransitionId, string> = {
    t1: 't1: Soumettre',
    t2: 't2: Confirmer',
    t3: 't3: Annuler',
    t4: 't4: Rejeter',
  }
  logs.value.unshift(`${before} [${labels[t]}⟩ ${formatM(m.value)}`)
  if (logs.value.length > 5) logs.value.pop()
}

function applyPreset(preset: 'initial' | 'last' | 'full' | 'deadlock') {
  logs.value = []
  if (preset === 'initial') {
    m.value = { disp: 2, att: 1, conf: 0, rej: 0 }
    queueOpen.value = true
  } else if (preset === 'last') {
    m.value = { disp: 1, att: 1, conf: 0, rej: 0 }
    queueOpen.value = true
  } else if (preset === 'full') {
    m.value = { disp: 0, att: 2, conf: 2, rej: 0 }
    queueOpen.value = true
  } else {
    m.value = { disp: 2, att: 0, conf: 0, rej: 0 }
    queueOpen.value = false
  }
  maxObserved.value = Math.max(m.value.disp, m.value.att, m.value.conf, m.value.rej)
}

function tokenOffsets(count: number): Array<[number, number]> {
  if (count === 1) return [[0, 0]]
  if (count === 2) return [[-6, 0], [6, 0]]
  if (count === 3) return [[-6, 4], [6, 4], [0, -6]]
  if (count === 4) return [[-6, -5], [6, -5], [-6, 5], [6, 5]]
  return []
}
</script>

<template>
  <div class="p-3 rounded-xl border border-slate-300 bg-slate-50 text-slate-800 text-xs shadow-sm">
    <!-- Controls -->
    <div class="flex flex-wrap items-center justify-between gap-1.5 mb-2.5">
      <div class="flex flex-wrap gap-1">
        <button @click="applyPreset('initial')" class="px-2 py-1 rounded bg-white border border-slate-300 hover:bg-slate-100 font-semibold cursor-pointer">
          Initial (2,1,0,0)
        </button>
        <button @click="applyPreset('last')" class="px-2 py-1 rounded bg-white border border-slate-300 hover:bg-slate-100 font-semibold cursor-pointer">
          Dernière place (1,1,0,0)
        </button>
        <button @click="applyPreset('full')" class="px-2 py-1 rounded bg-white border border-slate-300 hover:bg-slate-100 font-semibold cursor-pointer">
          Complet (0,2,2,0)
        </button>
        <button @click="applyPreset('deadlock')" class="px-2 py-1 rounded bg-red-50 border border-red-300 text-red-800 hover:bg-red-100 font-semibold cursor-pointer">
          Tester blocage
        </button>
      </div>
      <div class="flex items-center gap-2">
        <label class="flex items-center gap-1 cursor-pointer bg-white px-2 py-1 rounded border border-slate-300">
          <input type="checkbox" v-model="useInhibitor" class="accent-red-600" />
          <span class="font-semibold">Arc inhibiteur (---o)</span>
        </label>
        <label class="flex items-center gap-1 cursor-pointer bg-white px-2 py-1 rounded border border-slate-300">
          <input type="checkbox" v-model="queueOpen" class="accent-blue-700" />
          <span class="font-semibold">Guichet t1 ouvert</span>
        </label>
      </div>
    </div>

    <div class="grid grid-cols-12 gap-3 items-stretch">
      <!-- Interactive SVG Petri Net -->
      <div class="col-span-7 bg-white rounded-lg border border-slate-200 p-1.5 flex flex-col justify-between">
        <svg viewBox="0 0 490 225" class="w-full h-48 select-none">
          <defs>
            <marker id="pn-arr" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">
              <path d="M 0 1 L 10 5 L 0 9 z" fill="#334155" />
            </marker>
            <marker id="pn-arr-green" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">
              <path d="M 0 1 L 10 5 L 0 9 z" fill="#047857" />
            </marker>
            <marker id="pn-inhib" viewBox="0 0 12 12" refX="9" refY="6" markerWidth="8" markerHeight="8" orient="auto">
              <circle cx="6" cy="6" r="4.5" fill="#ffffff" stroke="#dc2626" stroke-width="2" />
            </marker>
          </defs>

          <!-- Arcs -->
          <!-- t1 -> P_att -->
          <line x1="78" y1="158" x2="128" y2="158" stroke="#334155" stroke-width="1.8" marker-end="url(#pn-arr)" />
          <!-- P_disp -> t2 -->
          <line x1="176" y1="68" x2="236" y2="96" stroke="#334155" stroke-width="1.8" marker-end="url(#pn-arr)" />
          <!-- P_att -> t2 -->
          <line x1="176" y1="148" x2="236" y2="112" stroke="#334155" stroke-width="1.8" marker-end="url(#pn-arr)" />
          <!-- t2 -> P_conf -->
          <line x1="296" y1="104" x2="342" y2="104" stroke="#047857" stroke-width="1.8" marker-end="url(#pn-arr-green)" />
          <!-- P_conf -> t3 -->
          <line x1="368" y1="80" x2="368" y2="48" stroke="#334155" stroke-width="1.8" marker-end="url(#pn-arr)" />
          <!-- t3 -> P_disp -->
          <path d="M 332 32 L 154 32 L 154 37" fill="none" stroke="#334155" stroke-width="1.8" marker-end="url(#pn-arr)" />
          <!-- P_att -> t4 -->
          <line x1="176" y1="164" x2="236" y2="184" stroke="#334155" stroke-width="1.8" marker-end="url(#pn-arr)" />
          <!-- t4 -> P_rej -->
          <line x1="296" y1="186" x2="342" y2="186" stroke="#334155" stroke-width="1.8" marker-end="url(#pn-arr)" />
          <!-- Inhibitor arc: P_disp -> t4 -->
          <path
            v-if="useInhibitor"
            d="M 166 78 L 245 174"
            fill="none"
            stroke="#dc2626"
            stroke-width="2"
            stroke-dasharray="4 2"
            marker-end="url(#pn-inhib)"
          />
          <text v-if="useInhibitor" x="190" y="138" style="font-size: 9px" fill="#b91c1c" font-weight="bold">M=0</text>

          <!-- Transitions (clickable) -->
          <!-- t1 -->
          <g @click="fire('t1')" :class="enabled.t1 ? 'cursor-pointer' : 'cursor-not-allowed opacity-55'">
            <rect x="6" y="142" width="74" height="32" rx="5" :fill="enabled.t1 ? '#d1fae5' : '#f1f5f9'" :stroke="enabled.t1 ? '#047857' : '#94a3b8'" stroke-width="2" />
            <text x="43" y="162" text-anchor="middle" style="font-size: 9.5px" font-weight="bold" :fill="enabled.t1 ? '#065f46' : '#64748b'">t1: Soumettre</text>
          </g>

          <!-- t2 -->
          <g @click="fire('t2')" :class="enabled.t2 ? 'cursor-pointer' : 'cursor-not-allowed opacity-55'">
            <rect x="234" y="88" width="66" height="32" rx="5" :fill="enabled.t2 ? '#d1fae5' : '#f1f5f9'" :stroke="enabled.t2 ? '#047857' : '#94a3b8'" stroke-width="2" />
            <text x="267" y="108" text-anchor="middle" style="font-size: 9.5px" font-weight="bold" :fill="enabled.t2 ? '#065f46' : '#64748b'">t2: Confirm.</text>
          </g>

          <!-- t3 -->
          <g @click="fire('t3')" :class="enabled.t3 ? 'cursor-pointer' : 'cursor-not-allowed opacity-55'">
            <rect x="332" y="16" width="72" height="30" rx="5" :fill="enabled.t3 ? '#d1fae5' : '#f1f5f9'" :stroke="enabled.t3 ? '#047857' : '#94a3b8'" stroke-width="2" />
            <text x="368" y="35" text-anchor="middle" style="font-size: 9.5px" font-weight="bold" :fill="enabled.t3 ? '#065f46' : '#64748b'">t3: Annuler</text>
          </g>

          <!-- t4 -->
          <g @click="fire('t4')" :class="enabled.t4 ? 'cursor-pointer' : 'cursor-not-allowed opacity-55'">
            <rect x="234" y="170" width="66" height="32" rx="5" :fill="enabled.t4 ? '#fee2e2' : '#f1f5f9'" :stroke="enabled.t4 ? '#dc2626' : '#94a3b8'" stroke-width="2" />
            <text x="267" y="190" text-anchor="middle" style="font-size: 9.5px" font-weight="bold" :fill="enabled.t4 ? '#991b1b' : '#64748b'">t4: Rejeter</text>
          </g>

          <!-- Places -->
          <!-- P_disp (154, 62) -->
          <circle cx="154" cy="62" r="22" :fill="m.disp === 0 ? '#fef2f2' : '#eff6ff'" :stroke="m.disp === 0 ? '#dc2626' : '#1d4ed8'" stroke-width="2" />
          <template v-if="m.disp <= 4">
            <circle v-for="(pt, idx) in tokenOffsets(m.disp)" :key="'d'+idx" :cx="154 + pt[0]" :cy="62 + pt[1]" r="3.5" fill="#1e3a8a" />
          </template>
          <text v-else x="154" y="66" text-anchor="middle" style="font-size: 13px" font-weight="bold" fill="#1e3a8a">{{ m.disp }}</text>
          <text x="154" y="96" text-anchor="middle" style="font-size: 10px" font-weight="bold" fill="#1e3a8a">P_disp ({{ m.disp }})</text>

          <!-- P_att (154, 158) -->
          <circle cx="154" cy="158" r="22" fill="#fffbeb" stroke="#b45309" stroke-width="2" />
          <template v-if="m.att <= 4">
            <circle v-for="(pt, idx) in tokenOffsets(m.att)" :key="'a'+idx" :cx="154 + pt[0]" :cy="158 + pt[1]" r="3.5" fill="#92400e" />
          </template>
          <text v-else x="154" y="162" text-anchor="middle" style="font-size: 13px" font-weight="bold" fill="#92400e">{{ m.att }}</text>
          <text x="154" y="193" text-anchor="middle" style="font-size: 10px" font-weight="bold" fill="#92400e">P_att ({{ m.att }})</text>

          <!-- P_conf (368, 104) -->
          <circle cx="368" cy="104" r="22" fill="#ecfdf5" stroke="#047857" stroke-width="2" />
          <template v-if="m.conf <= 4">
            <circle v-for="(pt, idx) in tokenOffsets(m.conf)" :key="'c'+idx" :cx="368 + pt[0]" :cy="104 + pt[1]" r="3.5" fill="#065f46" />
          </template>
          <text v-else x="368" y="108" text-anchor="middle" style="font-size: 13px" font-weight="bold" fill="#065f46">{{ m.conf }}</text>
          <text x="434" y="108" text-anchor="middle" style="font-size: 10px" font-weight="bold" fill="#065f46">P_conf ({{ m.conf }})</text>

          <!-- P_rej (368, 186) -->
          <circle cx="368" cy="186" r="22" fill="#fef2f2" stroke="#b91c1c" stroke-width="2" />
          <template v-if="m.rej <= 4">
            <circle v-for="(pt, idx) in tokenOffsets(m.rej)" :key="'r'+idx" :cx="368 + pt[0]" :cy="186 + pt[1]" r="3.5" fill="#991b1b" />
          </template>
          <text v-else x="368" y="190" text-anchor="middle" style="font-size: 13px" font-weight="bold" fill="#991b1b">{{ m.rej }}</text>
          <text x="434" y="190" text-anchor="middle" style="font-size: 10px" font-weight="bold" fill="#991b1b">P_rej ({{ m.rej }})</text>
        </svg>

        <div class="text-[11px] text-slate-500 text-center border-t border-slate-100 pt-1">
          Cliquez directement sur une transition <span class="text-emerald-700 font-semibold">verte</span> (ou <span class="text-red-700 font-semibold">rouge</span>) pour la franchir.
        </div>
      </div>

      <!-- Status & Properties Panel -->
      <div class="col-span-5 flex flex-col gap-2">
        <div class="p-2 rounded-lg bg-white border border-slate-200">
          <div class="text-[11px] text-slate-500">Marquage courant (P_disp, P_att, P_conf, P_rej)</div>
          <div class="text-base font-mono font-bold text-blue-900 mt-0.5">
            M = {{ formatM(m) }}
          </div>
        </div>

        <div class="grid grid-cols-2 gap-1.5">
          <div class="p-2 rounded-lg bg-emerald-50 border border-emerald-200">
            <div class="text-[10px] text-emerald-800 font-semibold">Conservation capacité</div>
            <div class="font-mono font-bold text-emerald-900">P_disp + P_conf = {{ conservedCapacity }}</div>
          </div>
          <div class="p-2 rounded-lg bg-blue-50 border border-blue-200">
            <div class="text-[10px] text-blue-800 font-semibold">Max observé</div>
            <div class="font-mono font-bold text-blue-900">
              k = {{ maxObserved }} {{ queueOpen ? '(P_att non bornée)' : '(borné)' }}
            </div>
          </div>
        </div>

        <div
          class="p-2 rounded-lg border font-semibold"
          :class="isDeadlock ? 'bg-red-100 border-red-400 text-red-900' : 'bg-slate-100 border-slate-300 text-slate-800'"
        >
          <span v-if="isDeadlock">⛔ BLOCAGE (Deadlock) : ∀t ∈ T, ¬Enabled(M, t)</span>
          <span v-else>✅ {{ enabledCount }} transition(s) franchissable(s) depuis M</span>
        </div>

        <div class="p-2 rounded-lg bg-white border border-slate-200 flex-1 font-mono text-[11px] space-y-0.5 overflow-hidden">
          <div class="text-slate-400 font-sans text-[10px] uppercase tracking-wide">Journal des tirs</div>
          <div v-if="logs.length === 0" class="text-slate-400 italic">Aucun franchissement encore effectué...</div>
          <div v-for="(entry, i) in logs" :key="i" class="text-slate-700 truncate">
            {{ entry }}
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
