<template>
  <section class="section">
    <template v-if="feed">
      <RouterLink
        :to="{ name: 'source', params: { id: feed.source_id } }"
        custom
        v-slot="{ navigate }"
      >
        <button class="button" @click="navigate">
          <PhCaretLeft class="button__icon" />
          <span>Retour</span>
        </button>
      </RouterLink>

      <h2 class="feed-title">{{ feed.feed_title }}</h2>

      <div class="cards">
        <ItemCard v-for="item in feed.items" :key="item.id" :item />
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
