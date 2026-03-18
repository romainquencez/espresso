<template>
  <div class="section">
    <div class="cards">
      <button class="button" type="button" :disabled="loading" @click="getTimeline">
        <span>Rafraîchir</span>
      </button>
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
  </div>
</template>

<script setup lang="ts">
import ItemCard from '@/components/ItemCard.vue'
import { onMounted, ref } from 'vue'
import axios from '@/mixins/axios.ts'

const items = ref([])
const loading = ref(false)

async function getTimeline() {
  loading.value = true
  const response = await axios.get('timeline')
  items.value.push(...(response.data || []))
  loading.value = false
}

onMounted(async () => {
  await getTimeline()
})
</script>
