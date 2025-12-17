<template>
  <div class="knowledge-page">
    <div class="container">
      <div class="page-header">
        <h1>知识库</h1>
        <p>专业的儿童健康知识分享</p>
      </div>
      
      <div class="search-bar">
        <el-input v-model="searchKeyword" placeholder="搜索文章标题" size="large" clearable @keyup.enter="handleSearch">
          <template #append>
            <el-button icon="Search" @click="handleSearch">搜索</el-button>
          </template>
        </el-input>
      </div>
      
      <div class="content-wrapper">
        <aside class="sidebar">
          <div class="category-list">
            <h3>文章分类</h3>
            <div class="category-item" :class="{ active: !selectedCategory }" @click="selectedCategory = null">
              <span>全部</span>
            </div>
            <div class="category-item" v-for="cat in categories" :key="cat.id"
                 :class="{ active: selectedCategory === cat.id }" @click="selectedCategory = cat.id">
              <span>{{ cat.name }}</span>
            </div>
          </div>
        </aside>
        
        <main class="main-content">
          <div class="article-grid" v-loading="loading">
            <div class="article-item" v-for="article in articles" :key="article.id"
                 @click="$router.push(`/knowledge/${article.id}`)">
              <img v-if="article.thumbnail" :src="getImageUrl(article.thumbnail)" :alt="article.title">
              <div v-else class="article-placeholder">
                <el-icon :size="60"><Document /></el-icon>
              </div>
              <div class="article-body">
                <h3>{{ article.title }}</h3>
                <p class="ellipsis-2">{{ article.summary }}</p>
                <div class="article-footer">
                  <span><el-icon><User /></el-icon> {{ article.author?.realName || article.author?.username }}</span>
                  <span><el-icon><View /></el-icon> {{ article.viewCount }}</span>
                </div>
              </div>
            </div>
          </div>
          
          <el-pagination
            v-if="total > 0"
            v-model:current-page="currentPage"
            v-model:page-size="pageSize"
            :total="total"
            layout="total, prev, pager, next, jumper"
            @current-change="loadArticles"
          />
        </main>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, watch } from 'vue'
import { getArticlePage } from '@/api/article'
import { User, View, Document } from '@element-plus/icons-vue'

const loading = ref(false)
const searchKeyword = ref('')
const selectedCategory = ref(null)
const currentPage = ref(1)
const pageSize = ref(12)
const total = ref(0)
const articles = ref([])
const categories = ref([
  { id: 1, name: '呼吸系统' },
  { id: 2, name: '消化系统' },
  { id: 3, name: '传染病' },
  { id: 4, name: '皮肤科' }
])

const loadArticles = async () => {
  loading.value = true
  try {
    const result = await getArticlePage({
      current: currentPage.value,
      size: pageSize.value,
      keyword: searchKeyword.value,
      categoryId: selectedCategory.value,
      status: 'PUBLISHED'
    })
    articles.value = result.records
    total.value = result.total
    
    // 调试：输出文章数据
    console.log('📰 加载的文章列表:', articles.value)
    articles.value.forEach(article => {
      console.log(`文章 ID=${article.id}, 标题="${article.title}", thumbnail="${article.thumbnail}"`)
    })
  } catch (error) {
    console.error('加载文章失败:', error)
  } finally {
    loading.value = false
  }
}

const handleSearch = () => {
  currentPage.value = 1
  loadArticles()
}

const getImageUrl = (url) => {
  if (!url) return ''
  if (url.startsWith('http://') || url.startsWith('https://')) {
    return url
  }
  // 调试输出
  const fullUrl = '/api' + url
  console.log('图片URL转换:', url, '->', fullUrl)
  return fullUrl
}

watch(selectedCategory, () => {
  currentPage.value = 1
  loadArticles()
})

onMounted(() => {
  loadArticles()
})
</script>

<style scoped lang="scss">
@import '@/styles/theme.scss';

.knowledge-page {
  min-height: 100vh;
  background: $bg-primary;
  
  .page-header {
    text-align: center;
    margin-bottom: $spacing-xl;
    padding: $spacing-xxl 0;
    animation: fadeIn 0.6s ease;
    
    h1 {
      font-size: 42px;
      color: $text-primary;
      margin-bottom: $spacing-md;
      font-weight: 700;
      
      &::before {
        content: '📖 ';
      }
    }
    
    p {
      color: $text-secondary;
      font-size: 18px;
    }
  }
  
  .search-bar {
    max-width: 600px;
    margin: 0 auto $spacing-xl;
    
    :deep(.el-input__wrapper) {
      box-shadow: $shadow-md;
      border-radius: $radius-lg;
    }
  }
  
  .content-wrapper {
    display: grid;
    grid-template-columns: 260px 1fr;
    gap: $spacing-xl;
    
    .sidebar {
      .category-list {
        background: #fff;
        border-radius: $radius-lg;
        padding: $spacing-lg;
        box-shadow: $shadow-card;
        
        h3 {
          margin-bottom: $spacing-md;
          color: $text-primary;
          font-weight: 700;
          
          &::before {
            content: '🏷️ ';
          }
        }
        
        .category-item {
          padding: $spacing-sm $spacing-md;
          margin-bottom: $spacing-xs;
          cursor: pointer;
          border-radius: $radius-md;
          transition: $transition-normal;
          font-weight: 500;
          
          &:hover {
            background: $bg-primary;
            color: $primary-color;
          }
          
          &.active {
            background: $primary-gradient;
            color: #fff;
            box-shadow: $shadow-sm;
          }
        }
      }
    }
    
    .main-content {
      .article-grid {
        display: grid;
        grid-template-columns: repeat(3, 1fr);
        gap: $spacing-lg;
        margin-bottom: $spacing-xl;
        
        .article-item {
          background: #fff;
          border-radius: $radius-lg;
          overflow: hidden;
          cursor: pointer;
          transition: $transition-normal;
          box-shadow: $shadow-card;
          
          &:hover {
            transform: translateY(-8px);
            box-shadow: $shadow-hover;
            
            img {
              transform: scale(1.1);
            }
          }
          
          img {
            width: 100%;
            height: 200px;
            object-fit: cover;
            transition: $transition-normal;
          }
          
          .article-placeholder {
            width: 100%;
            height: 200px;
            display: flex;
            align-items: center;
            justify-content: center;
            @include gradient-bg($bg-gradient-1);
            color: white;
          }
          
          .article-body {
            padding: $spacing-md;
            
          h3 {
            font-size: 17px;
            color: $text-primary;
            margin-bottom: $spacing-sm;
            font-weight: 600;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
          }
            
          p {
            color: $text-secondary;
            font-size: 14px;
            line-height: 1.7;
            margin-bottom: $spacing-sm;
            display: -webkit-box;
            -webkit-box-orient: vertical;
            -webkit-line-clamp: 2;
            overflow: hidden;
          }
            
            .article-footer {
              display: flex;
              gap: $spacing-md;
              color: $text-tertiary;
              font-size: 13px;
              
              span {
                display: flex;
                align-items: center;
                gap: 4px;
                
                &:hover {
                  color: $primary-color;
                }
              }
            }
          }
        }
      }
    }
  }
}

@media (max-width: 768px) {
  .knowledge-page {
    .content-wrapper {
      grid-template-columns: 1fr;
      
      .sidebar {
        display: none;
      }
      
      .main-content .article-grid {
        grid-template-columns: 1fr;
      }
    }
  }
}
</style>

