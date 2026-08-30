<template>
  <section class="container section">
    <header class="section__header">
      <div class="section__heading">
        <span class="eyebrow">{{ countLabel }}</span>
        <h1 class="page-title">Annuaire</h1>
      </div>
    </header>

    <SkeletonList v-if="loading" :rows="8" />

    <StateMessage
      v-else-if="error"
      title="Annuaire indisponible"
      text="Le serveur n'a pas répondu. Réessayez dans un instant."
      danger
    >
      <template #icon><PhCloudWarning /></template>
      <button class="button" type="button" @click="getSources">
        <PhArrowClockwise class="button__icon" />
        <span>Réessayer</span>
      </button>
    </StateMessage>

    <StateMessage
      v-else-if="sources.length === 0"
      title="Aucune source"
      text="Aucun média n'est encore suivi par cette instance."
    >
      <template #icon><PhPackage /></template>
    </StateMessage>

    <template v-else>
      <div v-for="group in groups" :key="group.letter" class="list-group">
        <p class="list-group__label">{{ group.letter }}</p>
        <div class="list">
          <RouterLink
            v-for="source in group.sources"
            :key="source.id"
            :to="{ name: 'source', params: { id: source.id } }"
            class="list__item"
          >
            <span class="monogram" :style="{ '--hue': hue(source.title) }" aria-hidden="true">
              {{ initial(source.title) }}
            </span>
            <span class="list__body">
              <span class="list__title">{{ source.title }}</span>
              <span v-if="source.description" class="list__subtitle">{{ source.description }}</span>
            </span>
            <PhCaretRight class="list__caret" aria-hidden="true" />
          </RouterLink>
        </div>
      </div>
    </template>
  </section>
</template>

<script setup lang="ts">
import { computed, onMounted, type Ref, ref } from 'vue'
import { RouterLink } from 'vue-router'
import { PhArrowClockwise, PhCaretRight, PhCloudWarning, PhPackage } from '@phosphor-icons/vue'
import SkeletonList from '@/components/SkeletonList.vue'
import StateMessage from '@/components/StateMessage.vue'
import axios from '@/mixins/axios.ts'
import getHue, { getInitial } from '@/mixins/getHue.ts'
import type { Source } from '@/interfaces/Source.ts'

const sources: Ref<Source[]> = ref([])
const loading = ref(true)
const error = ref(false)

const collator = new Intl.Collator('fr', { sensitivity: 'base', numeric: true })

/** Regroupement par initiale, comme un carnet d'adresses. */
const groups = computed(() => {
  const buckets = new Map<string, Source[]>()
  const sorted = [...sources.value].sort((a, b) => collator.compare(a.title ?? '', b.title ?? ''))

  for (const source of sorted) {
    const letter = getInitial(source.title)
    const bucket = buckets.get(letter)
    if (bucket) bucket.push(source)
    else buckets.set(letter, [source])
  }

  return [...buckets.entries()].map(([letter, list]) => ({ letter, sources: list }))
})

const countLabel = computed(() => {
  const count = sources.value.length
  if (count === 0) return 'Médias suivis'
  return `${count} ${count > 1 ? 'sources' : 'source'}`
})

const hue = (title: string | null) => getHue(title)
const initial = (title: string | null) => getInitial(title)

async function getSources() {
  loading.value = true
  error.value = false
  try {
    const response = await axios.get('sources')
    sources.value = response.data || []
  } catch {
    error.value = true
  } finally {
    loading.value = false
  }
}

onMounted(getSources)
</script>
