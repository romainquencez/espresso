<template>
  <section class="container section">
    <RouterLink :to="backTarget" class="button button--ghost button--back">
      <PhCaretLeft class="button__icon" aria-hidden="true" />
      <span>Source</span>
    </RouterLink>

    <div v-if="loading" class="cards">
      <SkeletonCard v-for="n in 3" :key="n" :media="n === 1" />
    </div>

    <StateMessage
      v-else-if="error || !feed"
      title="Flux introuvable"
      text="Ce flux n'existe pas ou n'est plus collecté."
      danger
    >
      <template #icon><PhCloudWarning /></template>
    </StateMessage>

    <template v-else>
      <header class="section__header">
        <div class="section__heading">
          <span class="eyebrow">Flux</span>
          <h1 class="page-title">{{ feed.feed_title }}</h1>
        </div>
      </header>

      <div v-if="feed.items.length > 0" class="cards">
        <ItemCard
          v-for="(item, index) in feed.items"
          :key="item.id"
          :item="item"
          :featured="index === 0 && Boolean(item.image)"
          hide-feed
        />
      </div>

      <StateMessage v-else title="Aucun article" text="Ce flux n'a encore rien publié.">
        <template #icon><PhCoffee /></template>
      </StateMessage>
    </template>
  </section>
</template>

<script setup lang="ts">
import { computed, onMounted, type Ref, ref } from 'vue'
import { RouterLink, useRoute } from 'vue-router'
import { PhCaretLeft, PhCloudWarning, PhCoffee } from '@phosphor-icons/vue'
import ItemCard from '@/components/ItemCard.vue'
import SkeletonCard from '@/components/SkeletonCard.vue'
import StateMessage from '@/components/StateMessage.vue'
import axios from '@/mixins/axios.ts'
import type { TimelineItem } from '@/interfaces/TimelineItem.ts'

interface FeedItemsResponse {
  feed_title: string | null
  source_id: string
  items: TimelineItem[]
}

const route = useRoute()
const feed: Ref<FeedItemsResponse | null> = ref(null)
const loading = ref(true)
const error = ref(false)

/* On préfère l'identifiant de l'URL : il est disponible avant la réponse
   du serveur, et évite un lien de retour cassé en cas d'erreur. */
const backTarget = computed(() => ({
  name: 'source',
  params: { id: feed.value?.source_id ?? route.params.id },
}))

onMounted(async () => {
  try {
    const response = await axios.get(`feeds/${route.params.feedId}/items`)
    feed.value = response.data
  } catch {
    error.value = true
  } finally {
    loading.value = false
  }
})
</script>
