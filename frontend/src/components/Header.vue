<template>
  <header class="header">
    <div class="container">
      <div class="header-content">
        <div class="logo" @click="$router.push('/')">
          <h1>儿童健康科普网站</h1>
        </div>
        
        <nav class="nav">
          <router-link to="/home" class="nav-item">首页</router-link>
          <router-link to="/knowledge" class="nav-item">知识库</router-link>
          <router-link to="/disease" class="nav-item">疾病百科</router-link>
          <router-link to="/symptom" class="nav-item">症状查询</router-link>
          <router-link to="/question" class="nav-item">专家答疑</router-link>
          <el-button v-if="userStore.isDoctor" type="primary" @click="$router.push('/publish-article')" 
                     style="margin-left: 20px;">
            <el-icon><Edit /></el-icon>
            发布文章
          </el-button>
        </nav>
        
        <div class="user-actions">
          <template v-if="userStore.isLoggedIn">
            <el-dropdown @command="handleCommand">
              <div class="user-info">
                <el-avatar :src="avatarUrl" :size="32">
                  {{ userStore.user?.username?.charAt(0) || 'U' }}
                </el-avatar>
                <span class="username">{{ userStore.user?.username }}</span>
              </div>
              <template #dropdown>
                <el-dropdown-menu>
                  <el-dropdown-item command="profile">个人中心</el-dropdown-item>
                  <el-dropdown-item command="favorites">我的收藏</el-dropdown-item>
                  <el-dropdown-item command="history">浏览历史</el-dropdown-item>
                  <el-dropdown-item command="admin" v-if="userStore.isAdmin">管理后台</el-dropdown-item>
                  <el-dropdown-item divided command="logout">退出登录</el-dropdown-item>
                </el-dropdown-menu>
              </template>
            </el-dropdown>
          </template>
          <template v-else>
            <el-button type="primary" @click="$router.push('/login')">登录</el-button>
            <el-button @click="$router.push('/register')">注册</el-button>
          </template>
        </div>
      </div>
    </div>
  </header>
</template>

<script setup>
import { computed } from 'vue'
import { useUserStore } from '@/store/user'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { Edit } from '@element-plus/icons-vue'

const userStore = useUserStore()
const router = useRouter()

// 获取完整的头像URL
const avatarUrl = computed(() => {
  const avatar = userStore.user?.avatar
  if (!avatar) return ''
  if (avatar.startsWith('http://') || avatar.startsWith('https://')) {
    return avatar
  }
  return 'http://localhost:8080/api' + avatar
})

const handleCommand = (command) => {
  switch (command) {
    case 'profile':
      router.push('/user/profile')
      break
    case 'favorites':
      router.push('/user/favorites')
      break
    case 'history':
      router.push('/user/history')
      break
    case 'admin':
      router.push('/admin/dashboard')
      break
    case 'logout':
      userStore.logout()
      ElMessage.success('退出成功')
      router.push('/')
      break
  }
}
</script>

<style scoped lang="scss">
@import '@/styles/theme.scss';

.header {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  box-shadow: $shadow-lg;
  position: sticky;
  top: 0;
  z-index: 1000;
  backdrop-filter: blur(10px);
  
  .header-content {
    display: flex;
    align-items: center;
    height: 70px;
    justify-content: space-between;
  }
  
  .logo {
    cursor: pointer;
    transition: $transition-normal;
    
    &:hover {
      transform: scale(1.05);
    }
    
    h1 {
      font-size: 22px;
      color: #fff;
      font-weight: 700;
      letter-spacing: 0.5px;
      text-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
      
      &::before {
        content: '🏥 ';
        font-size: 24px;
      }
    }
  }
  
  .nav {
    display: flex;
    gap: 32px;
    flex: 1;
    justify-content: center;
    align-items: center;
    
    .nav-item {
      color: rgba(255, 255, 255, 0.9);
      text-decoration: none;
      font-size: 16px;
      font-weight: 500;
      padding: 8px 16px;
      border-radius: $radius-md;
      transition: $transition-normal;
      position: relative;
      
      &::before {
        content: '';
        position: absolute;
        bottom: 0;
        left: 50%;
        transform: translateX(-50%) scaleX(0);
        width: 80%;
        height: 3px;
        background: #fff;
        border-radius: 2px;
        transition: $transition-normal;
      }
      
      &:hover {
        background: rgba(255, 255, 255, 0.15);
        color: #fff;
        transform: translateY(-2px);
        
        &::before {
          transform: translateX(-50%) scaleX(1);
        }
      }
      
      &.router-link-active {
        background: rgba(255, 255, 255, 0.2);
        color: #fff;
        
        &::before {
          transform: translateX(-50%) scaleX(1);
        }
      }
    }
    
    :deep(.el-button) {
      background: rgba(255, 255, 255, 0.25);
      color: #fff;
      border: 1px solid rgba(255, 255, 255, 0.3);
      backdrop-filter: blur(10px);
      
      &:hover {
        background: rgba(255, 255, 255, 0.35);
        border-color: rgba(255, 255, 255, 0.5);
        transform: translateY(-2px);
      }
    }
  }
  
  .user-actions {
    display: flex;
    align-items: center;
    gap: 12px;
    
    :deep(.el-button) {
      border-radius: $radius-md;
      font-weight: 500;
      padding: 10px 24px;
      transition: $transition-normal;
      
      &.el-button--primary {
        background: #fff;
        color: #667eea;
        border: none;
        
        &:hover {
          background: rgba(255, 255, 255, 0.95);
          transform: translateY(-2px);
          box-shadow: $shadow-md;
        }
      }
      
      &:not(.el-button--primary) {
        background: transparent;
        color: #fff;
        border: 2px solid rgba(255, 255, 255, 0.5);
        
        &:hover {
          background: rgba(255, 255, 255, 0.15);
          border-color: #fff;
          transform: translateY(-2px);
        }
      }
    }
    
    .user-info {
      display: flex;
      align-items: center;
      gap: 10px;
      cursor: pointer;
      padding: 6px 14px;
      border-radius: $radius-md;
      background: rgba(255, 255, 255, 0.15);
      backdrop-filter: blur(10px);
      transition: $transition-normal;
      
      &:hover {
        background: rgba(255, 255, 255, 0.25);
        transform: translateY(-2px);
      }
      
      :deep(.el-avatar) {
        border: 2px solid rgba(255, 255, 255, 0.5);
        box-shadow: $shadow-sm;
      }
      
      .username {
        font-size: 15px;
        color: #fff;
        font-weight: 500;
      }
    }
  }
}

@media (max-width: 992px) {
  .header {
    .logo h1 {
      font-size: 18px;
    }
    
    .nav {
      gap: 20px;
      
      .nav-item {
        font-size: 14px;
        padding: 6px 12px;
      }
    }
  }
}
</style>

