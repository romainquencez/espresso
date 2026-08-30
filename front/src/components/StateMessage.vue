<template>
  <div class="state" role="status">
    <div v-if="$slots.icon" class="state__icon" :class="{ 'state__icon--danger': danger }">
      <slot name="icon" />
    </div>
    <p class="state__title">{{ title }}</p>
    <p v-if="text" class="state__text">{{ text }}</p>
    <slot />
  </div>
</template>

<script setup lang="ts">
withDefaults(
  defineProps<{
    title: string
    text?: string
    danger?: boolean
  }>(),
  { text: '', danger: false },
)
</script>
