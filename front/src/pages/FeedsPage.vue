<template>
  <section class="section section--annuaire">
    <h2 class="h2">Annuaire</h2>
    <div class="list">
      <div v-for="feed in feeds" :key="feed.id" class="list__item">
        <div class="item__title">{{ feed.title }}</div>
        <PhCaretRight class="item__caret" />
      </div>
    </div>
  </section>
</template>

<script setup lang="ts">
import { onMounted, type Ref, ref } from 'vue'
import axios from '@/mixins/axios.ts'
import { PhCaretRight } from '@phosphor-icons/vue'
import type { Feed } from '@/interfaces/Feed.ts'

const feeds: Ref<Feed[]> = ref([])
const loading = ref(false)

async function getFeeds() {
  loading.value = true
  const response = await axios.get('feeds')
  feeds.value.push(...(response.data || []))
  loading.value = false
}

onMounted(async () => {
  await getFeeds()
})
</script>
