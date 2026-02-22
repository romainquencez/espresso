<script setup lang="ts">

</script>

<template>
  <b-navbar centered>
    <template #brand>
      <b-navbar-item
        class="has-no-vertical-padding has-text-primary"
        tag="router-link"
        :to="{ name: 'accueil' }"
      >
        <b-icon
          icon="mug-hot"
          size="is-medium"
        />
        <span class="is-family-hunters is-size-2">
            Espresso
          </span>
      </b-navbar-item>
      <b-navbar-item
        :active="$route.name == 'about'"
        tag="router-link"
        :to="{ name: 'accueil' }"
      >
        About
      </b-navbar-item>
    </template>
  </b-navbar>
  <router-view />
  <footer class="footer">
    <div class="content has-text-centered">
      <p>
        <strong>Espresso</strong> v{{ version }}
      </p>
    </div>
  </footer>
</template>

<style scoped>

</style>
