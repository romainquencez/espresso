<template>
  <article class="card" :class="{ 'card--media': hasImage, 'card--featured': featured }">
    <figure v-if="hasImage" class="card__media">
      <img
        class="card__image"
        :src="item.image!"
        :alt="item.title"
        width="800"
        height="450"
        loading="lazy"
        decoding="async"
        @error="imageFailed = true"
      />
    </figure>

    <div class="card__body">
      <div class="card__meta">
        <div class="card__source">
          <span class="monogram" :style="{ '--hue': hue }" aria-hidden="true">{{ initial }}</span>
          <span class="card__source-name">{{ item.source_title }}</span>
          <span v-if="showFeedTitle" class="card__feed-name">· {{ item.feed_title }}</span>
        </div>
        <time
          v-if="item.published_date"
          class="card__time"
          :datetime="item.published_date"
          :title="`${frenchDate(item.published_date)} à ${frenchTime(item.published_date)}`"
        >
          {{ relativeTime(item.published_date) }}
        </time>
      </div>

      <h2 class="card__title">
        <a
          class="card__link"
          :href="item.permalink"
          target="_blank"
          rel="noopener noreferrer"
          v-html="renderedTitle"
        ></a>
      </h2>

      <p v-if="item.description" class="card__description" v-html="renderedDescription"></p>
    </div>

    <footer class="card__footer">
      <a
        class="card__action"
        :href="`https://archive.is/${item.permalink}`"
        target="_blank"
        rel="noopener noreferrer"
      >
        <PhArchive />
        <span>archive.is</span>
      </a>
      <button
        class="card__action"
        :class="{ 'card__action--done': copied }"
        type="button"
        @click="share"
      >
        <PhCheck v-if="copied" />
        <PhShareNetwork v-else />
        <span>{{ copied ? 'Lien copié' : 'Partager' }}</span>
      </button>
    </footer>
  </article>
</template>

<script setup lang="ts">
import { computed, onUnmounted, ref } from 'vue'
import { PhArchive, PhCheck, PhShareNetwork } from '@phosphor-icons/vue'
import frenchDate from '@/mixins/getFrenchDate.ts'
import frenchTime from '@/mixins/getFrenchTime.ts'
import relativeTime from '@/mixins/getRelativeTime.ts'
import getHue, { getInitial } from '@/mixins/getHue.ts'
import type { TimelineItem } from '@/interfaces/TimelineItem.ts'

const props = withDefaults(
  defineProps<{
    item: TimelineItem
    /** Termes de recherche à surligner dans le titre et le chapô. */
    highlight?: string
    /** Traitement « une » : image plus haute et titre agrandi. */
    featured?: boolean
    /** Masque le nom du flux quand on est déjà dans sa page. */
    hideFeed?: boolean
  }>(),
  { highlight: '', featured: false, hideFeed: false },
)

const imageFailed = ref(false)
const copied = ref(false)
let copiedTimer: ReturnType<typeof setTimeout>

const hasImage = computed(() => Boolean(props.item.image) && !imageFailed.value)
const hue = computed(() => getHue(props.item.source_title))
const initial = computed(() => getInitial(props.item.source_title))
const showFeedTitle = computed(
  () =>
    !props.hideFeed && props.item.feed_title && props.item.feed_title !== props.item.source_title,
)

const renderedTitle = computed(() => highlightText(props.item.title))
const renderedDescription = computed(() => highlightText(props.item.description ?? ''))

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

onUnmounted(() => clearTimeout(copiedTimer))

function flagCopied(): void {
  copied.value = true
  clearTimeout(copiedTimer)
  copiedTimer = setTimeout(() => (copied.value = false), 2000)
}

async function share(): Promise<void> {
  if (navigator.share) {
    try {
      await navigator.share({
        url: props.item.permalink,
        title: props.item.title,
        text: props.item.description,
      })
      return
    } catch (error) {
      // Annulation volontaire : on n'enchaîne pas sur une copie surprise.
      if (error instanceof DOMException && error.name === 'AbortError') return
    }
  }

  try {
    await navigator.clipboard.writeText(props.item.permalink)
    flagCopied()
  } catch {
    // ni partage natif ni presse-papiers : on ne fait rien de plus
  }
}
</script>
