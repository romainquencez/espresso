<template>
  <section class="container section">
    <nav v-if="categories.length > 0" class="categories" aria-label="Catégories">
      <button
        class="button categories__button"
        :class="{ 'button--ghost': selectedCategory !== null }"
        type="button"
        :aria-pressed="selectedCategory === null"
        @click="selectCategory(null)"
      >
        Tout
      </button>
      <button
        v-for="category in categories"
        :key="category.id"
        class="button categories__button"
        :class="{ 'button--ghost': selectedCategory?.id !== category.id }"
        type="button"
        :aria-pressed="selectedCategory?.id === category.id"
        @click="selectCategory(category)"
      >
        {{ category.title }}
      </button>
    </nav>

    <header class="section__header">
      <div class="section__heading">
        <span class="eyebrow">{{ selectedCategory?.title ?? 'Toutes les sources' }}</span>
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
import type { Category } from '@/interfaces/Category.ts'

const categories: Ref<Category[]> = ref([])
const selectedCategory: Ref<Category | null> = ref(null)
// Identifiant de la dernière requête lancée : une réponse arrivée après un
// changement de catégorie est ignorée pour ne pas mélanger deux fils.
let requestId = 0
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
  const currentRequest = ++requestId
  loading.value = true
  error.value = false
  const params: Record<string, string> = {}
  if (cursor) params.cursor = cursor
  if (selectedCategory.value) params.category = selectedCategory.value.id
  try {
    const response = await axios.get('timeline', { params })
    if (currentRequest !== requestId) return
    items.value.push(...(response.data.items || []))
    nextCursor.value = response.data.next_cursor
  } catch {
    if (currentRequest !== requestId) return
    error.value = true
    nextCursor.value = null
  } finally {
    if (currentRequest === requestId) {
      loading.value = false
      initialLoading.value = false
    }
  }
  await nextTick()
}

function selectCategory(category: Category | null) {
  if (selectedCategory.value?.id === category?.id) return
  selectedCategory.value = category
  refresh()
}

function refresh() {
  items.value = []
  nextCursor.value = null
  initialLoading.value = true
  getTimeline()
}

async function getCategories() {
  try {
    const response = await axios.get('categories')
    categories.value = response.data || []
  } catch {
    // Les catégories sont secondaires : en cas d'échec, on n'affiche simplement pas la barre.
    categories.value = []
  }
}

onMounted(() => {
  getCategories()
  getTimeline()
})
</script>

<style scoped>
/* Rangée de catégories défilable horizontalement, de bord à bord sur mobile */
.categories {
  display: flex;
  gap: 0.5rem;
  overflow-x: auto;
  margin-inline: calc(-1 * max(var(--gutter), var(--safe-left)))
    calc(-1 * max(var(--gutter), var(--safe-right)));
  padding: 0.25rem max(var(--gutter), var(--safe-right)) 0.25rem
    max(var(--gutter), var(--safe-left));
  scroll-padding-inline: max(var(--gutter), var(--safe-left));
  scrollbar-width: none;
}

.categories::-webkit-scrollbar {
  display: none;
}

.categories__button {
  flex-shrink: 0;
  height: 2.25rem;
}
</style>
