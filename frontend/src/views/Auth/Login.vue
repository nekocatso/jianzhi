<template>
  <div class="auth-page">
    <div class="auth-container">
      <div class="auth-card">
        <h2>登录</h2>
        <el-form :model="loginForm" :rules="rules" ref="formRef" @submit.prevent="handleLogin">
          <el-form-item prop="username">
            <el-input v-model="loginForm.username" placeholder="请输入用户名" size="large">
              <template #prefix>
                <el-icon><User /></el-icon>
              </template>
            </el-input>
          </el-form-item>
          
          <el-form-item prop="password">
            <el-input v-model="loginForm.password" type="password" placeholder="请输入密码" size="large" 
                      @keyup.enter="handleLogin">
              <template #prefix>
                <el-icon><Lock /></el-icon>
              </template>
            </el-input>
          </el-form-item>
          
          <el-form-item>
            <el-button type="primary" size="large" :loading="loading" @click="handleLogin" style="width: 100%">
              登录
            </el-button>
          </el-form-item>
        </el-form>
        
        <div class="auth-footer">
          还没有账号？ <router-link to="/register">立即注册</router-link>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useUserStore } from '@/store/user'
import { ElMessage } from 'element-plus'
import { User, Lock } from '@element-plus/icons-vue'

const router = useRouter()
const route = useRoute()
const userStore = useUserStore()

const formRef = ref()
const loading = ref(false)

const loginForm = reactive({
  username: '',
  password: ''
})

const rules = {
  username: [
    { required: true, message: '请输入用户名', trigger: 'blur' }
  ],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' }
  ]
}

const handleLogin = async () => {
  if (!formRef.value) return
  
  await formRef.value.validate(async (valid) => {
    if (!valid) return
    
    loading.value = true
    try {
      await userStore.login(loginForm.username, loginForm.password)
      ElMessage.success('登录成功')
      
      const redirect = route.query.redirect || '/'
      router.push(redirect)
    } catch (error) {
      ElMessage.error(error.message || '登录失败')
    } finally {
      loading.value = false
    }
  })
}
</script>

<style scoped lang="scss">
@import '@/styles/theme.scss';

.auth-page {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #84fab0 0%, #8fd3f4 100%);
  position: relative;
  overflow: hidden;
  
  &::before {
    content: '';
    position: absolute;
    top: -50%;
    left: -50%;
    width: 200%;
    height: 200%;
    background: radial-gradient(circle, rgba(255,255,255,0.1) 1px, transparent 1px);
    background-size: 50px 50px;
    animation: float 20s linear infinite;
  }
  
  @keyframes float {
    0% { transform: translate(0, 0); }
    100% { transform: translate(50px, 50px); }
  }
  
  .auth-container {
    width: 100%;
    max-width: 440px;
    padding: $spacing-lg;
    position: relative;
    z-index: 1;
    animation: fadeIn 0.8s ease;
  }
  
  .auth-card {
    background: rgba(255, 255, 255, 0.98);
    border-radius: $radius-xl;
    padding: $spacing-xxl * 1.5;
    box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
    backdrop-filter: blur(10px);
    border: 2px solid rgba(255, 255, 255, 0.5);
    
    h2 {
      text-align: center;
      margin-bottom: $spacing-xl;
      color: $text-primary;
      font-size: 32px;
      font-weight: 700;
      position: relative;
      
      &::before {
        content: '👋 ';
        font-size: 36px;
        display: block;
        margin-bottom: $spacing-sm;
        animation: bounce 2s ease infinite;
      }
      
      &::after {
        content: '';
        position: absolute;
        bottom: -10px;
        left: 50%;
        transform: translateX(-50%);
        width: 60px;
        height: 4px;
        background: $bg-gradient-4;
        border-radius: 2px;
      }
    }
    
    :deep(.el-form) {
      .el-form-item {
        margin-bottom: $spacing-lg;
        
        .el-input__wrapper {
          box-shadow: $shadow-sm;
          border-radius: $radius-lg;
          padding: 8px 15px;
          transition: $transition-normal;
          
          &:hover, &:focus-within {
            box-shadow: $shadow-md;
            transform: translateY(-2px);
          }
        }
        
        .el-input__prefix-inner {
          font-size: 18px;
          color: $primary-color;
        }
      }
      
      .el-button {
        width: 100%;
        padding: $spacing-md;
        font-size: 17px;
        border-radius: $radius-lg;
        font-weight: 600;
        background: $bg-gradient-4;
        border: none;
        margin-top: $spacing-md;
        
        &:hover {
          transform: translateY(-3px);
          box-shadow: $shadow-lg;
        }
      }
    }
    
    .auth-footer {
      text-align: center;
      margin-top: $spacing-lg;
      color: $text-tertiary;
      font-size: 15px;
      
      a {
        color: $primary-color;
        text-decoration: none;
        font-weight: 600;
        transition: $transition-fast;
        
        &:hover {
          color: $primary-light;
          transform: scale(1.05);
          display: inline-block;
        }
      }
    }
  }
}

@media (max-width: 576px) {
  .auth-page {
    .auth-container {
      padding: $spacing-md;
    }
    
    .auth-card {
      padding: $spacing-lg;
      
      h2 {
        font-size: 26px;
      }
    }
  }
}
</style>

