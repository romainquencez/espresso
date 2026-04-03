<template>
  <section class="section section--source">
    <template v-if="source">
      <div class="source-info">
        <h2 class="h2">{{ source.title }}</h2>
        <p v-if="source.description" class="source-info__description">{{ source.description }}</p>
        <a v-if="source.url" :href="source.url" target="_blank" rel="noopener" class="source-info__url">
          {{ source.url }}
        </a>
      </div>

      <h3 class="h3">Flux</h3>
      <div class="list">
        <div v-for="feed in source.feeds" :key="feed.id" class="list__item">
          <div class="item__title">{{ feed.title }}</div>
          <PhCaretRight class="item__caret" />
        </div>
      </div>
    </template>
  </section>
</template>

<script setup lang="ts">
import { onMounted, type Ref, ref } from 'vue'
import { useRoute } from 'vue-router'
import axios from '@/mixins/axios.ts'
import { PhCaretRight } from '@phosphor-icons/vue'
import type { SourceDetail } from '@/interfaces/Source.ts'

const route = useRoute()
const source: Ref<SourceDetail | null> = ref(null)
const loading = ref(false)

async function getSource() {
  loading.value = true
  const response = await axios.get(`sources/${route.params.id}`)
  source.value = response.data
  loading.value = false
}

onMounted(async () => {
  await getSource()
})
</script>

<style scoped>
.source-info {
  margin-bottom: 1.5rem;
}
.source-info__description {
  margin-top: 0.5rem;
  color: var(--text-secondary-color);
}
.source-info__url {
  display: inline-block;
  margin-top: 0.5rem;
  color: var(--link-color);
  word-break: break-all;
}
.h3 {
  font-size: 1.125rem;
  font-weight: 700;
  margin-bottom: 0.75rem;
}
</style>
