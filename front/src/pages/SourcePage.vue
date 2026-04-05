<template>
  <section class="section">
    <template v-if="source">
      <RouterLink :to="{ name: 'annuaire' }" custom v-slot="{ navigate }">
        <button class="button" @click="navigate">
          <PhCaretLeft class="button__icon" />
          <span>Retour</span>
        </button>
      </RouterLink>

      <div class="list">
        <div class="list__item">
          <h2 class="h2">{{ source.title }}</h2>
        </div>
        <div v-if="source.description" class="list__item">
          {{ source.description }}
        </div>
        <a v-if="source.url" :href="source.url" target="_blank" rel="noopener" class="list__item">
          <PhLink class="list__icon" />
          <span>{{ source.url }}</span>
        </a>
      </div>

      <div class="list">
        <RouterLink
          v-for="feed in source.feeds"
          :key="feed.id"
          :to="{ name: 'feed', params: { id: source.id, feedId: feed.id } }"
          class="list__item"
        >
          <PhCoffeeBean />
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
import { PhCaretLeft, PhCaretRight, PhCoffeeBean, PhLink } from '@phosphor-icons/vue'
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
