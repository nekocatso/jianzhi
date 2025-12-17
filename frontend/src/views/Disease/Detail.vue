<template>
  <div class="disease-detail">
    <div class="container">
      <div class="detail-container" v-loading="loading">
        <div v-if="disease">
          <div class="disease-header">
            <h1>{{ disease.name }}</h1>
            <div class="disease-meta">
              <div class="disease-tags">
                <el-tag size="large" v-if="disease.isContagious">传染性疾病</el-tag>
                <el-tag size="large" type="warning" v-if="disease.severity">{{ disease.severity }}</el-tag>
                <el-tag size="large" type="info" v-if="disease.ageRange">{{ disease.ageRange }}</el-tag>
              </div>
            </div>
          </div>
          
          <div class="disease-actions">
            <el-button type="primary" :icon="Star" @click="handleFavorite">
              {{ isFavorited ? '已收藏' : '收藏' }}
            </el-button>
          </div>
          
          <div class="disease-content">
            <div class="info-section">
              <h2>症状表现</h2>
              <p>{{ disease.symptoms }}</p>
            </div>
            
            <div class="info-section">
              <h2>病因分析</h2>
              <p>{{ disease.causes }}</p>
            </div>
            
            <div class="info-section">
              <h2>治疗方法</h2>
              <p>{{ disease.treatment }}</p>
            </div>
            
            <div class="info-section">
              <h2>预防措施</h2>
              <p>{{ disease.prevention }}</p>
            </div>
            
            <div class="info-section" v-if="disease.complications">
              <h2>并发症</h2>
              <p>{{ disease.complications }}</p>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { getDiseaseDetail } from '@/api/disease'
import { checkFavorite, addFavorite, removeFavorite } from '@/api/favorite'
import { Star } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { useUserStore } from '@/store/user'

const route = useRoute()
const userStore = useUserStore()
const loading = ref(false)
const disease = ref(null)
const isFavorited = ref(false)

const loadDisease = async () => {
  loading.value = true
  try {
    disease.value = await getDiseaseDetail(route.params.id)
    // 检查是否已收藏
    if (userStore.isLoggedIn) {
      checkFavoriteStatus()
    }
  } catch (error) {
    console.error('加载疾病失败:', error)
    ElMessage.error('疾病加载失败')
  } finally {
    loading.value = false
  }
}

const checkFavoriteStatus = async () => {
  try {
    const res = await checkFavorite('DISEASE', route.params.id)
    isFavorited.value = res.isFavorited || false
  } catch (error) {
    console.error('检查收藏状态失败:', error)
    isFavorited.value = false
  }
}

const handleFavorite = async () => {
  if (!userStore.isLoggedIn) {
    ElMessage.warning('请先登录')
    return
  }

  try {
    if (isFavorited.value) {
      await removeFavorite('DISEASE', route.params.id)
      ElMessage.success('取消收藏成功')
      isFavorited.value = false
    } else {
      await addFavorite('DISEASE', route.params.id)
      ElMessage.success('收藏成功')
      isFavorited.value = true
    }
  } catch (error) {
    ElMessage.error(isFavorited.value ? '取消收藏失败' : '收藏失败')
  }
}

onMounted(() => {
  loadDisease()
})
</script>

<style scoped lang="scss">
@import '@/styles/theme.scss';

.disease-detail {
  min-height: 100vh;
  background: $bg-primary;
  padding: $spacing-xxl 0;
  
  .detail-container {
    max-width: 960px;
    margin: 0 auto;
    background: #fff;
    border-radius: $radius-xl;
    padding: $spacing-xxl * 2;
    box-shadow: $shadow-lg;
    animation: fadeIn 0.6s ease;
    
    .disease-header {
      margin-bottom: $spacing-lg;
      padding-bottom: $spacing-lg;
      border-bottom: 3px solid $border-light;
      position: relative;
      animation: slideInLeft 0.8s ease;
      
      &::after {
        content: '';
        position: absolute;
        bottom: -3px;
        left: 0;
        width: 120px;
        height: 3px;
        background: $bg-gradient-4;
        border-radius: 2px;
      }
      
      h1 {
        font-size: 38px;
        color: $text-primary;
        margin-bottom: $spacing-md;
        font-weight: 700;
        
        &::before {
          content: '🏥 ';
          font-size: 42px;
          margin-right: $spacing-sm;
        }
      }
      
      .disease-meta {
        .disease-tags {
          display: flex;
          gap: $spacing-sm;
          flex-wrap: wrap;
        
          .el-tag {
            border-radius: $radius-md;
            font-weight: 600;
            border: none;
            padding: 8px 20px;
            font-size: 14px;
            
            &:not([class*="--"]) {
              background: $bg-gradient-2;
              color: #fff;
            }
            
            &.el-tag--warning {
              background: $bg-gradient-5;
              color: #fff;
            }
            
            &.el-tag--info {
              background: $bg-gradient-3;
              color: #fff;
            }
          }
        }
      }
    }
    
    .disease-actions {
      display: flex;
      gap: $spacing-md;
      padding: $spacing-lg 0;
      border-bottom: 3px solid $border-light;
      margin-bottom: $spacing-xl;
      animation: fadeIn 1s ease 0.3s both;
      
      .el-button {
        padding: $spacing-sm $spacing-lg;
        font-size: 16px;
        border-radius: $radius-lg;
        font-weight: 600;
        
        &.el-button--primary {
          background: $bg-gradient-5;
          border: none;
          
          &:hover {
            opacity: 0.9;
            transform: translateY(-3px);
            box-shadow: $shadow-md;
          }
        }
      }
    }
    
    .disease-content {
      .info-section {
        margin-bottom: $spacing-xl;
        padding: $spacing-lg;
        background: $bg-secondary;
        border-radius: $radius-lg;
        transition: $transition-normal;
        animation: fadeIn 1s ease both;
        
        &:nth-child(1) { animation-delay: 0.2s; }
        &:nth-child(2) { animation-delay: 0.3s; }
        &:nth-child(3) { animation-delay: 0.4s; }
        &:nth-child(4) { animation-delay: 0.5s; }
        &:nth-child(5) { animation-delay: 0.6s; }
        
        &:hover {
          box-shadow: $shadow-md;
          transform: translateX(8px);
        }
        
        h2 {
          font-size: 24px;
          color: $text-primary;
          margin-bottom: $spacing-md;
          padding-left: $spacing-md;
          border-left: 5px solid $primary-color;
          font-weight: 700;
          
          &::before {
            margin-right: $spacing-sm;
          }
        }
        
        &:nth-child(1) h2 {
          border-left-color: #ff6b6b;
          &::before { content: '🌡️ '; font-size: 28px; }
        }
        
        &:nth-child(2) h2 {
          border-left-color: #4ecdc4;
          &::before { content: '🔍 '; font-size: 28px; }
        }
        
        &:nth-child(3) h2 {
          border-left-color: #45b7d1;
          &::before { content: '💊 '; font-size: 28px; }
        }
        
        &:nth-child(4) h2 {
          border-left-color: #96ceb4;
          &::before { content: '🛡️ '; font-size: 28px; }
        }
        
        &:nth-child(5) h2 {
          border-left-color: #ffeaa7;
          &::before { content: '⚠️ '; font-size: 28px; }
        }
        
        p {
          line-height: 2;
          font-size: 17px;
          color: $text-secondary;
          text-indent: 2em;
          padding: $spacing-sm $spacing-md;
        }
      }
    }
  }
}

@media (max-width: 768px) {
  .disease-detail {
    padding: $spacing-lg 0;
    
    .detail-container {
      padding: $spacing-lg;
      border-radius: $radius-md;
      
      .disease-header {
        h1 {
          font-size: 24px;
        }
      }
      
      .disease-content .info-section {
        padding: $spacing-md;
        
        h2 {
          font-size: 20px;
        }
        
        p {
          font-size: 16px;
        }
      }
    }
  }
}
</style>

