import { ref, computed } from 'vue'
import { defineStore } from 'pinia'
import api from '@/mixins/axios'

export interface AuthUser {
  id: string
  email: string
  name: string | null
  picture: string | null
}

export const useAuthStore = defineStore('auth', () => {
  const user = ref<AuthUser | null>(null)
  const loading = ref(true)

  const isAuthenticated = computed(() => user.value !== null)

  async function fetchUser() {
    try {
      const { data } = await api.get<AuthUser>('/auth/me')
      user.value = data
    } catch {
      user.value = null
    } finally {
      loading.value = false
    }
  }

  async function logout() {
    await api.post('/auth/logout')
    user.value = null
  }

  function loginWithGoogle() {
    window.location.href = `${import.meta.env.VITE_API_URL}/auth/google`
  }

  return { user, loading, isAuthenticated, fetchUser, logout, loginWithGoogle }
})
