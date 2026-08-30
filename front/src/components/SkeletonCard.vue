<template>
  <div class="skeleton-card" role="presentation" aria-hidden="true">
    <div v-if="media" class="skeleton skeleton-card__media"></div>
    <div class="skeleton-card__body">
      <div class="skeleton skeleton-line skeleton-line--meta"></div>
      <div class="skeleton skeleton-line skeleton-line--title"></div>
      <div class="skeleton skeleton-line skeleton-line--title-2"></div>
      <div class="skeleton skeleton-line skeleton-line--text"></div>
      <div class="skeleton skeleton-line skeleton-line--text-2"></div>
    </div>
  </div>
</template>

<script setup lang="ts">
withDefaults(defineProps<{ media?: boolean }>(), { media: true })
</script>
