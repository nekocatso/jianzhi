<template>
  <div class="symptom-page">
    <div class="container">
      <div class="page-header">
        <h1>症状查询</h1>
        <p>根据症状智能匹配可能的疾病</p>
      </div>
      
      <div class="symptom-selector card">
        <h3>请选择症状</h3>
        <div class="symptom-list">
          <el-checkbox-group v-model="selectedSymptoms">
            <el-checkbox v-for="symptom in symptoms" :key="symptom.id" :label="symptom.id" border>
              {{ symptom.name }}
            </el-checkbox>
          </el-checkbox-group>
        </div>
        <el-button type="primary" size="large" :disabled="selectedSymptoms.length === 0"
                   @click="handleQuery" :loading="loading">
          开始查询
        </el-button>
      </div>
      
      <div class="result-section" v-if="matchedDiseases.length > 0">
        <h2>匹配结果</h2>
        <div class="disease-list">
          <div class="disease-card" v-for="disease in matchedDiseases" :key="disease.id"
               @click="$router.push(`/disease/${disease.id}`)">
            <div class="match-score">
              <el-progress type="circle" :percentage="80" :width="60" />
              <span class="score-label">匹配度</span>
            </div>
            <div class="disease-info">
              <h3>{{ disease.name }}</h3>
              <p class="ellipsis-2">{{ disease.symptoms }}</p>
              <el-button type="primary" text>查看详情 →</el-button>
            </div>
          </div>
        </div>
      </div>
      
      <div class="tips card">
        <h3>温馨提示</h3>
        <ul>
          <li>症状查询仅供参考，不能代替医生诊断</li>
          <li>如有严重症状，请及时就医</li>
          <li>建议选择2-3个主要症状进行查询</li>
        </ul>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { getDiseasesBySymptoms } from '@/api/disease'
import { ElMessage } from 'element-plus'

const loading = ref(false)
const selectedSymptoms = ref([])
const matchedDiseases = ref([])

const symptoms = ref([
  { id: 1, name: '发热' },
  { id: 2, name: '咳嗽' },
  { id: 3, name: '流鼻涕' },
  { id: 4, name: '腹泻' },
  { id: 5, name: '呕吐' },
  { id: 6, name: '皮疹' },
  { id: 7, name: '头痛' },
  { id: 8, name: '食欲不振' }
])

const handleQuery = async () => {
  if (selectedSymptoms.value.length === 0) {
    ElMessage.warning('请至少选择一个症状')
    return
  }
  
  loading.value = true
  try {
    matchedDiseases.value = await getDiseasesBySymptoms(selectedSymptoms.value)
    if (matchedDiseases.value.length === 0) {
      ElMessage.info('未找到匹配的疾病，请调整选择的症状')
    }
  } catch (error) {
    console.error('查询失败:', error)
    ElMessage.error('查询失败，请稍后重试')
  } finally {
    loading.value = false
  }
}
</script>

<style scoped lang="scss">
@import '@/styles/theme.scss';

.symptom-page {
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
        content: '🔍 ';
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
        background: $bg-gradient-3;
        border-radius: 2px;
      }
    }
    
    p {
      color: $text-secondary;
      font-size: 18px;
      margin-top: $spacing-lg;
    }
  }
  
  .symptom-selector {
    max-width: 900px;
    margin: 0 auto $spacing-xl;
    text-align: center;
    background: #fff;
    border-radius: $radius-xl;
    padding: $spacing-xxl;
    box-shadow: $shadow-lg;
    animation: fadeIn 0.8s ease 0.2s both;
    
    h3 {
      margin-bottom: $spacing-lg;
      color: $text-primary;
      font-size: 24px;
      font-weight: 700;
      
      &::before {
        content: '✨ ';
        font-size: 28px;
      }
    }
    
    .symptom-list {
      margin-bottom: $spacing-xl;
      
      :deep(.el-checkbox-group) {
        display: flex;
        flex-wrap: wrap;
        gap: $spacing-md;
        justify-content: center;
      }
      
      :deep(.el-checkbox.is-bordered) {
        margin: 0;
        border-radius: $radius-lg;
        padding: $spacing-sm $spacing-lg;
        border: 2px solid $border-light;
        transition: $transition-normal;
        font-weight: 500;
        
        &:hover {
          transform: translateY(-5px) scale(1.05);
          box-shadow: $shadow-md;
          border-color: $primary-light;
        }
        
        &.is-checked {
          background: $bg-gradient-3;
          border-color: transparent;
          color: #fff;
          transform: translateY(-5px) scale(1.05);
          box-shadow: $shadow-md;
        }
      }
    }
    
    .el-button {
      padding: $spacing-md $spacing-xxl;
      font-size: 18px;
      border-radius: $radius-lg;
      font-weight: 600;
      background: $bg-gradient-3;
      border: none;
      
      &:hover {
        opacity: 0.9;
        transform: translateY(-3px);
        box-shadow: $shadow-md;
      }
      
      &:disabled {
        opacity: 0.5;
        transform: none;
      }
    }
  }
  
  .result-section {
    margin-bottom: $spacing-xl;
    animation: fadeIn 1s ease 0.5s both;
    
    h2 {
      font-size: 28px;
      color: $text-primary;
      margin-bottom: $spacing-lg;
      font-weight: 700;
      text-align: center;
      
      &::before {
        content: '🎯 ';
        font-size: 32px;
        margin-right: $spacing-sm;
      }
    }
    
    .disease-list {
      display: grid;
      grid-template-columns: repeat(2, 1fr);
      gap: $spacing-lg;
      
      .disease-card {
        background: #fff;
        border-radius: $radius-lg;
        padding: $spacing-lg;
        display: flex;
        gap: $spacing-lg;
        cursor: pointer;
        transition: $transition-normal;
        box-shadow: $shadow-card;
        position: relative;
        overflow: hidden;
        
        &::before {
          content: '';
          position: absolute;
          top: 0;
          left: 0;
          right: 0;
          height: 4px;
          background: $bg-gradient-3;
          transform: scaleX(0);
          transition: $transition-normal;
        }
        
        &:hover {
          transform: translateY(-10px) rotate(1deg);
          box-shadow: $shadow-hover;
          
          &::before {
            transform: scaleX(1);
          }
        }
        
        .match-score {
          text-align: center;
          flex-shrink: 0;
          
          :deep(.el-progress) {
            .el-progress-circle {
              transform: rotate(-90deg);
            }
            
            .el-progress__text {
              font-weight: 700;
              color: $primary-color;
            }
          }
          
          .score-label {
            display: block;
            margin-top: $spacing-sm;
            color: $text-tertiary;
            font-size: 13px;
            font-weight: 500;
          }
        }
        
        .disease-info {
          flex: 1;
          
          h3 {
            font-size: 20px;
            color: $text-primary;
            margin-bottom: $spacing-sm;
            font-weight: 600;
            transition: $transition-fast;
          }
          
          p {
            color: $text-secondary;
            font-size: 14px;
            line-height: 1.7;
            margin-bottom: $spacing-md;
            display: -webkit-box;
            -webkit-box-orient: vertical;
            -webkit-line-clamp: 2;
            overflow: hidden;
          }
          
          .el-button {
            color: $primary-color;
            font-weight: 600;
            
            &:hover {
              transform: translateX(5px);
            }
          }
        }
      }
    }
  }
  
  .tips {
    max-width: 900px;
    margin: 0 auto;
    background: linear-gradient(135deg, #fff9e6 0%, #fff3cc 100%);
    border-radius: $radius-lg;
    padding: $spacing-lg;
    box-shadow: $shadow-card;
    animation: fadeIn 1s ease 0.7s both;
    border: 2px solid #ffe7a3;
    
    h3 {
      color: #e6a23c;
      margin-bottom: $spacing-md;
      font-size: 20px;
      font-weight: 700;
      
      &::before {
        content: '💡 ';
        font-size: 24px;
        margin-right: $spacing-sm;
      }
    }
    
    ul {
      list-style: none;
      
      li {
        padding: $spacing-sm 0;
        color: $text-secondary;
        line-height: 1.7;
        font-size: 15px;
        
        &::before {
          content: "✓ ";
          color: #e6a23c;
          font-weight: bold;
          margin-right: $spacing-sm;
          font-size: 18px;
        }
      }
    }
  }
}

@media (max-width: 992px) {
  .symptom-page {
    .result-section .disease-list {
      grid-template-columns: 1fr;
    }
  }
}

@media (max-width: 768px) {
  .symptom-page {
    padding: $spacing-lg 0;
    
    .page-header h1 {
      font-size: 32px;
    }
    
    .symptom-selector {
      padding: $spacing-lg;
      
      .symptom-list :deep(.el-checkbox.is-bordered) {
        font-size: 14px;
        padding: $spacing-xs $spacing-sm;
      }
    }
    
    .result-section .disease-list {
      grid-template-columns: 1fr;
    }
  }
}
</style>

