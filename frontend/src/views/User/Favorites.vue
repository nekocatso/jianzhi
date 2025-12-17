<template>
  <div class="user-favorites">
    <h2>我的收藏</h2>
    <el-tabs v-model="activeTab" @tab-change="handleTabChange">
      <el-tab-pane label="文章" name="ARTICLE">
        <div class="favorites-list" v-loading="loading">
          <div v-if="favorites.length === 0">
            <el-empty description="暂无收藏" />
          </div>
          <div v-else class="favorite-item" v-for="item in favorites" :key="item.id"
               @click="handleItemClick(item)">
            <h4>{{ item.title }}</h4>
            <p>{{ item.summary }}</p>
            <div class="item-meta">
              <span>收藏于 {{ formatDate(item.created_at) }}</span>
              <el-button text type="danger" @click.stop="handleRemove(item)">取消收藏</el-button>
            </div>
          </div>
        </div>
      </el-tab-pane>
      <el-tab-pane label="疾病" name="DISEASE">
        <div class="favorites-list" v-loading="loading">
          <div v-if="favorites.length === 0">
            <el-empty description="暂无收藏" />
          </div>
          <div v-else class="favorite-item" v-for="item in favorites" :key="item.id"
               @click="handleItemClick(item)">
            <h4>{{ item.title }}</h4>
            <p>{{ item.summary || '暂无描述' }}</p>
            <div class="item-meta">
              <span>收藏于 {{ formatDate(item.created_at) }}</span>
              <el-button text type="danger" @click.stop="handleRemove(item)">取消收藏</el-button>
            </div>
          </div>
        </div>
      </el-tab-pane>
    </el-tabs>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { getUserFavorites, removeFavorite } from '@/api/favorite'
import { ElMessage, ElMessageBox } from 'element-plus'

const router = useRouter()
const activeTab = ref('ARTICLE')
const loading = ref(false)
const favorites = ref([])

const loadFavorites = async () => {
  loading.value = true
  try {
    const res = await getUserFavorites(activeTab.value)
    favorites.value = res.list || []
  } catch (error) {
    console.error('加载收藏列表失败:', error)
    ElMessage.error('加载收藏列表失败')
  } finally {
    loading.value = false
  }
}

const handleTabChange = () => {
  loadFavorites()
}

const handleItemClick = (item) => {
  if (activeTab.value === 'ARTICLE') {
    router.push(`/knowledge/${item.target_id}`)
  } else {
    router.push(`/disease/${item.target_id}`)
  }
}

const handleRemove = async (item) => {
  try {
    await ElMessageBox.confirm('确定要取消收藏吗？', '提示', {
      type: 'warning'
    })
    
    await removeFavorite(activeTab.value, item.target_id)
    ElMessage.success('取消收藏成功')
    loadFavorites()
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('操作失败')
    }
  }
}

const formatDate = (dateString) => {
  if (!dateString) return ''
  const date = new Date(dateString)
  return date.toLocaleDateString('zh-CN', { year: 'numeric', month: '2-digit', day: '2-digit' })
}

onMounted(() => {
  loadFavorites()
})
</script>

<style scoped lang="scss">
@import '@/styles/theme.scss';

.user-favorites {
  animation: fadeIn 0.6s ease;
  
  h2 {
    margin-bottom: $spacing-xl;
    color: $text-primary;
    font-size: 28px;
    font-weight: 700;
    padding-bottom: $spacing-md;
    border-bottom: 3px solid $border-light;
    position: relative;
    
    &::before {
      content: '⭐ ';
      font-size: 32px;
    }
    
    &::after {
      content: '';
      position: absolute;
      bottom: -3px;
      left: 0;
      width: 80px;
      height: 3px;
      background: $bg-gradient-5;
      border-radius: 2px;
    }
  }
  
  :deep(.el-tabs) {
    .el-tabs__item {
      font-weight: 600;
      
      &.is-active {
        color: $primary-color;
      }
    }
  }
  
  .favorites-list {
    .favorite-item {
      padding: $spacing-lg;
      border-bottom: 1px solid $border-light;
      border-radius: $radius-md;
      transition: $transition-normal;
      
      &:last-child {
        border-bottom: none;
      }
      
      &:hover {
        background: $bg-primary;
        transform: translateX(8px);
        box-shadow: $shadow-sm;
      }
      
      h4 {
        font-size: 16px;
        color: #303133;
        margin-bottom: 8px;
        cursor: pointer;
        
        &:hover {
          color: #409eff;
        }
      }
      
      p {
        color: #909399;
        font-size: 14px;
        line-height: 1.6;
        margin-bottom: 10px;
      }
      
      .item-meta {
        display: flex;
        justify-content: space-between;
        align-items: center;
        font-size: 12px;
        color: #909399;
      }
    }
  }
}
</style>

