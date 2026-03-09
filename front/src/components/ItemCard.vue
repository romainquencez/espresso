<template>
  <a
    class="card"
    :class="{ 'card--enclosure': enclosures.length > 0 }"
    :href="permalink"
    target="_blank"
  >
    <img
      v-if="enclosures.length > 0"
      class="card__image"
      :src="enclosures[0].link"
      :alt="enclosures[0].description"
      :width="enclosures[0].width"
      :height="enclosures[0].height"
      loading="lazy"
    />

    <h2 class="card__title">{{ title }}</h2>

    <div class="card__metadatas">
      <div class="card__metadata">
        <PhCoffeeBean />
        <span>{{ feedTitle }}</span>
      </div>

      <div class="card__metadata" v-if="publishedDate">
        <PhClock />
        <span>{{ frenchDate(publishedDate) }} à {{ frenchTime(publishedDate) }}</span>
      </div>
    </div>

    <p class="card__description">{{ description }}</p>

    <!--    <footer class="card-footer">-->
    <!--      <a :href="permalink" class="card-footer-item" target="_blank">Lire</a>-->
    <!--      <a :href="`https://archive.is/${permalink}`" class="card-footer-item" target="_blank"-->
    <!--        >archive.is</a-->
    <!--      >-->
    <!--      <button class="card-footer-item" @click="share">Partager</button>-->
    <!--    </footer>-->
  </a>
</template>

<script setup lang="ts">
import { PhClock, PhCoffeeBean } from '@phosphor-icons/vue'
import frenchDate from '@/mixins/getFrenchDate.ts'
import frenchTime from '@/mixins/getFrenchTime.ts'

defineProps({
  title: {
    type: String,
    required: true,
  },
  permalink: {
    type: String,
    required: true,
  },
  description: {
    type: String,
    default: '',
  },
  feedTitle: {
    type: String,
    required: true,
  },
  publishedDate: {
    type: String,
    default: '',
  },
  enclosures: {
    type: Array,
    default: () => [],
  },
})

// async function share() {
//   await navigator.share({
//     url: props.permalink,
//     title: props.title,
//     text: props.content,
//   })
// }
</script>
