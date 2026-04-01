<template>
  <a
    class="card"
    :class="{ 'card--enclosure': item.image }"
    :href="item.permalink"
    target="_blank"
  >
    <img
      v-if="item.image"
      class="card__image"
      :src="item.image"
      :alt="item.title"
      width="500"
      height="375"
      loading="lazy"
    />

    <h2 class="card__title">{{ item.title }}</h2>

    <div class="card__metadatas">
      <div class="card__metadata">
        <PhCoffeeBean />
        <span>{{ item.feed_title }}</span>
      </div>

      <div class="card__metadata" v-if="item.published_date">
        <PhClock />
        <span>{{ frenchDate(item.published_date) }} à {{ frenchTime(item.published_date) }}</span>
      </div>
    </div>

    <p class="card__description">{{ item.description }}</p>

    <footer class="card__footer">
      <div class="card-footer__item">
        <PhArchive />
        <a :href="`https://archive.is/${item.permalink}`" class="card-footer-item" target="_blank"
          >archive.is</a
        >
      </div>
      <div class="card-footer__item" @click="share">
        <PhShare />
        <span>Partager</span>
      </div>
    </footer>
  </a>
</template>

<script setup lang="ts">
import { PhArchive, PhClock, PhCoffeeBean, PhShare } from '@phosphor-icons/vue'
import frenchDate from '@/mixins/getFrenchDate.ts'
import frenchTime from '@/mixins/getFrenchTime.ts'
import type { PropType } from 'vue'
import type { TimelineItem } from '@/interfaces/TimelineItem.ts'

const props = defineProps({
  item: {
    type: Object as PropType<TimelineItem>,
    required: true,
  },
})

async function share(event: Event): Promise<void> {
  event.preventDefault()
  try {
    await navigator.share({
      url: props.item.permalink,
      title: props.item.title,
      text: props.item.description,
    })
  } catch {}
}
</script>
