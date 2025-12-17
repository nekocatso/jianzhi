<template>
  <div class="article-detail">
    <div class="container">
      <div class="article-container" v-loading="loading">
        <article v-if="article">
          <header class="article-header">
            <h1>{{ article.title }}</h1>
            <div class="article-meta">
              <span><el-icon><User /></el-icon> {{ article.author?.realName || article.author?.username }}</span>
              <span><el-icon><Clock /></el-icon> {{ article.publishedAt }}</span>
              <span><el-icon><View /></el-icon> {{ article.viewCount }} 次浏览</span>
            </div>
          </header>
          
          <div class="article-content" v-html="article.content"></div>
          
          <div class="article-actions">
            <el-button type="primary" :icon="Star" @click="handleFavorite">
              {{ isFavorited ? '已收藏' : '收藏' }}
            </el-button>
            <el-button :icon="Share" @click="handleShare">分享</el-button>
          </div>
        </article>
        
        <div class="related-articles" v-if="relatedArticles.length">
          <h3>相关推荐</h3>
          <div class="related-list">
            <div class="related-item" v-for="item in relatedArticles" :key="item.id"
                 @click="$router.push(`/knowledge/${item.id}`)">
              <img v-if="item.thumbnail" :src="getImageUrl(item.thumbnail)" :alt="item.title">
              <div v-else class="related-placeholder">
                <el-icon :size="32"><Document /></el-icon>
              </div>
              <h4>{{ item.title }}</h4>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, watch } from 'vue'
import { useRoute } from 'vue-router'
import { getArticleDetail } from '@/api/article'
import { checkFavorite, addFavorite, removeFavorite } from '@/api/favorite'
import { User, Clock, View, Star, Share, Document } from '@element-plus/icons-vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { useUserStore } from '@/store/user'

const route = useRoute()
const userStore = useUserStore()
const loading = ref(false)
const article = ref(null)
const isFavorited = ref(false)
const relatedArticles = ref([])

const getImageUrl = (url) => {
  if (!url) return ''
  if (url.startsWith('http://') || url.startsWith('https://')) {
    return url
  }
  return '/api' + url
}

const loadArticle = async () => {
  loading.value = true
  try {
    article.value = await getArticleDetail(route.params.id)
    // 加载相关文章
    relatedArticles.value = []
    
    // 检查收藏状态
    if (userStore.isLoggedIn) {
      try {
        const res = await checkFavorite('ARTICLE', route.params.id)
        isFavorited.value = res.isFavorited
      } catch (error) {
        // 如果检查收藏状态失败，使用localStorage作为降级方案
        const favorites = JSON.parse(localStorage.getItem('articleFavorites') || '[]')
        isFavorited.value = favorites.includes(Number(route.params.id))
      }
    } else {
      // 未登录时使用localStorage
      const favorites = JSON.parse(localStorage.getItem('articleFavorites') || '[]')
      isFavorited.value = favorites.includes(Number(route.params.id))
    }
  } catch (error) {
    console.error('加载文章失败:', error)
    ElMessage.error('文章加载失败')
  } finally {
    loading.value = false
  }
}

const handleFavorite = async () => {
  if (!userStore.isLoggedIn) {
    ElMessage.warning('请先登录')
    return
  }
  
  try {
    const articleId = Number(route.params.id)
    
    if (isFavorited.value) {
      // 取消收藏 - 调用后端API
      await removeFavorite('ARTICLE', articleId)
      isFavorited.value = false
      ElMessage.success('取消收藏成功')
    } else {
      // 添加收藏 - 调用后端API
      await addFavorite('ARTICLE', articleId)
      isFavorited.value = true
      ElMessage.success('收藏成功')
    }
  } catch (error) {
    console.error('收藏操作失败:', error)
    
    // 降级方案：使用localStorage
    try {
      const articleId = Number(route.params.id)
      const favorites = JSON.parse(localStorage.getItem('articleFavorites') || '[]')
      
      if (isFavorited.value) {
        const index = favorites.indexOf(articleId)
        if (index > -1) {
          favorites.splice(index, 1)
        }
        isFavorited.value = false
        ElMessage.success('取消收藏成功（本地）')
      } else {
        if (!favorites.includes(articleId)) {
          favorites.push(articleId)
        }
        isFavorited.value = true
        ElMessage.success('收藏成功（本地）')
      }
      
      localStorage.setItem('articleFavorites', JSON.stringify(favorites))
    } catch (fallbackError) {
      ElMessage.error('操作失败')
    }
  }
}

const handleShare = async () => {
  const shareUrl = window.location.href
  const shareText = `${article.value.title} - 儿童健康科普平台`
  
  // 尝试使用 Web Share API
  if (navigator.share) {
    try {
      await navigator.share({
        title: shareText,
        url: shareUrl
      })
      ElMessage.success('分享成功')
    } catch (error) {
      if (error.name !== 'AbortError') {
        copyToClipboard(shareUrl)
      }
    }
  } else {
    // 降级方案：复制链接到剪贴板
    copyToClipboard(shareUrl)
  }
}

const copyToClipboard = (text) => {
  if (navigator.clipboard) {
    navigator.clipboard.writeText(text).then(() => {
      ElMessage.success('链接已复制到剪贴板')
    }).catch(() => {
      showShareDialog(text)
    })
  } else {
    showShareDialog(text)
  }
}

const showShareDialog = (url) => {
  ElMessageBox.alert(url, '分享链接', {
    confirmButtonText: '确定',
    callback: () => {}
  })
}

// 监听路由变化，切换文章时重新加载
watch(() => route.params.id, () => {
  if (route.params.id) {
    loadArticle()
  }
})

onMounted(() => {
  loadArticle()
})
</script>

<style scoped lang="scss">
@import '@/styles/theme.scss';

.article-detail {
  min-height: 100vh;
  background: $bg-primary;
  padding: $spacing-xxl 0;
  
  .article-container {
    max-width: 960px;
    margin: 0 auto;
    background: #fff;
    border-radius: $radius-xl;
    padding: $spacing-xxl * 2;
    box-shadow: $shadow-lg;
    animation: fadeIn 0.6s ease;
    
    article {
      .article-header {
        margin-bottom: $spacing-xl;
        padding-bottom: $spacing-lg;
        border-bottom: 3px solid $border-light;
        position: relative;
        animation: slideInLeft 0.8s ease;
        
        &::after {
          content: '';
          position: absolute;
          bottom: -3px;
          left: 0;
          width: 100px;
          height: 3px;
          background: $primary-gradient;
          border-radius: 2px;
        }
        
        h1 {
          font-size: 38px;
          color: $text-primary;
          margin-bottom: $spacing-md;
          line-height: 1.5;
          font-weight: 700;
          
          &::before {
            content: '📄 ';
            font-size: 42px;
            margin-right: $spacing-sm;
          }
        }
        
        .article-meta {
          display: flex;
          gap: $spacing-lg;
          color: $text-tertiary;
          font-size: 15px;
          flex-wrap: wrap;
          
          span {
            display: flex;
            align-items: center;
            gap: 6px;
            padding: 6px 12px;
            background: $bg-primary;
            border-radius: $radius-md;
            transition: $transition-fast;
            
            &:hover {
              background: $primary-light;
              color: #fff;
              transform: translateY(-2px);
            }
            
            .el-icon {
              font-size: 16px;
            }
          }
        }
      }
      
      .article-content {
        line-height: 2;
        font-size: 17px;
        color: $text-secondary;
        margin-bottom: $spacing-xl;
        animation: fadeIn 1s ease 0.3s both;
        padding: $spacing-lg;
        background: $bg-secondary;
        border-radius: $radius-lg;
        
        :deep(img) {
          max-width: 100%;
          height: auto;
          margin: $spacing-lg 0;
          border-radius: $radius-md;
          box-shadow: $shadow-md;
          transition: $transition-normal;
          
          &:hover {
            transform: scale(1.02);
            box-shadow: $shadow-lg;
          }
        }
        
        :deep(p) {
          margin-bottom: $spacing-md;
          text-indent: 0;
          text-align: justify;
        }
        
        :deep(h2) {
          font-size: 26px;
          margin: $spacing-xl 0 $spacing-md;
          color: $text-primary;
          font-weight: 700;
          padding-left: $spacing-md;
          border-left: 5px solid $primary-color;
          
          &::before {
            content: '💡 ';
            margin-right: $spacing-sm;
          }
        }
        
        :deep(h3) {
          font-size: 22px;
          margin: $spacing-lg 0 $spacing-sm;
          color: $text-primary;
          font-weight: 600;
          padding-left: $spacing-sm;
          border-left: 3px solid $primary-light;
          
          &::before {
            content: '✨ ';
            margin-right: $spacing-xs;
          }
        }
        
        :deep(ul), :deep(ol) {
          padding-left: 0;
          margin-bottom: $spacing-md;
          list-style: none;
          
          li {
            margin-bottom: $spacing-sm;
            line-height: 1.8;
            padding-left: $spacing-lg;
            position: relative;
            
            &:before {
              content: "•";
              color: $primary-color;
              font-weight: bold;
              position: absolute;
              left: 0;
              top: 0;
              font-size: 18px;
            }
          }
        }
        
        :deep(ol) {
          counter-reset: list-counter;
          
          li {
            counter-increment: list-counter;
            
            &:before {
              content: counter(list-counter) ".";
              color: $primary-color;
              font-weight: bold;
              position: absolute;
              left: 0;
              top: 0;
              min-width: 20px;
            }
          }
        }
      }
      
      .article-actions {
        display: flex;
        gap: $spacing-md;
        padding: $spacing-lg 0;
        border-top: 3px solid $border-light;
        animation: fadeIn 1s ease 0.5s both;
        
        .el-button {
          padding: $spacing-sm $spacing-lg;
          font-size: 16px;
          border-radius: $radius-md;
          font-weight: 600;
          
          &.el-button--primary {
            background: $primary-gradient;
            border: none;
            
            &:hover {
              opacity: 0.9;
              transform: translateY(-3px);
              box-shadow: $shadow-md;
            }
          }
        }
      }
    }
    
    .related-articles {
      margin-top: $spacing-xxl;
      padding-top: $spacing-xl;
      border-top: 3px solid $border-light;
      position: relative;
      animation: fadeIn 1s ease 0.7s both;
      
      &::before {
        content: '';
        position: absolute;
        top: -3px;
        left: 0;
        width: 100px;
        height: 3px;
        background: $primary-gradient;
        border-radius: 2px;
      }
      
      h3 {
        font-size: 24px;
        margin-bottom: $spacing-lg;
        color: $text-primary;
        font-weight: 700;
        
        &::before {
          content: '🔗 ';
          font-size: 28px;
          margin-right: $spacing-sm;
        }
      }
      
      .related-list {
        display: grid;
        grid-template-columns: repeat(3, 1fr);
        gap: $spacing-md;
        
        .related-item {
          background: $bg-secondary;
          border-radius: $radius-lg;
          overflow: hidden;
          cursor: pointer;
          transition: $transition-normal;
          box-shadow: $shadow-sm;
          
          &:hover {
            transform: translateY(-8px) rotate(2deg);
            box-shadow: $shadow-hover;
            
            h4 {
              color: $primary-color;
            }
            
            img {
              transform: scale(1.15);
            }
          }
          
          img {
            width: 100%;
            height: 140px;
            object-fit: cover;
            transition: $transition-normal;
          }
          
          .related-placeholder {
            width: 100%;
            height: 140px;
            display: flex;
            align-items: center;
            justify-content: center;
            @include gradient-bg($bg-gradient-1);
            color: white;
            font-size: 48px;
          }
          
          h4 {
            font-size: 15px;
            color: $text-primary;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            padding: $spacing-sm $spacing-md;
            font-weight: 600;
            transition: $transition-fast;
          }
        }
      }
    }
  }
}

@media (max-width: 768px) {
  .article-detail {
    padding: $spacing-lg 0;
    
    .article-container {
      padding: $spacing-lg;
      border-radius: $radius-md;
      
      article {
        .article-header h1 {
          font-size: 28px;
        }
        
        .article-content {
          font-size: 16px;
          padding: $spacing-md;
        }
      }
      
      .related-articles .related-list {
        grid-template-columns: 1fr;
      }
    }
  }
}

@media (max-width: 768px) {
  .article-detail {
    .article-container {
      padding: 20px;
      
      .related-articles .related-list {
        grid-template-columns: 1fr;
      }
    }
  }
}
</style>

