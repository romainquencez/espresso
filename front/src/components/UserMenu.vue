<template>
  <MenuRoot :positioning="{ placement: 'bottom-end' }">
    <MenuTrigger aria-label="Menu utilisateur">
      <img
        v-if="authStore.isAuthenticated && authStore.user?.picture"
        :src="authStore.user.picture"
        :alt="authStore.user.name ?? 'Utilisateur'"
        class="user-menu__avatar"
        referrerpolicy="no-referrer"
      />
      <PhUserCircle v-else class="user-menu__icon" />
    </MenuTrigger>

    <MenuPositioner>
      <MenuContent>
        <template v-if="authStore.isAuthenticated">
          <div class="user-menu__info">
            <img
              v-if="authStore.user?.picture"
              :src="authStore.user.picture"
              :alt="authStore.user.name ?? 'Utilisateur'"
              class="user-menu__avatar user-menu__avatar--large"
              referrerpolicy="no-referrer"
            />
            <div class="user-menu__identity">
              <div class="user-menu__name">{{ authStore.user?.name }}</div>
              <div class="user-menu__email">{{ authStore.user?.email }}</div>
            </div>
          </div>
          <MenuItem value="logout" @select="handleLogout">
            <PhSignOut />
            Se déconnecter
          </MenuItem>
        </template>
        <template v-else>
          <MenuItem value="login" @select="authStore.loginWithGoogle()">
            <PhGoogleLogo />
            Se connecter avec Google
          </MenuItem>
        </template>
      </MenuContent>
    </MenuPositioner>
  </MenuRoot>
</template>

<script setup lang="ts">
import { PhUserCircle, PhSignOut, PhGoogleLogo } from '@phosphor-icons/vue'
import { MenuRoot, MenuTrigger, MenuPositioner, MenuContent, MenuItem } from '@ark-ui/vue/menu'
import { useAuthStore } from '@/stores/auth'

const authStore = useAuthStore()

async function handleLogout() {
  await authStore.logout()
}
</script>
