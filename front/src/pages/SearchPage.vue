<template>
  <section class="container section">
    <div class="search-sticky">
      <div class="search-field">
        <PhMagnifyingGlass class="search-field__icon" aria-hidden="true" />
        <input
          v-model="query"
          type="search"
          class="search-field__input"
          placeholder="Rechercher un article…"
          aria-label="Rechercher un article"
          enterkeyhint="search"
          autocomplete="off"
          autocapitalize="off"
          spellcheck="false"
        />
        <button
          v-if="query.length > 0"
          class="search-field__clear"
          type="button"
          aria-label="Effacer la recherche"
          @click="clear"
        >
          <PhX />
        </button>
      </div>
    </div>

    <p v-if="query.length > 0 && query.length < 3" class="hint">Saisissez au moins 3 caractères</p>

    <div v-else-if="initialLoading" class="cards">
      <SkeletonCard v-for="n in 3" :key="n" :media="n === 1" />
    </div>

    <StateMessage
      v-else-if="error"
      title="La recherche a échoué"
      text="Le serveur n'a pas répondu. Réessayez dans un instant."
      danger
    >
      <template #icon><PhCloudWarning /></template>
    </StateMessage>

    <StateMessage
      v-else-if="searched && items.length === 0"
      title="Aucun résultat"
      :text="`Rien ne correspond à « ${query} ». Essayez avec d'autres mots-clés.`"
    >
      <template #icon><PhMagnifyingGlass /></template>
    </StateMessage>

    <StateMessage
      v-else-if="!searched && query.length === 0"
      title="Chercher dans les archives"
      text="Titres et chapôs de tous les articles collectés, recherche plein texte en français."
    >
      <template #icon><PhMagnifyingGlass /></template>
    </StateMessage>

    <div v-if="items.length > 0" class="cards">
      <ItemCard v-for="item in items" :key="item.id" :item="item" :highlight="query" />
    </div>

    <div v-if="nextCursor" ref="sentinel" class="sentinel">
      <template v-if="loading">
        <span class="spinner" aria-hidden="true"></span>
        <span>Chargement…</span>
      </template>
    </div>
  </section>
</template>

<script setup lang="ts">
import { ref, watch, nextTick, onUnmounted, type Ref } from 'vue'
import { PhCloudWarning, PhMagnifyingGlass, PhX } from '@phosphor-icons/vue'
import ItemCard from '@/components/ItemCard.vue'
import SkeletonCard from '@/components/SkeletonCard.vue'
import StateMessage from '@/components/StateMessage.vue'
import axios from '@/mixins/axios.ts'
import type { TimelineItem } from '@/interfaces/TimelineItem.ts'

const query = ref('')
const items: Ref<TimelineItem[]> = ref([])
const loading = ref(false)
const initialLoading = ref(false)
const error = ref(false)
const searched = ref(false)
const nextCursor: Ref<string | null> = ref(null)
const sentinel: Ref<HTMLElement | null> = ref(null)

let debounceTimer: ReturnType<typeof setTimeout>

const observer = new IntersectionObserver(
  (entries) => {
    if (entries[0].isIntersecting && nextCursor.value && !loading.value) {
      search(nextCursor.value)
    }
  },
  { rootMargin: '600px 0px' },
)

watch(sentinel, (el, oldEl) => {
  if (oldEl) observer.unobserve(oldEl)
  if (el) observer.observe(el)
})

onUnmounted(() => {
  observer.disconnect()
  clearTimeout(debounceTimer)
})

watch(query, (value) => {
  clearTimeout(debounceTimer)
  if (value.trim().length < 3) {
    items.value = []
    nextCursor.value = null
    searched.value = false
    initialLoading.value = false
    error.value = false
    return
  }
  initialLoading.value = true
  debounceTimer = setTimeout(() => {
    items.value = []
    nextCursor.value = null
    search()
  }, 300)
})

function clear() {
  query.value = ''
}

async function search(cursor?: string | null) {
  loading.value = true
  error.value = false
  const params: Record<string, string> = { q: query.value }
  if (cursor) params.cursor = cursor
  try {
    const response = await axios.get('search', { params })
    items.value.push(...(response.data.items || []))
    nextCursor.value = response.data.next_cursor
    searched.value = true
  } catch {
    error.value = true
    nextCursor.value = null
  } finally {
    loading.value = false
    initialLoading.value = false
  }
  await nextTick()
}
</script>
