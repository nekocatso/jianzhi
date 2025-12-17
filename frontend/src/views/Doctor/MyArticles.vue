<template>
  <div class="my-articles-page">
    <div class="container">
      <div class="page-header">
        <h1>我的文章</h1>
        <p>管理您发布的所有文章</p>
        <el-button type="primary" @click="$router.push('/doctor/publish-article')" size="large">
          <el-icon><Plus /></el-icon>
          发布新文章
        </el-button>
      </div>

      <el-card class="articles-card">
        <!-- 筛选栏 -->
        <div class="filter-bar">
          <el-select v-model="filterStatus" placeholder="筛选状态" clearable @change="loadArticles">
            <el-option label="全部" value="" />
            <el-option label="草稿" value="DRAFT" />
            <el-option label="待审核" value="PENDING" />
            <el-option label="已发布" value="PUBLISHED" />
            <el-option label="审核拒绝" value="REJECTED" />
          </el-select>
          <el-input
            v-model="keyword"
            placeholder="搜索文章标题"
            @keyup.enter="loadArticles"
            @clear="loadArticles"
            clearable
            style="width: 250px; margin-left: 10px;"
          />
          <el-button type="primary" @click="loadArticles" style="margin-left: 10px;">搜索</el-button>
        </div>

        <!-- 文章列表 -->
        <el-table :data="articles" v-loading="loading" stripe>
          <el-table-column label="缩略图" width="100">
            <template #default="{ row }">
              <img v-if="row.thumbnail" :src="getImageUrl(row.thumbnail)" 
                   style="width: 60px; height: 60px; object-fit: cover; border-radius: 4px;" />
              <div v-else style="width: 60px; height: 60px; background: #f5f7fa; border-radius: 4px; display: flex; align-items: center; justify-content: center; color: #909399;">
                <el-icon :size="24"><Document /></el-icon>
              </div>
            </template>
          </el-table-column>
          <el-table-column prop="title" label="标题" min-width="200" show-overflow-tooltip />
          <el-table-column prop="summary" label="摘要" width="200" show-overflow-tooltip />
          <el-table-column prop="viewCount" label="浏览量" width="100" />
          <el-table-column prop="likeCount" label="点赞" width="80" />
          <el-table-column prop="status" label="状态" width="100">
            <template #default="{ row }">
              <el-tag :type="getStatusType(row.status)">
                {{ getStatusText(row.status) }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column label="审核信息" width="150">
            <template #default="{ row }">
              <div v-if="row.auditAt">
                <div style="font-size: 12px; color: #666;">
                  审核时间: {{ formatTime(row.auditAt) }}
                </div>
                <div v-if="row.auditRemarks" style="font-size: 12px; color: #f56c6c; margin-top: 2px;">
                  备注: {{ row.auditRemarks }}
                </div>
              </div>
              <span v-else style="color: #ccc;">未审核</span>
            </template>
          </el-table-column>
          <el-table-column label="操作" width="180">
            <template #default="{ row }">
              <el-button text type="primary" size="small" @click="handleView(row)">查看</el-button>
              <el-button text type="warning" size="small" v-if="row.status === 'DRAFT' || row.status === 'REJECTED'" @click="handleEdit(row)">编辑</el-button>
              <el-button text type="danger" size="small" @click="handleDelete(row)">删除</el-button>
            </template>
          </el-table-column>
        </el-table>

        <!-- 分页 -->
        <div style="text-align: center; margin-top: 20px;">
          <el-pagination
            v-model:current-page="currentPage"
            v-model:page-size="pageSize"
            :total="total"
            :page-sizes="[10, 20, 50]"
            layout="total, sizes, prev, pager, next, jumper"
            @size-change="loadArticles"
            @current-change="loadArticles"
          />
        </div>
      </el-card>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '@/store/user'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Plus, Document } from '@element-plus/icons-vue'
import request from '@/utils/request'

const router = useRouter()
const userStore = useUserStore()

const loading = ref(false)
const articles = ref([])
const currentPage = ref(1)
const pageSize = ref(10)
const total = ref(0)
const filterStatus = ref('')
const keyword = ref('')

// 加载文章列表
const loadArticles = async () => {
  loading.value = true
  try {
    const params = {
      current: currentPage.value,
      size: pageSize.value,
      keyword: keyword.value,
      status: filterStatus.value,
      authorId: userStore.userInfo.id // 只查询当前医生的文章
    }
    
    const res = await request.get('/article/page', { params })
    articles.value = res.records || []
    total.value = res.total || 0
  } catch (error) {
    ElMessage.error('加载失败')
  } finally {
    loading.value = false
  }
}

// 查看文章
const handleView = (row) => {
  window.open(`/article/${row.id}`, '_blank')
}

// 编辑文章
const handleEdit = (row) => {
  router.push(`/doctor/edit-article/${row.id}`)
}

// 删除文章
const handleDelete = async (row) => {
  try {
    await ElMessageBox.confirm('确定要删除这篇文章吗？', '提示', {
      type: 'warning'
    })
    await request.delete(`/article/${row.id}`)
    ElMessage.success('删除成功')
    loadArticles()
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('删除失败')
    }
  }
}

// 获取状态显示类型
const getStatusType = (status) => {
  const statusTypeMap = {
    'DRAFT': 'info',
    'PENDING': 'warning', 
    'PUBLISHED': 'success',
    'REJECTED': 'danger'
  }
  return statusTypeMap[status] || 'info'
}

// 获取状态显示文本
const getStatusText = (status) => {
  const statusTextMap = {
    'DRAFT': '草稿',
    'PENDING': '待审核',
    'PUBLISHED': '已发布', 
    'REJECTED': '审核拒绝'
  }
  return statusTextMap[status] || status
}

// 格式化时间
const formatTime = (time) => {
  if (!time) return ''
  const date = new Date(time)
  return date.toLocaleDateString()
}

// 获取图片URL
const getImageUrl = (url) => {
  if (!url) return ''
  if (url.startsWith('http://') || url.startsWith('https://')) {
    return url
  }
  return '/api' + url
}

onMounted(() => {
  loadArticles()
})
</script>

<style scoped lang="scss">
@import '@/styles/theme.scss';

.my-articles-page {
  min-height: 100vh;
  background: $bg-primary;
  padding: $spacing-xxl * 2 0;

  .container {
    max-width: 1400px;
    margin: 0 auto;
    padding: 0 $spacing-lg;
    animation: fadeIn 0.6s ease;
  }

  .page-header {
    text-align: center;
    margin-bottom: $spacing-xxl;
    position: relative;

    h1 {
      font-size: 38px;
      color: $text-primary;
      margin-bottom: $spacing-md;
      font-weight: 700;
      position: relative;
      display: inline-block;
      
      &::before {
        content: '📝 ';
        font-size: 42px;
      }
      
      &::after {
        content: '';
        position: absolute;
        bottom: -10px;
        left: 50%;
        transform: translateX(-50%);
        width: 80px;
        height: 4px;
        background: $bg-gradient-2;
        border-radius: 2px;
      }
    }

    p {
      font-size: 18px;
      color: $text-secondary;
      margin-bottom: $spacing-lg;
    }

    .el-button {
      padding: $spacing-sm $spacing-xl;
      border-radius: $radius-lg;
      font-size: 16px;
      font-weight: 600;
      background: $bg-gradient-2;
      border: none;
      
      &:hover {
        transform: translateY(-3px);
        box-shadow: $shadow-lg;
      }
    }
  }

  .articles-card {
    border-radius: $radius-xl;
    box-shadow: $shadow-lg;
    
    :deep(.el-card__body) {
      padding: $spacing-xxl;
    }

    .filter-bar {
      margin-bottom: $spacing-xl;
      display: flex;
      align-items: center;
      flex-wrap: wrap;
      gap: 10px;

      .el-select, .el-input {
        :deep(.el-input__wrapper) {
          box-shadow: $shadow-sm;
          border-radius: $radius-md;
          
          &:hover, &:focus-within {
            box-shadow: $shadow-md;
          }
        }
      }

      .el-button {
        border-radius: $radius-md;
        
        &:hover {
          transform: translateY(-2px);
        }
      }
    }

    :deep(.el-table) {
      border-radius: $radius-lg;
      overflow: hidden;
      
      .el-table__header-wrapper {
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        
        th {
          background: transparent !important;
          color: white;
          font-weight: 600;
        }
      }

      .el-table__row {
        &:hover {
          background-color: rgba(103, 126, 234, 0.1) !important;
        }
      }
    }
  }
}

@media (max-width: 768px) {
  .my-articles-page {
    padding: $spacing-lg 0;
    
    .page-header h1 {
      font-size: 28px;
    }
    
    .articles-card :deep(.el-card__body) {
      padding: $spacing-lg;
    }
    
    .filter-bar {
      flex-direction: column;
      align-items: stretch;
      
      .el-select, .el-input {
        width: 100% !important;
      }
    }
  }
}
</style>
