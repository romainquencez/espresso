<template>
  <div class="section">
    <div class="cards">
      <div class="search-field">
        <PhMagnifyingGlass class="search-field__icon" />
        <input
          v-model="query"
          type="search"
          class="search-field__input"
          placeholder="Rechercher un article…"
          autofocus
        />
      </div>

      <p v-if="query.length > 0 && query.length < 3" class="search-hint">
        Saisissez au moins 3 caractères
      </p>

      <p v-if="!loading && searched && items.length === 0" class="search-hint">
        Aucun résultat
      </p>

      <ItemCard
        v-for="item in items"
        :key="item.id"
        :item
        :highlight="query"
      />

      <div v-if="nextCursor" ref="sentinel" class="sentinel">
        <span v-if="loading" class="search-hint">Chargement…</span>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import ItemCard from '@/components/ItemCard.vue'
import { ref, watch, nextTick, onUnmounted, type Ref } from 'vue'
import axios from '@/mixins/axios.ts'
import type { TimelineItem } from '@/interfaces/TimelineItem.ts'
import { PhMagnifyingGlass } from '@phosphor-icons/vue'

const query = ref('')
const items: Ref<TimelineItem[]> = ref([])
const loading = ref(false)
const searched = ref(false)
const nextCursor: Ref<string | null> = ref(null)
const sentinel: Ref<HTMLElement | null> = ref(null)

let debounceTimer: ReturnType<typeof setTimeout>

const observer = new IntersectionObserver((entries) => {
  if (entries[0].isIntersecting && nextCursor.value && !loading.value) {
    search(nextCursor.value)
  }
})

watch(sentinel, (el, oldEl) => {
  if (oldEl) observer.unobserve(oldEl)
  if (el) observer.observe(el)
})

onUnmounted(() => observer.disconnect())

watch(query, (value) => {
  clearTimeout(debounceTimer)
  if (value.length < 3) {
    items.value = []
    nextCursor.value = null
    searched.value = false
    return
  }
  debounceTimer = setTimeout(() => {
    items.value = []
    nextCursor.value = null
    search()
  }, 300)
})

async function search(cursor?: string | null) {
  loading.value = true
  const params: Record<string, string> = { q: query.value }
  if (cursor) params.cursor = cursor
  const response = await axios.get('search', { params })
  items.value.push(...(response.data.items || []))
  nextCursor.value = response.data.next_cursor
  searched.value = true
  loading.value = false
  await nextTick()
}
</script>

<style scoped>
.search-field {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 0.75rem 1rem;
  background: var(--card-bg-color);
  border-radius: 1.5rem;
}

.search-field__icon {
  flex-shrink: 0;
  font-size: 1.25rem;
  opacity: 0.5;
}

.search-field__input {
  flex: 1;
  border: none;
  background: none;
  font-size: 1rem;
  color: var(--text-color);
  outline: none;
}

.search-field__input::placeholder {
  color: var(--text-color);
  opacity: 0.4;
}

.search-hint {
  text-align: center;
  opacity: 0.5;
  font-size: 0.875rem;
}

.sentinel {
  min-height: 1px;
}
</style>
