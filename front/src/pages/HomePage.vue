<template>
  <section class="container section">
    <header class="section__header">
      <div class="section__heading">
        <span class="eyebrow">Toutes les sources</span>
        <h1 class="page-title">Le fil</h1>
      </div>
      <button
        class="button button--ghost"
        type="button"
        :disabled="loading"
        aria-label="Rafraîchir le fil"
        @click="refresh"
      >
        <PhArrowClockwise class="button__icon" :class="{ spin: loading }" />
        <span>Rafraîchir</span>
      </button>
    </header>

    <div v-if="initialLoading" class="cards">
      <SkeletonCard v-for="n in 4" :key="n" :media="n === 1 || n === 3" />
    </div>

    <StateMessage
      v-else-if="error"
      title="Impossible de charger le fil"
      text="La connexion au serveur a échoué. Vérifiez votre réseau puis réessayez."
      danger
    >
      <template #icon><PhCloudWarning /></template>
      <button class="button" type="button" @click="refresh">
        <PhArrowClockwise class="button__icon" />
        <span>Réessayer</span>
      </button>
    </StateMessage>

    <StateMessage
      v-else-if="items.length === 0"
      title="Le fil est vide"
      text="Aucun article n'a encore été collecté sur les sources suivies."
    >
      <template #icon><PhCoffee /></template>
    </StateMessage>

    <div v-else class="cards">
      <ItemCard
        v-for="(item, index) in items"
        :key="item.id"
        :item="item"
        :featured="index === 0 && Boolean(item.image)"
      />
    </div>

    <div v-if="nextCursor" ref="sentinel" class="sentinel">
      <template v-if="loading">
        <span class="spinner" aria-hidden="true"></span>
        <span>Chargement…</span>
      </template>
    </div>
    <p v-else-if="items.length > 0 && !error" class="end-of-list">Vous êtes à jour</p>
  </section>
</template>

<script setup lang="ts">
import { onMounted, onUnmounted, watch, nextTick, type Ref, ref } from 'vue'
import { PhArrowClockwise, PhCloudWarning, PhCoffee } from '@phosphor-icons/vue'
import ItemCard from '@/components/ItemCard.vue'
import SkeletonCard from '@/components/SkeletonCard.vue'
import StateMessage from '@/components/StateMessage.vue'
import axios from '@/mixins/axios.ts'
import type { TimelineItem } from '@/interfaces/TimelineItem.ts'

const items: Ref<TimelineItem[]> = ref([])
const loading = ref(false)
const initialLoading = ref(true)
const error = ref(false)
const nextCursor: Ref<string | null> = ref(null)
const sentinel: Ref<HTMLElement | null> = ref(null)

const observer = new IntersectionObserver(
  (entries) => {
    if (entries[0].isIntersecting && nextCursor.value && !loading.value) {
      getTimeline(nextCursor.value)
    }
  },
  // On précharge la page suivante avant que la sentinelle soit visible.
  { rootMargin: '600px 0px' },
)

watch(sentinel, (el, oldEl) => {
  if (oldEl) observer.unobserve(oldEl)
  if (el) observer.observe(el)
})

onUnmounted(() => observer.disconnect())

async function getTimeline(cursor?: string | null) {
  loading.value = true
  error.value = false
  const params: Record<string, string> = {}
  if (cursor) params.cursor = cursor
  try {
    const response = await axios.get('timeline', { params })
    items.value.push(...(response.data.items || []))
    nextCursor.value = response.data.next_cursor
  } catch {
    error.value = true
    nextCursor.value = null
  } finally {
    loading.value = false
    initialLoading.value = false
  }
  await nextTick()
}

function refresh() {
  items.value = []
  nextCursor.value = null
  initialLoading.value = true
  getTimeline()
}

onMounted(() => {
  getTimeline()
})
</script>
