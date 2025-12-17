import { defineStore } from 'pinia'
import { login, register, getUserInfo } from '@/api/auth'

export const useUserStore = defineStore('user', {
  state: () => ({
    token: localStorage.getItem('token') || '',
    user: JSON.parse(localStorage.getItem('user') || 'null')
  }),
  
  getters: {
    isLoggedIn: (state) => !!state.token && !!state.user,
    isAdmin: (state) => state.user?.role === 'ADMIN',
    isDoctor: (state) => state.user?.role === 'DOCTOR'
  },
  
  actions: {
    async login(username, password) {
      try {
        const res = await login({ username, password })
        this.token = res.token
        this.user = res.user
        localStorage.setItem('token', res.token)
        localStorage.setItem('user', JSON.stringify(res.user))
        return true
      } catch (error) {
        throw error
      }
    },
    
    async register(userData) {
      try {
        await register(userData)
        return true
      } catch (error) {
        throw error
      }
    },
    
    async fetchUserInfo() {
      if (!this.token) return
      try {
        const res = await getUserInfo()
        this.user = res
        localStorage.setItem('user', JSON.stringify(res))
      } catch (error) {
        this.logout()
      }
    },
    
    logout() {
      this.token = ''
      this.user = null
      localStorage.removeItem('token')
      localStorage.removeItem('user')
    }
  }
})

