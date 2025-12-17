<template>
  <div class="user-center">
    <div class="container">
      <div class="user-layout">
        <aside class="user-sidebar">
          <div class="user-info-card">
            <el-avatar :size="80" :src="avatarUrl">
              {{ userStore.user?.username?.charAt(0) || 'U' }}
            </el-avatar>
            <h3>{{ userStore.user?.realName || userStore.user?.username }}</h3>
            <p>{{ userStore.user?.email }}</p>
          </div>
          
          <div class="menu-list">
            <router-link to="/user/profile" class="menu-item">
              <el-icon><User /></el-icon>
              <span>个人信息</span>
            </router-link>
            <router-link to="/user/favorites" class="menu-item">
              <el-icon><Star /></el-icon>
              <span>我的收藏</span>
            </router-link>
            <router-link to="/user/history" class="menu-item">
              <el-icon><Clock /></el-icon>
              <span>浏览历史</span>
            </router-link>
          </div>
        </aside>
        
        <main class="user-content">
          <router-view />
        </main>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { useUserStore } from '@/store/user'
import { User, Star, Clock } from '@element-plus/icons-vue'

const userStore = useUserStore()

// 获取完整的头像URL
const avatarUrl = computed(() => {
  const avatar = userStore.user?.avatar
  if (!avatar) return ''
  // 如果是完整的URL，直接返回
  if (avatar.startsWith('http://') || avatar.startsWith('https://')) {
    return avatar
  }
  // 如果是相对路径，拼接后端服务器地址
  return 'http://localhost:8080/api' + avatar
})
</script>

<style scoped lang="scss">
.user-center {
  .user-layout {
    display: grid;
    grid-template-columns: 250px 1fr;
    gap: 30px;
    
    .user-sidebar {
      .user-info-card {
        background: #fff;
        border-radius: 8px;
        padding: 30px 20px;
        text-align: center;
        margin-bottom: 20px;
        box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
        
        h3 {
          margin: 15px 0 5px;
          color: #303133;
        }
        
        p {
          color: #909399;
          font-size: 14px;
        }
      }
      
      .menu-list {
        background: #fff;
        border-radius: 8px;
        overflow: hidden;
        box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
        
        .menu-item {
          display: flex;
          align-items: center;
          gap: 10px;
          padding: 15px 20px;
          color: #606266;
          text-decoration: none;
          transition: all 0.3s;
          border-left: 3px solid transparent;
          
          &:hover {
            background: #f5f7fa;
          }
          
          &.router-link-active {
            color: #409eff;
            background: #ecf5ff;
            border-left-color: #409eff;
          }
        }
      }
    }
    
    .user-content {
      background: #fff;
      border-radius: 8px;
      padding: 30px;
      min-height: 500px;
      box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
    }
  }
}

@media (max-width: 768px) {
  .user-center {
    .user-layout {
      grid-template-columns: 1fr;
    }
  }
}
</style>

