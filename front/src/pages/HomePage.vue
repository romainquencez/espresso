<template>
  <div class="timeline">
    <ItemCard
      v-for="item in items"
      :key="item.id"
      :feed-title="item.feed_title"
      :permalink="item.permalink"
      :title="item.title"
      :description="item.description"
      :enclosures="item.enclosures"
      :published-date="item.published_date"
    />
  </div>
</template>

<script setup lang="ts">
import ItemCard from '@/components/ItemCard.vue'
import { onMounted, ref } from 'vue'
import axios from '@/mixins/axios.ts'

const items = ref([])

async function getTimeline() {
  const response = await axios.get('timeline')
  items.value.push(...(response.data || []))
}

onMounted(async () => {
  await getTimeline()
})
</script>
