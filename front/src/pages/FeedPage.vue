<template>
  <section class="section">
    <template v-if="feed">
      <RouterLink :to="{ name: 'source', params: { id: feed.source_id } }" class="back-link">
        <PhCaretLeft class="back-link__icon" />
        <span>Retour</span>
      </RouterLink>

      <h2 class="feed-title">{{ feed.feed_title }}</h2>

      <div class="cards">
        <ItemCard
          v-for="item in feed.items"
          :key="item.id"
          :item
        />
      </div>
    </template>
  </section>
</template>

<script setup lang="ts">
import { onMounted, type Ref, ref } from 'vue'
import { useRoute } from 'vue-router'
import axios from '@/mixins/axios.ts'
import ItemCard from '@/components/ItemCard.vue'
import { PhCaretLeft } from '@phosphor-icons/vue'
import type { TimelineItem } from '@/interfaces/TimelineItem.ts'

interface FeedItemsResponse {
  feed_title: string | null
  source_id: string
  items: TimelineItem[]
}

const route = useRoute()
const feed: Ref<FeedItemsResponse | null> = ref(null)

onMounted(async () => {
  const response = await axios.get(`feeds/${route.params.feedId}/items`)
  feed.value = response.data
})
</script>

<style scoped>
.back-link {
  display: inline-flex;
  align-items: center;
  gap: 0.25rem;
  color: var(--link-color);
  text-decoration: none;
  margin-bottom: 1rem;
  font-size: 0.9375rem;
}
.feed-title {
  font-size: 1.35rem;
  font-weight: 800;
  margin-bottom: 1rem;
}
</style>
