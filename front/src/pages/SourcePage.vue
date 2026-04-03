<template>
  <section class="section section--source">
    <template v-if="source">
      <div class="list source-info">
        <div class="list__item source-info__header">
          <h2 class="source-info__title">{{ source.title }}</h2>
        </div>
        <div v-if="source.description" class="list__item">
          <p class="source-info__description">{{ source.description }}</p>
        </div>
        <a v-if="source.url" :href="source.url" target="_blank" rel="noopener" class="list__item source-info__link">
          <PhLink class="source-info__link-icon" />
          <span>{{ source.url }}</span>
        </a>
      </div>

      <h3 class="h3">Flux</h3>
      <div class="list">
        <RouterLink
          v-for="feed in source.feeds"
          :key="feed.id"
          :to="{ name: 'feed', params: { id: source.id, feedId: feed.id } }"
          class="list__item"
        >
          <div class="item__title">{{ feed.title }}</div>
          <PhCaretRight class="item__caret" />
        </RouterLink>
      </div>
    </template>
  </section>
</template>

<script setup lang="ts">
import { onMounted, type Ref, ref } from 'vue'
import { useRoute } from 'vue-router'
import axios from '@/mixins/axios.ts'
import { PhCaretRight, PhLink } from '@phosphor-icons/vue'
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
.source-info__title {
  font-size: 1.35rem;
  font-weight: 800;
}
.source-info__description {
  color: var(--text-secondary-color);
}
.source-info__link {
  color: var(--link-color);
  text-decoration: none;
  word-break: break-all;
}
.source-info__link-icon {
  flex-shrink: 0;
}
.h3 {
  font-size: 1.125rem;
  font-weight: 700;
  margin-bottom: 0.75rem;
}
</style>
