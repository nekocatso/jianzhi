<template>
  <div class="dashboard">
    <h1>数据概览</h1>
    
    <div class="stats-cards" v-loading="loading">
      <div class="stat-card">
        <div class="stat-icon" style="background: #409eff;">
          <el-icon :size="40"><User /></el-icon>
        </div>
        <div class="stat-info">
          <h3>总用户数</h3>
          <p class="stat-value">{{ stats?.userCount || 0 }}</p>
        </div>
      </div>
      
      <div class="stat-card">
        <div class="stat-icon" style="background: #67c23a;">
          <el-icon :size="40"><Document /></el-icon>
        </div>
        <div class="stat-info">
          <h3>文章总数</h3>
          <p class="stat-value">{{ stats?.articleCount || 0 }}</p>
        </div>
      </div>
      
      <div class="stat-card">
        <div class="stat-icon" style="background: #e6a23c;">
          <el-icon :size="40"><Notebook /></el-icon>
        </div>
        <div class="stat-info">
          <h3>疾病条目</h3>
          <p class="stat-value">{{ stats?.diseaseCount || 0 }}</p>
        </div>
      </div>
      
      <div class="stat-card">
        <div class="stat-icon" style="background: #f56c6c;">
          <el-icon :size="40"><ChatDotSquare /></el-icon>
        </div>
        <div class="stat-info">
          <h3>问题总数</h3>
          <p class="stat-value">{{ stats?.questionCount || 0 }}</p>
        </div>
      </div>
    </div>
    
    <div class="charts">
      <div class="chart-card">
        <h3>访问趋势</h3>
        <div class="chart-container" v-loading="chartLoading">
          <div class="bar-chart" v-if="visitTrend?.views && visitTrend.views.length > 0">
            <div 
              v-for="(view, index) in visitTrend.views" 
              :key="index"
              class="bar-item"
            >
              <div class="bar-wrapper">
                <div 
                  class="bar" 
                  :style="{ height: getBarHeight(view, visitTrend.views) + '%' }"
                >
                  <span class="bar-value">{{ view }}</span>
                </div>
              </div>
              <div class="bar-label">{{ visitTrend.dates?.[index] }}</div>
            </div>
          </div>
          <div v-else class="empty-chart">暂无数据</div>
        </div>
      </div>
      
      <div class="chart-card">
        <h3>用户活跃度</h3>
        <div class="chart-container" v-loading="chartLoading">
          <div class="line-chart" v-if="userActivity?.activeUsers && userActivity.activeUsers.length > 0">
            <svg viewBox="0 0 400 200" class="line-svg">
              <!-- 网格线 -->
              <line v-for="i in 5" :key="'grid-' + i" 
                    :x1="0" :y1="i * 40" :x2="400" :y2="i * 40" 
                    stroke="#e4e7ed" stroke-width="1" />
              
              <!-- 折线 -->
              <polyline 
                :points="getLinePoints(userActivity.activeUsers)"
                fill="none" 
                stroke="#409eff" 
                stroke-width="2"
              />
              
              <!-- 数据点 -->
              <circle 
                v-for="(user, index) in userActivity.activeUsers" 
                :key="index"
                :cx="getPointX(index, userActivity.activeUsers.length)"
                :cy="getPointY(user, userActivity.activeUsers)"
                r="4" 
                fill="#409eff"
              >
                <title>{{ userActivity.dates?.[index] }}: {{ user }}人</title>
              </circle>
            </svg>
            <div class="line-labels">
              <span 
                v-for="(date, index) in userActivity.dates" 
                :key="index"
                class="line-label"
              >
                {{ date }}
              </span>
            </div>
          </div>
          <div v-else class="empty-chart">暂无数据</div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { User, Document, Notebook, ChatDotSquare } from '@element-plus/icons-vue'
import request from '@/utils/request'
import { ElMessage } from 'element-plus'

const loading = ref(false)
const chartLoading = ref(false)

const stats = reactive({
  userCount: 0,
  articleCount: 0,
  diseaseCount: 0,
  questionCount: 0
})

const visitTrend = reactive({
  dates: [],
  views: []
})

const userActivity = reactive({
  dates: [],
  activeUsers: []
})

// 加载统计数据
const loadStats = async () => {
  loading.value = true
  try {
    const res = await request.get('/statistics/overview')
    console.log('统计数据返回:', res)
    Object.assign(stats, res)
    console.log('stats更新后:', stats)
  } catch (error) {
    console.error('加载统计数据失败:', error)
    ElMessage.error('加载统计数据失败')
  } finally {
    loading.value = false
  }
}

// 加载访问趋势
const loadVisitTrend = async () => {
  chartLoading.value = true
  try {
    const res = await request.get('/statistics/visit-trend?days=7')
    Object.assign(visitTrend, res)
  } catch (error) {
    ElMessage.error('加载访问趋势失败')
  } finally {
    chartLoading.value = false
  }
}

// 加载用户活跃度
const loadUserActivity = async () => {
  try {
    const res = await request.get('/statistics/user-activity?days=7')
    Object.assign(userActivity, res)
  } catch (error) {
    ElMessage.error('加载用户活跃度失败')
  }
}

// 计算柱状图高度百分比
const getBarHeight = (value, data) => {
  if (!data || data.length === 0) return 0
  const max = Math.max(...data)
  return max > 0 ? (value / max) * 100 : 0
}

// 计算折线图点的坐标
const getPointX = (index, total) => {
  if (total <= 1) return 200
  return (index / (total - 1)) * 400
}

const getPointY = (value, data) => {
  if (!data || data.length === 0) return 100
  const max = Math.max(...data)
  const min = Math.min(...data)
  const range = max - min || 1
  return 180 - ((value - min) / range) * 160
}

const getLinePoints = (data) => {
  if (!data || data.length === 0) return ''
  return data.map((value, index) => {
    const x = getPointX(index, data.length)
    const y = getPointY(value, data)
    return `${x},${y}`
  }).join(' ')
}

onMounted(() => {
  loadStats()
  loadVisitTrend()
  loadUserActivity()
})
</script>

<style scoped lang="scss">
@import '@/styles/theme.scss';

.dashboard {
  animation: fadeIn 0.6s ease;
  
  h1 {
    margin-bottom: $spacing-xxl;
    color: $text-primary;
    font-size: 32px;
    font-weight: 700;
    padding-bottom: $spacing-md;
    border-bottom: 3px solid $border-light;
    position: relative;
    
    &::before {
      content: '📊 ';
      font-size: 36px;
    }
    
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
  }
  
  .stats-cards {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: $spacing-lg;
    margin-bottom: $spacing-xl;
    
    .stat-card {
      background: #fff;
      border-radius: $radius-lg;
      padding: $spacing-lg;
      display: flex;
      gap: $spacing-md;
      box-shadow: $shadow-card;
      transition: $transition-normal;
      position: relative;
      overflow: hidden;
      
      &::before {
        content: '';
        position: absolute;
        top: 0;
        left: 0;
        right: 0;
        height: 4px;
        background: linear-gradient(90deg, transparent, currentColor, transparent);
        opacity: 0;
        transition: $transition-normal;
      }
      
      &:hover {
        transform: translateY(-8px) rotate(1deg);
        box-shadow: $shadow-hover;
        
        &::before {
          opacity: 1;
        }
        
        .stat-icon {
          transform: scale(1.1) rotate(10deg);
        }
      }
      
      .stat-icon {
        width: 70px;
        height: 70px;
        border-radius: $radius-lg;
        display: flex;
        align-items: center;
        justify-content: center;
        color: #fff;
        font-size: 32px;
        box-shadow: $shadow-sm;
        transition: $transition-normal;
      }
      
      .stat-info {
        flex: 1;
        
        h3 {
          font-size: 15px;
          color: $text-tertiary;
          margin-bottom: $spacing-sm;
          font-weight: 600;
        }
        
        .stat-value {
          font-size: 32px;
          font-weight: 700;
          color: $text-primary;
        }
      }
    }
  }
  
  .charts {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: $spacing-lg;
    
    .chart-card {
      background: #fff;
      border-radius: $radius-lg;
      padding: $spacing-lg;
      box-shadow: $shadow-card;
      transition: $transition-normal;
      
      &:hover {
        box-shadow: $shadow-hover;
      }
      
      h3 {
        margin-bottom: 20px;
        color: #303133;
      }
      
      .chart-container {
        min-height: 300px;
        
        .bar-chart {
          display: flex;
          align-items: flex-end;
          justify-content: space-around;
          height: 300px;
          padding: 20px 10px;
          gap: 8px;
          
          .bar-item {
            flex: 1;
            display: flex;
            flex-direction: column;
            align-items: center;
            
            .bar-wrapper {
              width: 100%;
              height: 260px;
              display: flex;
              align-items: flex-end;
              justify-content: center;
              
              .bar {
                width: 80%;
                background: linear-gradient(180deg, #409eff 0%, #66b1ff 100%);
                border-radius: 4px 4px 0 0;
                position: relative;
                transition: all 0.3s ease;
                
                &:hover {
                  opacity: 0.8;
                  transform: translateY(-2px);
                }
                
                .bar-value {
                  position: absolute;
                  top: -25px;
                  left: 50%;
                  transform: translateX(-50%);
                  font-size: 12px;
                  color: #606266;
                  white-space: nowrap;
                }
              }
            }
            
            .bar-label {
              margin-top: 8px;
              font-size: 12px;
              color: #909399;
            }
          }
        }
        
        .line-chart {
          padding: 20px 10px;
          
          .line-svg {
            width: 100%;
            height: 200px;
            margin-bottom: 10px;
          }
          
          .line-labels {
            display: flex;
            justify-content: space-between;
            padding: 0 10px;
            
            .line-label {
              font-size: 12px;
              color: #909399;
            }
          }
        }
        
        .empty-chart {
          height: 300px;
          display: flex;
          align-items: center;
          justify-content: center;
          color: #909399;
          font-size: 14px;
          background: #f5f7fa;
          border-radius: 4px;
        }
      }
    }
  }
}
</style>

