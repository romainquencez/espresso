<template>
  <div class="section">
    <div class="cards">
      <button class="button" type="button" :disabled="loading" @click="refresh">
        <PhArrowClockwise class="button__icon" />
        <span>Rafraîchir</span>
      </button>
      <ItemCard v-for="item in items" :key="item.id" :item />
      <div v-if="nextCursor" ref="sentinel" class="sentinel">
        <span v-if="loading" class="loading-hint">Chargement…</span>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import ItemCard from '@/components/ItemCard.vue'
import { onMounted, onUnmounted, watch, nextTick, type Ref, ref } from 'vue'
import axios from '@/mixins/axios.ts'
import type { TimelineItem } from '@/interfaces/TimelineItem.ts'
import { PhArrowClockwise } from '@phosphor-icons/vue'

const items: Ref<TimelineItem[]> = ref([])
const loading = ref(false)
const nextCursor: Ref<string | null> = ref(null)
const sentinel: Ref<HTMLElement | null> = ref(null)

const observer = new IntersectionObserver((entries) => {
  if (entries[0].isIntersecting && nextCursor.value && !loading.value) {
    getTimeline(nextCursor.value)
  }
})

watch(sentinel, (el, oldEl) => {
  if (oldEl) observer.unobserve(oldEl)
  if (el) observer.observe(el)
})

onUnmounted(() => observer.disconnect())

async function getTimeline(cursor?: string | null) {
  loading.value = true
  const params: Record<string, string> = {}
  if (cursor) params.cursor = cursor
  const response = await axios.get('timeline', { params })
  items.value.push(...(response.data.items || []))
  nextCursor.value = response.data.next_cursor
  loading.value = false
  await nextTick()
}

function refresh() {
  items.value = []
  nextCursor.value = null
  getTimeline()
}

onMounted(() => {
  getTimeline()
})
</script>

<style scoped>
.sentinel {
  min-height: 1px;
}

.loading-hint {
  display: block;
  text-align: center;
  opacity: 0.5;
  font-size: 0.875rem;
}
</style>
