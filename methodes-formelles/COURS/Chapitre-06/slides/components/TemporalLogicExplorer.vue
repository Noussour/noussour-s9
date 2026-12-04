<script setup lang="ts">
import { ref, computed } from 'vue'

type StateId = 's0' | 's1' | 's2' | 's3' | 's4'
type FormulaId =
  | 'ltl_g_nodbl'
  | 'ltl_f_conf'
  | 'ltl_u'
  | 'ctl_ex_conf'
  | 'ctl_ef_conf'
  | 'ctl_af_conf'
  | 'ctl_ag_nodbl'
  | 'ctl_eg_noconf'

interface KripkeState {
  id: StateId
  label: string
  props: string[]
  x: number
  y: number
}

const fairModel = ref(false)
const selectedState = ref<StateId>('s0')
const selectedFormula = ref<FormulaId>('ctl_af_conf')

const states: KripkeState[] = [
  { id: 's0', label: 's₀', props: ['annul', 'att'], x: 70, y: 95 },
  { id: 's1', label: 's₁', props: ['att'], x: 185, y: 48 },
  { id: 's2', label: 's₂', props: ['autre'], x: 185, y: 145 },
  { id: 's3', label: 's₃', props: ['conf'], x: 320, y: 48 },
  { id: 's4', label: 's₄', props: ['att'], x: 320, y: 145 },
]

const transitions = computed<Record<StateId, StateId[]>>(() => ({
  s0: fairModel.value ? ['s1'] : ['s1', 's2'],
  s1: fairModel.value ? ['s3'] : ['s3', 's4'],
  s2: fairModel.value ? ['s3'] : ['s2'],
  s3: ['s3'],
  s4: fairModel.value ? ['s3'] : ['s4'],
}))

const stateMap = Object.fromEntries(states.map((s) => [s.id, s])) as Record<StateId, KripkeState>

// Exact CTL & LTL evaluation on the finite 5-state Kripke graph
function hasProp(s: StateId, p: string) {
  return stateMap[s].props.includes(p)
}

function evalCtlSat(f: FormulaId): Set<StateId> {
  const R = transitions.value
  const all: StateId[] = ['s0', 's1', 's2', 's3', 's4']
  const pre = (target: Set<StateId>) =>
    new Set(all.filter((s) => R[s].some((nxt) => target.has(nxt))))
  const preAll = (target: Set<StateId>) =>
    new Set(all.filter((s) => R[s].every((nxt) => target.has(nxt))))

  const conf = new Set(all.filter((s) => hasProp(s, 'conf')))
  const att = new Set(all.filter((s) => hasProp(s, 'att')))
  const nodbl = new Set(all) // ¬dbl holds everywhere in this model

  if (f === 'ctl_ex_conf') return pre(conf)

  if (f === 'ctl_ef_conf' || f === 'ltl_f_conf') {
    // EF conf (also used for existential path witness in LTL F conf)
    let z = new Set(conf)
    let changed = true
    while (changed) {
      changed = false
      for (const s of pre(z)) {
        if (!z.has(s)) {
          z.add(s)
          changed = true
        }
      }
    }
    if (f === 'ctl_ef_conf') return z
    // For LTL universal F conf from s: true iff AF conf
    let zaf = new Set(conf)
    changed = true
    while (changed) {
      changed = false
      for (const s of preAll(zaf)) {
        if (!zaf.has(s)) {
          zaf.add(s)
          changed = true
        }
      }
    }
    return zaf
  }

  if (f === 'ctl_af_conf') {
    let z = new Set(conf)
    let changed = true
    while (changed) {
      changed = false
      for (const s of preAll(z)) {
        if (!z.has(s)) {
          z.add(s)
          changed = true
        }
      }
    }
    return z
  }

  if (f === 'ltl_g_nodbl' || f === 'ctl_ag_nodbl') {
    return nodbl
  }

  if (f === 'ctl_eg_noconf') {
    let z = new Set(all.filter((s) => !conf.has(s)))
    let changed = true
    while (changed) {
      changed = false
      const p = pre(z)
      for (const s of [...z]) {
        if (!p.has(s)) {
          z.delete(s)
          changed = true
        }
      }
    }
    return z
  }

  // ltl_u : att U conf (universally on all paths from s)
  // A[att U conf]: least fixed point of conf ∪ (att ∩ PreAll(Z))
  let z = new Set(conf)
  let changed = true
  while (changed) {
    changed = false
    for (const s of preAll(z)) {
      if (att.has(s) && !z.has(s)) {
        z.add(s)
        changed = true
      }
    }
  }
  return z
}

const formulaMeta: Record<
  FormulaId,
  { family: 'LTL' | 'CTL'; label: string; desc: string }
> = {
  ltl_g_nodbl: {
    family: 'LTL',
    label: 'G ¬double_res',
    desc: 'Sûreté : sur toute trace issue de l’état courant, aucune double réservation.',
  },
  ltl_f_conf: {
    family: 'LTL',
    label: 'F conf_U2',
    desc: 'Vivacité universelle : sur toute trace issue de l’état courant, U2 est confirmé.',
  },
  ltl_u: {
    family: 'LTL',
    label: 'att_U2 U conf_U2',
    desc: 'Until : U2 reste en attente jusqu’à sa confirmation (qui doit finir par arriver).',
  },
  ctl_ex_conf: {
    family: 'CTL',
    label: 'EX conf_U2',
    desc: 'Il existe un successeur immédiat où U2 est confirmé.',
  },
  ctl_ef_conf: {
    family: 'CTL',
    label: 'EF conf_U2',
    desc: 'Capacité : il existe au moins un chemin menant à conf_U2.',
  },
  ctl_af_conf: {
    family: 'CTL',
    label: 'AF conf_U2',
    desc: 'Garantie : sur tous les chemins possibles, conf_U2 finit par être atteint.',
  },
  ctl_ag_nodbl: {
    family: 'CTL',
    label: 'AG ¬double_res',
    desc: 'Invariant arborescent : sur tout l’arbre accessible, pas de double réservation.',
  },
  ctl_eg_noconf: {
    family: 'CTL',
    label: 'EG ¬conf_U2',
    desc: 'Il existe au moins une trace infinie où U2 n’est jamais confirmé.',
  },
}

const satSet = computed(() => evalCtlSat(selectedFormula.value))
const holds = computed(() => satSet.value.has(selectedState.value))

const traceExplanation = computed(() => {
  const s = selectedState.value
  const f = selectedFormula.value
  if (f === 'ltl_g_nodbl' || f === 'ctl_ag_nodbl') {
    return 'Aucun état atteignable ne contient double_res : la propriété de sûreté tient partout.'
  }
  if (f === 'ctl_ex_conf') {
    return holds.value
      ? `${s} a une transition directe vers s₃ (conf).`
      : `Aucun successeur direct de ${s} ne satisfait conf.`
  }
  if (f === 'ctl_ef_conf') {
    return holds.value
      ? `Témoin depuis ${s} : chemin atteignant s₃ (conf).`
      : `Aucun chemin depuis ${s} n’atteint s₃.`
  }
  if (f === 'ctl_eg_noconf') {
    return holds.value
      ? fairModel.value
        ? `Aucun cycle sans conf depuis ${s}.`
        : `Chemin témoin évitant s₃ : ${s === 's0' ? 's₀ → s₁ → (s₄)ω' : s === 's1' ? 's₁ → (s₄)ω' : `${s} → (${s})ω`}.`
      : `Toute exécution issue de ${s} finit par atteindre s₃ (conf).`
  }
  if (f === 'ltl_u') {
    if (holds.value) {
      return `Sur tous les chemins depuis ${s}, att reste vrai jusqu’à atteindre s₃ (conf).`
    }
    return s === 's2'
      ? `Contre-exemple : en s₂, att est faux et conf n’est pas atteint.`
      : `Contre-exemple en lasso : ${s} → … → (s₄)ω (ou (s₂)ω) sans jamais atteindre conf.`
  }
  // ltl_f_conf or ctl_af_conf
  if (holds.value) {
    return `Toutes les exécutions issues de ${s} atteignent s₃ (conf).`
  }
  return `Contre-exemple depuis ${s} : la boucle ${s === 's0' ? 's₀ → s₁ → (s₄)ω' : s === 's1' ? 's₁ → (s₄)ω' : `${s} → (${s})ω`} ne confirme jamais U2.`
})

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
      <div class="flex items-center gap-2">
        <span class="font-bold text-indigo-900">État initial / évalué :</span>
        <button
          v-for="st in states"
          :key="st.id"
          @click="selectedState = st.id"
          :class="selectedState === st.id ? 'bg-indigo-700 text-white' : 'bg-white border border-slate-300 text-slate-700'"
          class="px-2 py-0.5 rounded font-mono font-bold cursor-pointer"
        >
          {{ st.label }}
        </button>
      </div>
      <label class="flex items-center gap-1.5 px-2.5 py-1 rounded bg-white border border-slate-300 cursor-pointer font-medium">
        <input type="checkbox" v-model="fairModel" />
        <span>Forcer la progression équitable vers s₃ (supprimer boucles s₂/s₄)</span>
      </label>
    </div>

    <div class="grid grid-cols-12 gap-3 items-stretch">
      <!-- Kripke SVG -->
      <div class="col-span-6 bg-white rounded-lg border border-slate-200 p-2 flex flex-col justify-between">
        <div class="text-[11px] font-semibold text-slate-500 mb-1">
          Structure de Kripke (cliquez un état) — vert = dans Sat(φ)
        </div>
        <svg viewBox="0 0 380 190" class="w-full h-44">
          <defs>
            <marker id="arr" markerWidth="7" markerHeight="7" refX="6" refY="3.5" orient="auto">
              <polygon points="0 0, 7 3.5, 0 7" fill="#475569" />
            </marker>
          </defs>
          <g v-for="(e, idx) in edges" :key="idx">
            <path
              v-if="e.self"
              :d="`M ${stateMap[e.from].x + 12} ${stateMap[e.from].y - 14} C ${stateMap[e.from].x + 36} ${stateMap[e.from].y - 36}, ${stateMap[e.from].x + 36} ${stateMap[e.from].y + 18}, ${stateMap[e.from].x + 16} ${stateMap[e.from].y + 8}`"
              fill="none"
              stroke="#64748b"
              stroke-width="1.5"
              marker-end="url(#arr)"
            />
            <line
              v-else
              :x1="stateMap[e.from].x"
              :y1="stateMap[e.from].y"
              :x2="stateMap[e.to].x - (stateMap[e.to].x - stateMap[e.from].x) * 0.17"
              :y2="stateMap[e.to].y - (stateMap[e.to].y - stateMap[e.from].y) * 0.17"
              stroke="#475569"
              stroke-width="1.7"
              marker-end="url(#arr)"
            />
          </g>
          <g
            v-for="st in states"
            :key="st.id"
            @click="selectedState = st.id"
            class="cursor-pointer"
          >
            <circle
              :cx="st.x"
              :cy="st.y"
              r="18"
              :fill="satSet.has(st.id) ? '#dcfce7' : '#fee2e2'"
              :stroke="selectedState === st.id ? '#3730a3' : satSet.has(st.id) ? '#15803d' : '#b91c1c'"
              :stroke-width="selectedState === st.id ? 3 : 1.8"
            />
            <text
              :x="st.x"
              :y="st.y + 4"
              text-anchor="middle"
              class="text-xs font-bold fill-slate-800 select-none"
            >
              {{ st.label }}
            </text>
            <text
              :x="st.x"
              :y="st.y + 30"
              text-anchor="middle"
              class="text-[10px] font-mono fill-slate-600 select-none"
            >
              {{ st.props.join(', ') }}
            </text>
          </g>
        </svg>
      </div>

      <!-- Formulas & Verdict -->
      <div class="col-span-6 flex flex-col justify-between gap-2">
        <div class="bg-white rounded-lg border border-slate-200 p-2">
          <div class="text-[11px] font-semibold text-slate-500 mb-1.5">Choisir une formule LTL ou CTL :</div>
          <div class="grid grid-cols-2 gap-1.5">
            <button
              v-for="(meta, fid) in formulaMeta"
              :key="fid"
              @click="selectedFormula = fid"
              :class="selectedFormula === fid ? 'bg-indigo-700 text-white border-indigo-700' : 'bg-slate-50 border-slate-300 text-slate-800 hover:bg-slate-100'"
              class="px-2 py-1 rounded border text-left font-mono text-[11px] cursor-pointer flex items-center justify-between"
            >
              <span>
                <span class="font-bold opacity-75 mr-1">[{{ meta.family }}]</span>{{ meta.label }}
              </span>
            </button>
          </div>
        </div>

        <div
          class="rounded-lg border p-2.5"
          :class="holds ? 'bg-emerald-50 border-emerald-300 text-emerald-900' : 'bg-red-50 border-red-300 text-red-900'"
        >
          <div class="flex items-center justify-between font-bold text-xs mb-1">
            <span>
              K, {{ stateMap[selectedState].label }} {{ holds ? '⊨' : '⊭' }} {{ formulaMeta[selectedFormula].label }}
            </span>
            <span>{{ holds ? '✅ SATISFAITE' : '❌ VIOLÉE' }}</span>
          </div>
          <div class="text-[11px] opacity-90 mb-1">{{ formulaMeta[selectedFormula].desc }}</div>
          <div class="text-[11px] font-mono bg-white/80 rounded p-1.5 border border-black/10 text-slate-800">
            {{ traceExplanation }}
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
