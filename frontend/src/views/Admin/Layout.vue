<template>
  <div class="admin-layout">
    <aside class="admin-sidebar">
      <div class="sidebar-header">
        <h2>管理后台</h2>
      </div>
      <el-menu :default-active="$route.path" router>
        <el-menu-item index="/admin/dashboard">
          <el-icon><DataAnalysis /></el-icon>
          <span>数据概览</span>
        </el-menu-item>
        <el-menu-item index="/admin/users">
          <el-icon><User /></el-icon>
          <span>用户管理</span>
        </el-menu-item>
        <el-menu-item index="/admin/articles">
          <el-icon><Document /></el-icon>
          <span>文章管理</span>
        </el-menu-item>
        <el-menu-item index="/admin/diseases">
          <el-icon><Notebook /></el-icon>
          <span>疾病管理</span>
        </el-menu-item>
      </el-menu>
    </aside>
    
    <div class="admin-main">
      <header class="admin-header">
        <div class="header-left">
          <el-button text @click="$router.push('/')">返回前台</el-button>
        </div>
        <div class="header-right">
          <span>{{ userStore.user?.realName || userStore.user?.username }}</span>
        </div>
      </header>
      
      <main class="admin-content">
        <router-view />
      </main>
    </div>
  </div>
</template>

<script setup>
import { useUserStore } from '@/store/user'
import { DataAnalysis, User, Document, Notebook } from '@element-plus/icons-vue'

const userStore = useUserStore()
</script>

<style scoped lang="scss">
@import '@/styles/theme.scss';

.admin-layout {
  display: flex;
  min-height: 100vh;
  background: $bg-primary;
  
  .admin-sidebar {
    width: 260px;
    background: linear-gradient(180deg, #001529 0%, #002140 100%);
    box-shadow: $shadow-lg;
    
    .sidebar-header {
      height: 64px;
      display: flex;
      align-items: center;
      justify-content: center;
      
      h2 {
        color: #fff;
        font-size: 18px;
      }
    }
    
    :deep(.el-menu) {
      border-right: none;
      background: #001529;
      
      .el-menu-item {
        color: rgba(255, 255, 255, 0.65);
        
        &:hover {
          background: rgba(255, 255, 255, 0.1);
          color: #fff;
        }
        
        &.is-active {
          background: #1890ff;
          color: #fff;
        }
      }
    }
  }
  
  .admin-main {
    flex: 1;
    display: flex;
    flex-direction: column;
    overflow: hidden;
    
    .admin-header {
      height: 64px;
      background: #fff;
      box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
      display: flex;
      justify-content: space-between;
      align-items: center;
      padding: 0 20px;
    }
    
    .admin-content {
      flex: 1;
      padding: 20px;
      overflow-y: auto;
      background: #f0f2f5;
    }
  }
}
</style>

