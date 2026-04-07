<template>
  <div class="user-menu">
    <button class="user-menu__trigger" @click="toggleMenu" type="button" aria-label="Menu utilisateur">
      <img
        v-if="authStore.isAuthenticated && authStore.user?.picture"
        :src="authStore.user.picture"
        :alt="authStore.user.name ?? 'Utilisateur'"
        class="user-menu__avatar"
        referrerpolicy="no-referrer"
      />
      <PhUserCircle v-else class="user-menu__icon" />
    </button>

    <div v-if="menuOpen" class="user-menu__dropdown">
      <template v-if="authStore.isAuthenticated">
        <div class="user-menu__info">
          <img
            v-if="authStore.user?.picture"
            :src="authStore.user.picture"
            :alt="authStore.user.name ?? 'Utilisateur'"
            class="user-menu__avatar user-menu__avatar--large"
            referrerpolicy="no-referrer"
          />
          <div>
            <div class="user-menu__name">{{ authStore.user?.name }}</div>
            <div class="user-menu__email">{{ authStore.user?.email }}</div>
          </div>
        </div>
        <button class="user-menu__button" @click="handleLogout" type="button">
          <PhSignOut />
          Se déconnecter
        </button>
      </template>
      <template v-else>
        <button class="user-menu__button" @click="authStore.loginWithGoogle()" type="button">
          <PhGoogleLogo />
          Se connecter avec Google
        </button>
      </template>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted } from 'vue'
import { PhUserCircle, PhSignOut, PhGoogleLogo } from '@phosphor-icons/vue'
import { useAuthStore } from '@/stores/auth'

const authStore = useAuthStore()
const menuOpen = ref(false)

function toggleMenu() {
  menuOpen.value = !menuOpen.value
}

async function handleLogout() {
  await authStore.logout()
  menuOpen.value = false
}

function handleClickOutside(event: MouseEvent) {
  const target = event.target as HTMLElement
  if (!target.closest('.user-menu')) {
    menuOpen.value = false
  }
}

onMounted(() => document.addEventListener('click', handleClickOutside))
onUnmounted(() => document.removeEventListener('click', handleClickOutside))
</script>
