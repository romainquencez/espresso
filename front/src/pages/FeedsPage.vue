<template>
  <section class="section section--annuaire">
    <h2 class="h2">Annuaire</h2>
    <div class="list">
      <RouterLink
        v-for="source in sources"
        :key="source.id"
        :to="{ name: 'source', params: { id: source.id } }"
        class="list__item"
      >
        <div class="item__title">{{ source.title }}</div>
        <PhCaretRight class="item__caret" />
      </RouterLink>
    </div>
  </section>
</template>

<script setup lang="ts">
import { onMounted, type Ref, ref } from 'vue'
import { RouterLink } from 'vue-router'
import axios from '@/mixins/axios.ts'
import { PhCaretRight } from '@phosphor-icons/vue'
import type { Source } from '@/interfaces/Source.ts'

const sources: Ref<Source[]> = ref([])
const loading = ref(false)

async function getSources() {
  loading.value = true
  const response = await axios.get('sources')
  sources.value.push(...(response.data || []))
  loading.value = false
}

onMounted(async () => {
  await getSources()
})
</script>
