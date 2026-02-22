<template>
  <section>
    <b-navbar fixed-top transparent>
      <template #brand>
        <b-navbar-item
          class="has-no-vertical-padding has-text-primary"
          tag="router-link"
          :to="{ path: '/' }"
        >
          <b-icon icon="mug-hot" pack="fas" size="is-medium" />
          <span class="is-family-hunters is-size-2"> Espresso </span>
        </b-navbar-item>
      </template>

      <template #start>
        <b-navbar-item href="#"> Home </b-navbar-item>
        <b-navbar-item href="#"> Documentation </b-navbar-item>
        <b-navbar-dropdown label="Info">
          <b-navbar-item href="#"> About </b-navbar-item>
          <b-navbar-item href="#"> Contact </b-navbar-item>
        </b-navbar-dropdown>
      </template>

      <template #end>
        <b-navbar-item tag="div">
          <div class="buttons">
            <a class="button is-primary has-text-white">
              <strong>Sign up</strong>
            </a>
            <a class="button is-light"> Log in </a>
          </div>
        </b-navbar-item>
      </template>
    </b-navbar>
  </section>

  <router-view />
</template>

<script setup lang="ts">
import { BIcon, BNavbar, BNavbarDropdown, BNavbarItem } from 'buefy'
</script>
