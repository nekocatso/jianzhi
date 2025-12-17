<template>
  <div class="disease-page">
    <div class="container">
      <div class="page-header">
        <h1>疾病百科</h1>
        <p>全面了解儿童常见疾病</p>
      </div>
      
      <div class="search-bar">
        <el-input v-model="searchKeyword" placeholder="搜索疾病名称" size="large" clearable @keyup.enter="handleSearch">
          <template #append>
            <el-button icon="Search" @click="handleSearch">搜索</el-button>
          </template>
        </el-input>
      </div>
      
      <div class="disease-list" v-loading="loading">
        <div class="disease-card" v-for="disease in diseases" :key="disease.id"
             @click="$router.push(`/disease/${disease.id}`)">
          <div class="disease-icon">
            <el-icon :size="40"><Document /></el-icon>
          </div>
          <div class="disease-info">
            <h3>{{ disease.name }}</h3>
            <p class="ellipsis-2">{{ disease.symptoms }}</p>
            <div class="disease-tags">
              <el-tag size="small" v-if="disease.isContagious">传染性</el-tag>
              <el-tag size="small" type="warning" v-if="disease.severity">{{ disease.severity }}</el-tag>
            </div>
          </div>
        </div>
      </div>
      
      <el-pagination
        v-if="total > 0"
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        :total="total"
        layout="total, prev, pager, next"
        @current-change="loadDiseases"
      />
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getDiseasePage } from '@/api/disease'
import { Document } from '@element-plus/icons-vue'

const loading = ref(false)
const searchKeyword = ref('')
const currentPage = ref(1)
const pageSize = ref(12)
const total = ref(0)
const diseases = ref([])

const loadDiseases = async () => {
  loading.value = true
  try {
    const result = await getDiseasePage({
      current: currentPage.value,
      size: pageSize.value,
      keyword: searchKeyword.value
    })
    diseases.value = result.records
    total.value = result.total
  } catch (error) {
    console.error('加载疾病失败:', error)
  } finally {
    loading.value = false
  }
}

const handleSearch = () => {
  currentPage.value = 1
  loadDiseases()
}

onMounted(() => {
  loadDiseases()
})
</script>

<style scoped lang="scss">
@import '@/styles/theme.scss';

.disease-page {
  min-height: 100vh;
  background: $bg-primary;
  padding: $spacing-xxl 0;
  
  .page-header {
    text-align: center;
    margin-bottom: $spacing-xxl;
    animation: fadeIn 0.6s ease;
    
    h1 {
      font-size: 42px;
      color: $text-primary;
      margin-bottom: $spacing-md;
      font-weight: 700;
      position: relative;
      display: inline-block;
      
      &::before {
        content: '🏥 ';
        font-size: 48px;
      }
      
      &::after {
        content: '';
        position: absolute;
        bottom: -10px;
        left: 50%;
        transform: translateX(-50%);
        width: 80px;
        height: 4px;
        background: $bg-gradient-4;
        border-radius: 2px;
      }
    }
    
    p {
      color: $text-secondary;
      font-size: 18px;
      margin-top: $spacing-lg;
    }
  }
  
  .search-bar {
    max-width: 600px;
    margin: 0 auto $spacing-xl;
    animation: fadeIn 0.8s ease 0.2s both;
    
    :deep(.el-input) {
      .el-input__wrapper {
        box-shadow: $shadow-md;
        border-radius: $radius-lg;
        padding: 8px 20px;
        
        &:hover {
          box-shadow: $shadow-lg;
        }
      }
    }
    
    :deep(.el-button) {
      border-radius: 0 $radius-lg $radius-lg 0;
      padding: 12px 32px;
      font-weight: 600;
      background: $bg-gradient-4;
      border: none;
      color: #fff;
      
      &:hover {
        opacity: 0.9;
      }
    }
  }
  
  .disease-list {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: $spacing-lg;
    margin-bottom: $spacing-xl;
    
    .disease-card {
      background: #fff;
      border-radius: $radius-lg;
      padding: $spacing-lg;
      cursor: pointer;
      transition: $transition-normal;
      box-shadow: $shadow-card;
      display: flex;
      gap: $spacing-md;
      position: relative;
      overflow: hidden;
      
      &::before {
        content: '';
        position: absolute;
        top: 0;
        left: 0;
        right: 0;
        height: 4px;
        background: $bg-gradient-4;
        transform: scaleX(0);
        transition: $transition-normal;
      }
      
      &:hover {
        transform: translateY(-10px) rotate(1deg);
        box-shadow: $shadow-hover;
        
        &::before {
          transform: scaleX(1);
        }
        
        .disease-icon {
          transform: scale(1.1) rotate(10deg);
          background: $bg-gradient-4;
          color: #fff;
        }
        
        .disease-info h3 {
          color: $primary-color;
        }
      }
      
      .disease-icon {
        flex-shrink: 0;
        width: 70px;
        height: 70px;
        background: linear-gradient(135deg, #e0f7fa 0%, #b2ebf2 100%);
        border-radius: $radius-lg;
        display: flex;
        align-items: center;
        justify-content: center;
        color: #00acc1;
        transition: $transition-normal;
        box-shadow: $shadow-sm;
        
        .el-icon {
          font-size: 42px;
        }
      }
      
      .disease-info {
        flex: 1;
        
        h3 {
          font-size: 19px;
          color: $text-primary;
          margin-bottom: $spacing-sm;
          font-weight: 600;
          transition: $transition-fast;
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
        
        .disease-tags {
          display: flex;
          gap: $spacing-xs;
          flex-wrap: wrap;
          
          .el-tag {
            border-radius: $radius-sm;
            font-weight: 500;
            border: none;
            
            &.el-tag--small {
              padding: 4px 10px;
            }
            
            &:not([class*="--"]) {
              background: $bg-gradient-2;
              color: #fff;
            }
            
            &.el-tag--warning {
              background: $bg-gradient-5;
              color: #fff;
            }
          }
        }
      }
    }
  }
  
  :deep(.el-pagination) {
    display: flex;
    justify-content: center;
    padding: $spacing-lg 0;
    
    .el-pager li {
      border-radius: $radius-sm;
      transition: $transition-fast;
      
      &:hover {
        transform: scale(1.1);
      }
      
      &.is-active {
        background: $bg-gradient-4;
        transform: scale(1.15);
      }
    }
    
    .btn-prev,
    .btn-next {
      border-radius: $radius-sm;
      
      &:hover {
        background: $primary-light;
        color: #fff;
      }
    }
  }
}

@media (max-width: 992px) {
  .disease-page {
    .disease-list {
      grid-template-columns: repeat(2, 1fr);
      gap: $spacing-md;
    }
  }
}

@media (max-width: 768px) {
  .disease-page {
    padding: $spacing-lg 0;
    
    .page-header h1 {
      font-size: 32px;
    }
    
    .disease-list {
      grid-template-columns: 1fr;
    }
  }
}
</style>

