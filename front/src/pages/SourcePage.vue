<template>
  <section class="container section">
    <RouterLink :to="{ name: 'annuaire' }" class="button button--ghost button--back">
      <PhCaretLeft class="button__icon" aria-hidden="true" />
      <span>Annuaire</span>
    </RouterLink>

    <SkeletonList v-if="loading" :rows="5" />

    <StateMessage
      v-else-if="error || !source"
      title="Source introuvable"
      text="Ce média n'existe pas ou n'est plus suivi."
      danger
    >
      <template #icon><PhCloudWarning /></template>
    </StateMessage>

    <template v-else>
      <header class="source-hero">
        <span class="monogram monogram--lg" :style="{ '--hue': hue }" aria-hidden="true">
          {{ initial }}
        </span>
        <div class="source-hero__text">
          <h1 class="page-title">{{ source.title }}</h1>
          <p v-if="source.description" class="page-subtitle">{{ source.description }}</p>
        </div>
      </header>

      <a
        v-if="source.url"
        class="button button--ghost source-hero__link"
        :href="source.url"
        target="_blank"
        rel="noopener noreferrer"
      >
        <PhGlobe class="button__icon" aria-hidden="true" />
        <span>{{ hostname }}</span>
        <PhArrowUpRight class="button__icon source-hero__link-arrow" aria-hidden="true" />
      </a>

      <div class="list-group">
        <p class="list-group__label">{{ feeds.length }} flux</p>
        <div v-if="feeds.length > 0" class="list">
          <RouterLink
            v-for="feed in feeds"
            :key="feed.id"
            :to="{ name: 'feed', params: { id: source.id, feedId: feed.id } }"
            class="list__item"
          >
            <PhCoffeeBean class="list__icon" aria-hidden="true" />
            <span class="list__body">
              <span class="list__title">{{ feed.title }}</span>
              <span v-if="feed.description" class="list__subtitle">{{ feed.description }}</span>
            </span>
            <PhCaretRight class="list__caret" aria-hidden="true" />
          </RouterLink>
        </div>
        <p v-else class="hint">Aucun flux actif pour cette source.</p>
      </div>
    </template>
  </section>
</template>

<script setup lang="ts">
import { computed, onMounted, type Ref, ref } from 'vue'
import { RouterLink, useRoute } from 'vue-router'
import {
  PhArrowUpRight,
  PhCaretLeft,
  PhCaretRight,
  PhCloudWarning,
  PhCoffeeBean,
  PhGlobe,
} from '@phosphor-icons/vue'
import SkeletonList from '@/components/SkeletonList.vue'
import StateMessage from '@/components/StateMessage.vue'
import axios from '@/mixins/axios.ts'
import getHue, { getInitial } from '@/mixins/getHue.ts'
import type { SourceDetail } from '@/interfaces/Source.ts'

const route = useRoute()
const source: Ref<SourceDetail | null> = ref(null)
const loading = ref(true)
const error = ref(false)

const feeds = computed(() => source.value?.feeds ?? [])
const hue = computed(() => getHue(source.value?.title))
const initial = computed(() => getInitial(source.value?.title))

/** Domaine seul : l'URL complète déborde sur un écran d'iPhone SE. */
const hostname = computed(() => {
  const url = source.value?.url
  if (!url) return ''
  try {
    return new URL(url).hostname.replace(/^www\./, '')
  } catch {
    return url
  }
})

async function getSource() {
  loading.value = true
  error.value = false
  try {
    const response = await axios.get(`sources/${route.params.id}`)
    source.value = response.data
  } catch {
    error.value = true
  } finally {
    loading.value = false
  }
}

onMounted(getSource)
</script>

<style scoped>
.source-hero {
  display: flex;
  align-items: flex-start;
  gap: 0.875rem;
  padding-block: 0.25rem 0.5rem;
}

.source-hero__text {
  display: flex;
  flex-direction: column;
  gap: 0.375rem;
  min-width: 0;
}

.source-hero__link {
  max-width: 100%;
}

.source-hero__link span {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.source-hero__link-arrow {
  width: 0.875rem;
  height: 0.875rem;
  opacity: 0.6;
}
</style>
