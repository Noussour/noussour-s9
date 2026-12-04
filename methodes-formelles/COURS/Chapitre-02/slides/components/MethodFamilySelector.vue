<script setup lang="ts">
import { ref, computed } from 'vue'

type Scenario = {
  id: string
  label: string
  systemNature: string
  propertyGoal: string
  model: string
  propertyLang: string
  technique: string
  exampleFormula: string
  pitfall: string
  accent: string
}

const scenarios: Scenario[] = [
  {
    id: 'traffic',
    label: 'Feu de circulation',
    systemNature: 'Système de contrôle à états finis',
    propertyGoal: 'Sûreté : jamais deux feux verts simultanés',
    model: 'Automate / Système de transitions (STS)',
    propertyLang: 'Logique temporelle (LTL / CTL)',
    technique: 'Model checking automatique',
    exampleFormula: 'AG !(A_vert && B_vert)',
    pitfall: 'Attention à ne pas sur-abstraire les délais matériels ou capteurs.',
    accent: 'blue',
  },
  {
    id: 'client-server',
    label: 'Protocole Client-Serveur',
    systemNature: 'Système distribué communicant',
    propertyGoal: 'Absence d’interblocage (deadlock) et réponse reçue',
    model: 'Automates communicants / Algèbres de processus',
    propertyLang: 'Équivalence comportementale / CTL',
    technique: 'Analyse d’interactions & model checking',
    exampleFormula: 'AG (requête -> AF réponse)',
    pitfall: 'L’entrelacement de nombreux composants peut provoquer une explosion d’états.',
    accent: 'indigo',
  },
  {
    id: 'petri-ticket',
    label: 'Ressources & Billets',
    systemNature: 'Système concurrent à partage de ressources',
    propertyGoal: 'Un billet libre n’est attribué qu’à un seul client',
    model: 'Réseau de Petri (places, transitions, jetons)',
    propertyLang: 'Invariant de marquage / Conservation de jetons',
    technique: 'Analyse de marquage & graphe de couverture',
    exampleFormula: 'M(Billet_libre) + M(Billet_réservé) = 1',
    pitfall: 'Vérifier que les transitions de libération sont bien atteignables (vivacité).',
    accent: 'emerald',
  },
  {
    id: 'hoare-seq',
    label: 'Programme séquentiel',
    systemNature: 'Algorithme impératif séquentiel',
    propertyGoal: 'Correction fonctionnelle entrée → sortie',
    model: 'Code impératif annoté',
    propertyLang: 'Triplet de Hoare {P} C {Q}',
    technique: 'Vérification déductive / Preuve d’invariants',
    exampleFormula: '{x = 5} x := x + 1 {x = 6}',
    pitfall: 'Insuffisante seule pour la concurrence et les propriétés temporelles.',
    accent: 'amber',
  },
  {
    id: 'z-bank',
    label: 'Compte bancaire (Z)',
    systemNature: 'Système centré données & règles métier',
    propertyGoal: 'Invariant structurel : solde toujours non négatif',
    model: 'Langage Z / Types abstraits de données',
    propertyLang: 'Théorie des ensembles & logique des prédicats',
    technique: 'Preuve de cohérence et d’obligations de preuve',
    exampleFormula: 'INVARIANT solde ∈ ℕ ∧ solde >= 0',
    pitfall: 'Exige une maîtrise des notations ensemblistes et des obligations de preuve.',
    accent: 'purple',
  },
  {
    id: 'markov-qos',
    label: 'Fiabilité & Délais',
    systemNature: 'Système stochastique / performance',
    propertyGoal: 'Probabilité de traiter une requête en moins de T ms',
    model: 'Chaîne de Markov',
    propertyLang: 'Logique temporelle probabiliste (PCTL)',
    technique: 'Model checking probabiliste',
    exampleFormula: 'P>=0.99 [ F<=T réponse_reçue ]',
    pitfall: 'Les résultats dépendent fortement de la précision des probabilités mesurées.',
    accent: 'rose',
  },
]

const selectedId = ref<string>('traffic')
const active = computed(() => scenarios.find((s) => s.id === selectedId.value) ?? scenarios[0])

const badgeClasses = computed(() => {
  const map: Record<string, string> = {
    blue: 'bg-blue-50 border-blue-300 text-blue-900',
    indigo: 'bg-indigo-50 border-indigo-300 text-indigo-900',
    emerald: 'bg-emerald-50 border-emerald-300 text-emerald-900',
    amber: 'bg-amber-50 border-amber-300 text-amber-900',
    purple: 'bg-purple-50 border-purple-300 text-purple-900',
    rose: 'bg-rose-50 border-rose-300 text-rose-900',
  }
  return map[active.value.accent] || map.blue
})
</script>

<template>
  <div class="p-3.5 rounded-xl border border-slate-300 bg-slate-50 text-slate-800 text-xs shadow-sm">
    <div class="flex flex-wrap gap-1.5 mb-3">
      <button
        v-for="s in scenarios"
        :key="s.id"
        @click="selectedId = s.id"
        :class="
          selectedId === s.id
            ? 'bg-slate-900 text-white border-slate-900'
            : 'bg-white text-slate-700 border-slate-300 hover:bg-slate-100'
        "
        class="px-2.5 py-1 rounded-md border font-semibold cursor-pointer transition-colors"
      >
        {{ s.label }}
      </button>
    </div>

    <div class="grid grid-cols-2 gap-2.5">
      <div class="p-2.5 rounded-lg bg-white border border-slate-200">
        <div class="text-[11px] uppercase tracking-wide text-slate-500 font-bold mb-1">
          Étapes 1 & 2 · Partir du problème
        </div>
        <div class="mb-1.5">
          <span class="font-semibold text-slate-700">Nature :</span> {{ active.systemNature }}
        </div>
        <div>
          <span class="font-semibold text-slate-700">Propriété :</span> {{ active.propertyGoal }}
        </div>
      </div>

      <div :class="badgeClasses" class="p-2.5 rounded-lg border">
        <div class="text-[11px] uppercase tracking-wide font-bold opacity-80 mb-1">
          Étapes 3 & 4 · Choix formel adapté
        </div>
        <div class="mb-1">
          <span class="font-semibold">Modèle :</span> {{ active.model }}
        </div>
        <div class="mb-1">
          <span class="font-semibold">Langage :</span> {{ active.propertyLang }}
        </div>
        <div>
          <span class="font-semibold">Vérification :</span> {{ active.technique }}
        </div>
      </div>
    </div>

    <div class="mt-2.5 grid grid-cols-2 gap-2.5 items-stretch">
      <div class="p-2.5 rounded-lg bg-slate-900 text-emerald-400 font-mono flex items-center justify-between">
        <span class="text-slate-400 text-[11px] mr-2">Expression :</span>
        <span class="font-semibold">{{ active.exampleFormula }}</span>
      </div>
      <div class="p-2.5 rounded-lg bg-amber-50 border border-amber-300 text-slate-800">
        <span class="font-bold text-amber-800">Vigilance :</span> {{ active.pitfall }}
      </div>
    </div>
  </div>
</template>
