<template>
  <a class="card" :class="{ 'card--image': item.image }" :href="item.permalink" target="_blank">
    <img
      v-if="item.image"
      class="card__image"
      :src="item.image"
      :alt="item.title"
      width="500"
      height="375"
      loading="lazy"
    />

    <h2 v-if="highlight" class="card__title" v-html="highlightText(item.title)"></h2>
    <h2 v-else class="card__title">{{ item.title }}</h2>

    <div class="card__metadatas">
      <div class="card__metadata">
        <PhCoffeeBean />
        <span>{{ item.source_title }} - {{ item.feed_title }}</span>
      </div>

      <div class="card__metadata" v-if="item.published_date">
        <PhClock />
        <span>{{ frenchDate(item.published_date) }} à {{ frenchTime(item.published_date) }}</span>
      </div>
    </div>

    <p
      v-if="highlight"
      class="card__description"
      v-html="highlightText(item.description ?? '')"
    ></p>
    <p v-else class="card__description">{{ item.description }}</p>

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
  highlight: {
    type: String,
    default: '',
  },
})

function escapeHtml(text: string): string {
  return text
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
}

function highlightText(text: string): string {
  if (!props.highlight || !text) return escapeHtml(text)
  const escaped = escapeHtml(text)
  const words = props.highlight
    .trim()
    .split(/\s+/)
    .filter((w) => w.length >= 2)
    .map((w) => w.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'))
  if (words.length === 0) return escaped
  const regex = new RegExp(`(${words.join('|')})`, 'gi')
  return escaped.replace(regex, '<mark>$1</mark>')
}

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
