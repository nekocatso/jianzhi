<template>
  <div class="home">
    <div class="container">
      <!-- Banner -->
      <div class="banner">
        <div class="banner-content">
          <h1>儿童健康科普平台</h1>
          <p>专业的儿童疾病知识与健康咨询服务</p>
          <el-button type="primary" size="large" @click="$router.push('/knowledge')">
            开始探索
          </el-button>
        </div>
      </div>
      
      <!-- 功能入口 -->
      <div class="features">
        <div class="feature-card" @click="$router.push('/knowledge')">
          <el-icon :size="48" color="#409eff"><Reading /></el-icon>
          <h3>知识库</h3>
          <p>海量儿童健康知识</p>
        </div>
        <div class="feature-card" @click="$router.push('/disease')">
          <el-icon :size="48" color="#67c23a"><Document /></el-icon>
          <h3>疾病百科</h3>
          <p>详细的疾病信息</p>
        </div>
        <div class="feature-card" @click="$router.push('/symptom')">
          <el-icon :size="48" color="#e6a23c"><Search /></el-icon>
          <h3>症状查询</h3>
          <p>智能症状匹配</p>
        </div>
        <div class="feature-card" @click="$router.push('/question')">
          <el-icon :size="48" color="#f56c6c"><ChatDotSquare /></el-icon>
          <h3>专家答疑</h3>
          <p>专业医生在线解答</p>
        </div>
      </div>
      
      <!-- 推荐文章 -->
      <div class="section">
        <div class="section-header">
          <h2>推荐阅读</h2>
          <el-button text @click="$router.push('/knowledge')">查看更多</el-button>
        </div>
        <div class="article-list" v-loading="loading">
        <div class="article-card" v-for="article in featuredArticles" :key="article.id"
             @click="$router.push(`/knowledge/${article.id}`)">
          <img v-if="article.thumbnail" :src="getImageUrl(article.thumbnail)" :alt="article.title">
          <div v-else class="article-placeholder">
            <el-icon :size="48"><Document /></el-icon>
          </div>
          <div class="article-info">
            <h3>{{ article.title }}</h3>
            <p class="ellipsis-2">{{ article.summary }}</p>
            <div class="article-meta">
              <span><el-icon><View /></el-icon> {{ article.viewCount }}</span>
              <span><el-icon><Star /></el-icon> {{ article.favoriteCount || 0 }}</span>
            </div>
          </div>
        </div>
        </div>
      </div>
      
      <!-- 热门文章 -->
      <div class="section">
        <div class="section-header">
          <h2>热门文章</h2>
        </div>
        <div class="hot-list" v-loading="loading">
          <div class="hot-item" v-for="(article, index) in hotArticles" :key="article.id"
               @click="$router.push(`/knowledge/${article.id}`)">
            <div class="hot-rank" :class="'rank-' + (index + 1)">{{ index + 1 }}</div>
            <div class="hot-content">
              <h4>{{ article.title }}</h4>
              <p>{{ article.viewCount }} 次浏览</p>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getFeaturedArticles, getHotArticles } from '@/api/article'
import { Reading, Document, Search, ChatDotSquare, View, Star } from '@element-plus/icons-vue'

const loading = ref(false)
const featuredArticles = ref([])
const hotArticles = ref([])

const getImageUrl = (url) => {
  if (!url) return ''
  if (url.startsWith('http://') || url.startsWith('https://')) {
    return url
  }
  return '/api' + url
}

const loadData = async () => {
  loading.value = true
  try {
    const [featured, hot] = await Promise.all([
      getFeaturedArticles(8),
      getHotArticles(10)
    ])
    featuredArticles.value = featured
    hotArticles.value = hot
  } catch (error) {
    console.error('加载数据失败:', error)
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  loadData()
})
</script>

<style scoped lang="scss">
@import '@/styles/theme.scss';

.home {
  .banner {
    @include gradient-bg($bg-gradient-1);
    border-radius: $radius-xl;
    padding: 100px 40px;
    text-align: center;
    color: #fff;
    margin-bottom: $spacing-xxl;
    position: relative;
    overflow: hidden;
    box-shadow: $shadow-lg;
    
    &::before {
      content: '👶🏥💚';
      position: absolute;
      top: 20px;
      right: 40px;
      font-size: 48px;
      opacity: 0.3;
      animation: float 3s ease-in-out infinite;
    }
    
    h1 {
      font-size: 52px;
      margin-bottom: $spacing-lg;
      font-weight: 700;
      text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
      animation: fadeIn 0.8s ease;
      
      &::before {
        content: '🌟 ';
      }
    }
    
    p {
      font-size: 22px;
      margin-bottom: $spacing-xl;
      opacity: 0.95;
      animation: fadeIn 1s ease 0.2s both;
    }
    
    .el-button {
      padding: 16px 48px;
      font-size: 18px;
      font-weight: 600;
      border-radius: $radius-lg;
      background: #fff;
      color: #667eea;
      border: none;
      animation: fadeIn 1.2s ease 0.4s both;
      
      &:hover {
        transform: translateY(-3px) scale(1.05);
        box-shadow: 0 8px 20px rgba(255, 255, 255, 0.3);
      }
    }
  }
  
  .features {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: $spacing-lg;
    margin-bottom: $spacing-xxl * 1.5;
    
    .feature-card {
      background: #fff;
      border-radius: $radius-lg;
      padding: $spacing-xxl $spacing-lg;
      text-align: center;
      cursor: pointer;
      transition: $transition-normal;
      box-shadow: $shadow-card;
      position: relative;
      overflow: hidden;
      animation: fadeIn 0.6s ease both;
      
      &:nth-child(1) { animation-delay: 0.1s; }
      &:nth-child(2) { animation-delay: 0.2s; }
      &:nth-child(3) { animation-delay: 0.3s; }
      &:nth-child(4) { animation-delay: 0.4s; }
      
      &::before {
        content: '';
        position: absolute;
        top: 0;
        left: 0;
        right: 0;
        height: 4px;
        background: linear-gradient(90deg, #667eea, #764ba2);
        transform: scaleX(0);
        transition: $transition-normal;
      }
      
      &:hover {
        transform: translateY(-8px) scale(1.02);
        box-shadow: $shadow-hover;
        
        &::before {
          transform: scaleX(1);
        }
        
        .el-icon {
          transform: scale(1.2) rotate(5deg);
        }
      }
      
      .el-icon {
        transition: $transition-normal;
      }
      
      h3 {
        font-size: 20px;
        margin: $spacing-lg 0 $spacing-sm;
        color: $text-primary;
        font-weight: 600;
      }
      
      p {
        color: $text-tertiary;
        font-size: 14px;
        line-height: 1.6;
      }
    }
  }
  
  .section {
    margin-bottom: $spacing-xxl;
    
    .section-header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: $spacing-lg;
      padding-bottom: $spacing-md;
      border-bottom: 3px solid $primary-light;
      position: relative;
      
      &::before {
        content: '';
        position: absolute;
        bottom: -3px;
        left: 0;
        width: 80px;
        height: 3px;
        background: $primary-color;
        border-radius: 2px;
      }
      
      h2 {
        font-size: 28px;
        color: $text-primary;
        font-weight: 700;
        position: relative;
        
        &::before {
          content: '📚 ';
          font-size: 32px;
        }
      }
      
      .el-button {
        color: $primary-color;
        font-weight: 500;
        
        &:hover {
          color: $primary-light;
        }
      }
    }
    
    .article-list {
      display: grid;
      grid-template-columns: repeat(4, 1fr);
      gap: $spacing-lg;
      
      .article-card {
        background: #fff;
        border-radius: $radius-lg;
        overflow: hidden;
        cursor: pointer;
        transition: $transition-normal;
        box-shadow: $shadow-card;
        position: relative;
        
        &::after {
          content: '';
          position: absolute;
          top: 0;
          left: 0;
          right: 0;
          bottom: 0;
          background: linear-gradient(180deg, transparent 0%, rgba(0, 0, 0, 0.05) 100%);
          opacity: 0;
          transition: $transition-normal;
        }
        
        &:hover {
          transform: translateY(-8px) rotate(1deg);
          box-shadow: $shadow-hover;
          
          &::after {
            opacity: 1;
          }
          
          img {
            transform: scale(1.1);
          }
        }
        
        img {
          width: 100%;
          height: 180px;
          object-fit: cover;
          transition: $transition-normal;
        }
        
        .article-placeholder {
          width: 100%;
          height: 180px;
          display: flex;
          align-items: center;
          justify-content: center;
          @include gradient-bg($bg-gradient-1);
          color: white;
        }
        
        .article-info {
          padding: $spacing-md;
          position: relative;
          z-index: 1;
          
          h3 {
            font-size: 17px;
            color: $text-primary;
            margin-bottom: $spacing-sm;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            font-weight: 600;
            
            &:hover {
              color: $primary-color;
            }
          }
          
          p {
            color: $text-secondary;
            font-size: 14px;
            line-height: 1.7;
            margin-bottom: $spacing-sm;
          }
          
          .article-meta {
            display: flex;
            gap: $spacing-md;
            color: $text-tertiary;
            font-size: 13px;
            
            span {
              display: flex;
              align-items: center;
              gap: 4px;
              transition: $transition-fast;
              
              &:hover {
                color: $primary-color;
              }
            }
          }
        }
      }
    }
    
    .hot-list {
      background: #fff;
      border-radius: $radius-lg;
      padding: $spacing-lg;
      box-shadow: $shadow-card;
      
      .hot-item {
        display: flex;
        align-items: center;
        padding: $spacing-md 0;
        border-bottom: 1px solid $border-light;
        cursor: pointer;
        transition: $transition-fast;
        border-radius: $radius-sm;
        
        &:last-child {
          border-bottom: none;
        }
        
        &:hover {
          background: $bg-primary;
          padding-left: $spacing-sm;
          padding-right: $spacing-sm;
          
          .hot-rank {
            transform: scale(1.1) rotate(5deg);
          }
          
          .hot-content h4 {
            color: $primary-color;
          }
        }
        
        .hot-rank {
          width: 36px;
          height: 36px;
          border-radius: $radius-sm;
          display: flex;
          align-items: center;
          justify-content: center;
          font-weight: 700;
          margin-right: $spacing-md;
          background: $bg-primary;
          color: $text-tertiary;
          transition: $transition-normal;
          font-size: 16px;
          
          &.rank-1 {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            color: #fff;
            box-shadow: $shadow-sm;
            
            &::after {
              content: '🏆';
              position: absolute;
              font-size: 10px;
              margin-top: -20px;
              margin-left: 15px;
            }
          }
          
          &.rank-2 {
            background: linear-gradient(135deg, #fa709a 0%, #fee140 100%);
            color: #fff;
            box-shadow: $shadow-sm;
            
            &::after {
              content: '🥈';
              position: absolute;
              font-size: 10px;
              margin-top: -20px;
              margin-left: 15px;
            }
          }
          
          &.rank-3 {
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
            color: #fff;
            box-shadow: $shadow-sm;
            
            &::after {
              content: '🥉';
              position: absolute;
              font-size: 10px;
              margin-top: -20px;
              margin-left: 15px;
            }
          }
        }
        
        .hot-content {
          flex: 1;
          
          h4 {
            font-size: 16px;
            color: $text-primary;
            margin-bottom: 4px;
            font-weight: 500;
            transition: $transition-fast;
          }
          
          p {
            font-size: 13px;
            color: $text-tertiary;
            display: flex;
            align-items: center;
            gap: 4px;
            
            &::before {
              content: '👀';
            }
          }
        }
      }
    }
  }
}

@media (max-width: 992px) {
  .home {
    .banner {
      padding: $spacing-xxl $spacing-lg;
      
      h1 {
        font-size: 36px;
      }
      
      p {
        font-size: 16px;
      }
    }
    
    .features {
      grid-template-columns: repeat(2, 1fr);
      gap: $spacing-md;
    }
    
    .section .article-list {
      grid-template-columns: repeat(2, 1fr);
      gap: $spacing-md;
    }
  }
}

@media (max-width: 576px) {
  .home {
    .banner {
      padding: $spacing-xl $spacing-md;
      
      h1 {
        font-size: 28px;
      }
    }
    
    .features,
    .section .article-list {
      grid-template-columns: 1fr;
    }
  }
}
</style>

