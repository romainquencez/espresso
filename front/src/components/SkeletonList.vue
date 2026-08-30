<template>
  <div class="list" role="presentation" aria-hidden="true">
    <div v-for="n in rows" :key="n" class="skeleton-row">
      <div class="skeleton" :style="rowStyle(n)"></div>
    </div>
  </div>
</template>

<script setup lang="ts">
withDefaults(defineProps<{ rows?: number }>(), { rows: 6 })

/* Largeurs alternées : une liste de squelettes strictement régulière
   se lit comme un bug d'affichage plutôt que comme un chargement. */
const widths = ['62%', '48%', '71%', '55%', '66%', '43%']

function rowStyle(n: number) {
  return { height: '0.875rem', borderRadius: '999px', width: widths[(n - 1) % widths.length] }
}
</script>
