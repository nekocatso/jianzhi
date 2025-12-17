<template>
  <div class="user-history">
    <div class="history-header">
      <h2>浏览历史</h2>
      <el-button v-if="historyList.length > 0" text type="danger" @click="handleClearAll">
        清空全部
      </el-button>
    </div>
    
    <div class="history-list" v-loading="loading">
      <div v-if="historyList.length === 0">
        <el-empty description="暂无浏览记录" />
      </div>
      <div v-else class="history-item" v-for="item in historyList" :key="item.id">
        <div class="history-content" @click="handleItemClick(item)">
          <h4>{{ item.title }}</h4>
          <p>浏览于 {{ formatDateTime(item.created_at) }}</p>
        </div>
        <el-button text type="danger" @click="handleDelete(item)">删除</el-button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { getUserHistory, deleteHistory, clearHistory } from '@/api/history'
import { ElMessage, ElMessageBox } from 'element-plus'

const router = useRouter()
const loading = ref(false)
const historyList = ref([])

const loadHistory = async () => {
  loading.value = true
  try {
    const res = await getUserHistory()
    historyList.value = res.list || []
  } catch (error) {
    console.error('加载浏览历史失败:', error)
    ElMessage.error('加载浏览历史失败')
  } finally {
    loading.value = false
  }
}

const handleItemClick = (item) => {
  if (item.target_type === 'ARTICLE') {
    router.push(`/knowledge/${item.target_id}`)
  } else if (item.target_type === 'DISEASE') {
    router.push(`/disease/${item.target_id}`)
  }
}

const handleDelete = async (item) => {
  try {
    await ElMessageBox.confirm('确定要删除这条浏览记录吗？', '提示', {
      type: 'warning'
    })
    
    await deleteHistory(item.id)
    ElMessage.success('删除成功')
    loadHistory()
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('删除失败')
    }
  }
}

const handleClearAll = async () => {
  try {
    await ElMessageBox.confirm('确定要清空所有浏览记录吗？', '提示', {
      type: 'warning'
    })
    
    await clearHistory()
    ElMessage.success('清空成功')
    loadHistory()
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('清空失败')
    }
  }
}

const formatDateTime = (dateString) => {
  if (!dateString) return ''
  const date = new Date(dateString)
  return date.toLocaleString('zh-CN', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit'
  })
}

onMounted(() => {
  loadHistory()
})
</script>

<style scoped lang="scss">
@import '@/styles/theme.scss';

.user-history {
  animation: fadeIn 0.6s ease;
  
  .history-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: $spacing-xl;
    padding-bottom: $spacing-md;
    border-bottom: 3px solid $border-light;
    position: relative;
    
    &::after {
      content: '';
      position: absolute;
      bottom: -3px;
      left: 0;
      width: 80px;
      height: 3px;
      background: $bg-gradient-3;
      border-radius: 2px;
    }
    
    h2 {
      margin: 0;
      color: $text-primary;
      font-size: 28px;
      font-weight: 700;
      
      &::before {
        content: '📚 ';
        font-size: 32px;
      }
    }
    
    .el-button {
      border-radius: $radius-lg;
      font-weight: 600;
    }
  }
  
  .history-list {
    .history-item {
      display: flex;
      justify-content: space-between;
      align-items: center;
      padding: 15px 0;
      border-bottom: 1px solid #e4e7ed;
      
      &:last-child {
        border-bottom: none;
      }
      
      .history-content {
        flex: 1;
        cursor: pointer;
        
        h4 {
          font-size: 15px;
          color: #303133;
          margin-bottom: 5px;
          
          &:hover {
            color: #409eff;
          }
        }
        
        p {
          font-size: 12px;
          color: #909399;
        }
      }
    }
  }
}
</style>

