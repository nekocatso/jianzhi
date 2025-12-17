<template>
  <div class="question-detail">
    <div class="container">
      <div class="detail-container" v-loading="loading">
        <div class="question-section" v-if="question">
          <div class="question-header">
            <h1>{{ question.title }}</h1>
            <el-tag :type="question.status === 'ANSWERED' ? 'success' : 'info'" size="large">
              {{ question.status === 'ANSWERED' ? '已回答' : '待回答' }}
            </el-tag>
          </div>
          
          <div class="question-content">
            <p>{{ question.content }}</p>
          </div>
          
          <div class="question-meta">
            <span><el-icon><User /></el-icon> {{ question.user?.username || '匿名用户' }}</span>
            <span v-if="question.childAge"><el-icon><User /></el-icon> 孩子年龄：{{ question.childAge }}</span>
            <span><el-icon><View /></el-icon> {{ question.viewCount }} 次浏览</span>
            <span><el-icon><Clock /></el-icon> {{ question.createdAt }}</span>
          </div>
        </div>
        
        <div class="answers-section">
          <div class="section-header">
            <h2>专家回答（{{ question?.answers?.length || 0 }}）</h2>
            <el-button v-if="userStore.isDoctor" type="primary" @click="showAnswerDialog = true">
              我来回答
            </el-button>
          </div>
          
          <div class="answer-list">
            <div class="answer-item" v-for="answer in question?.answers" :key="answer.id">
              <div class="doctor-info">
                <el-avatar :size="50">{{ answer.doctor?.realName?.charAt(0) }}</el-avatar>
                <div class="doctor-details">
                  <h4>{{ answer.doctor?.realName }}</h4>
                  <p>{{ answer.doctor?.title }} · {{ answer.doctor?.department }}</p>
                </div>
                <el-tag v-if="answer.isBest" type="success">最佳答案</el-tag>
              </div>
              <div class="answer-content" v-html="answer.content">
              </div>
              <div class="answer-meta">
                <span><el-icon><Clock /></el-icon> {{ answer.createdAt }}</span>
                <el-button 
                  text 
                  :type="isAnswerLiked(answer.id) ? 'warning' : 'primary'" 
                  @click="handleLike(answer)">
                  <el-icon><StarFilled v-if="isAnswerLiked(answer.id)" /><Star v-else /></el-icon> 
                  {{ answer.likeCount }} 人觉得有用
                </el-button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
    
    <!-- 回答对话框 -->
    <el-dialog v-model="showAnswerDialog" title="回答问题" width="600px">
      <el-form :model="answerForm" ref="answerFormRef" label-width="0">
        <el-form-item prop="content">
          <el-input v-model="answerForm.content" type="textarea" :rows="10"
                    placeholder="请详细回答患者的问题..." />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="showAnswerDialog = false">取消</el-button>
        <el-button type="primary" @click="handleAnswer" :loading="submitting">提交回答</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { getQuestionDetail, createAnswer } from '@/api/question'
import { useUserStore } from '@/store/user'
import { ElMessage } from 'element-plus'
import { User, View, Clock, Star, StarFilled } from '@element-plus/icons-vue'

const route = useRoute()
const userStore = useUserStore()
const loading = ref(false)
const submitting = ref(false)
const showAnswerDialog = ref(false)
const question = ref(null)
const answerFormRef = ref()

// 记录已点赞的回答ID
const likedAnswers = ref(new Set())

const answerForm = reactive({
  content: ''
})

const loadQuestion = async () => {
  loading.value = true
  try {
    question.value = await getQuestionDetail(route.params.id)
  } catch (error) {
    console.error('加载问题失败:', error)
    ElMessage.error('问题加载失败')
  } finally {
    loading.value = false
  }
}

const handleAnswer = async () => {
  if (!answerForm.content) {
    ElMessage.warning('请输入回答内容')
    return
  }
  
  submitting.value = true
  try {
    await createAnswer({
      questionId: question.value.id,
      doctorId: userStore.user.id,
      content: answerForm.content
    })
    ElMessage.success('回答成功')
    showAnswerDialog.value = false
    answerForm.content = ''
    loadQuestion()
  } catch (error) {
    ElMessage.error('回答失败')
  } finally {
    submitting.value = false
  }
}

// 检查回答是否已点赞
const isAnswerLiked = (answerId) => {
  return likedAnswers.value.has(answerId)
}

// 点赞/取消点赞
const handleLike = async (answer) => {
  if (!userStore.token) {
    ElMessage.warning('请先登录')
    return
  }
  
  try {
    const answerId = answer.id
    const isLiked = likedAnswers.value.has(answerId)
    
    if (isLiked) {
      // 取消点赞
      likedAnswers.value.delete(answerId)
      answer.likeCount = Math.max(0, (answer.likeCount || 0) - 1)
      ElMessage.success('已取消')
    } else {
      // 点赞
      likedAnswers.value.add(answerId)
      answer.likeCount = (answer.likeCount || 0) + 1
      ElMessage.success('感谢您的反馈')
    }
    
    // TODO: 后续可以添加后端API来持久化点赞数据
  } catch (error) {
    ElMessage.error('操作失败')
  }
}

onMounted(() => {
  loadQuestion()
})
</script>

<style scoped lang="scss">
@import '@/styles/theme.scss';

.question-detail {
  min-height: 100vh;
  background: $bg-primary;
  padding: $spacing-xxl 0;
  
  .detail-container {
    max-width: 960px;
    margin: 0 auto;
    animation: fadeIn 0.6s ease;
    
    .question-section {
      background: #fff;
      border-radius: $radius-xl;
      padding: $spacing-xxl;
      margin-bottom: $spacing-lg;
      box-shadow: $shadow-lg;
      
      .question-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: $spacing-lg;
        padding-bottom: $spacing-lg;
        border-bottom: 3px solid $border-light;
        position: relative;
        
        &::after {
          content: '';
          position: absolute;
          bottom: -3px;
          left: 0;
          width: 100px;
          height: 3px;
          background: $bg-gradient-2;
          border-radius: 2px;
        }
        
        h1 {
          font-size: 28px;
          color: $text-primary;
          flex: 1;
          font-weight: 700;
          
          &::before {
            content: '❓ ';
            font-size: 32px;
            margin-right: $spacing-sm;
          }
        }
        
        .el-tag {
          border-radius: $radius-md;
          font-weight: 600;
          border: none;
          padding: 8px 16px;
          
          &.el-tag--success {
            background: $bg-gradient-4;
            color: #fff;
          }
          
          &.el-tag--warning {
            background: $bg-gradient-5;
            color: #fff;
          }
        }
      }
      
      .question-content {
        margin-bottom: $spacing-lg;
        padding: $spacing-lg;
        background: $bg-secondary;
        border-radius: $radius-lg;
        
        p {
          line-height: 2;
          font-size: 17px;
          color: $text-secondary;
        }
      }
      
      .question-meta {
        display: flex;
        gap: $spacing-md;
        color: $text-tertiary;
        font-size: 14px;
        flex-wrap: wrap;
        
        span {
          display: flex;
          align-items: center;
          gap: 6px;
          padding: 6px 14px;
          background: $bg-primary;
          border-radius: $radius-md;
          transition: $transition-fast;
          
          &:hover {
            background: $primary-light;
            color: #fff;
            transform: translateY(-2px);
          }
        }
      }
    }
    
    .answers-section {
      .section-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: $spacing-lg;
        
        h2 {
          font-size: 26px;
          color: $text-primary;
          font-weight: 700;
          
          &::before {
            content: '💡 ';
            font-size: 30px;
            margin-right: $spacing-sm;
          }
        }
      }
      
      .answer-list {
        .answer-item {
          background: #fff;
          border-radius: $radius-lg;
          padding: $spacing-lg;
          margin-bottom: $spacing-md;
          box-shadow: $shadow-card;
          transition: $transition-normal;
          border-left: 4px solid transparent;
          
          &:hover {
            box-shadow: $shadow-hover;
            border-left-color: $success-color;
            transform: translateX(8px);
          }
          
          .doctor-info {
            display: flex;
            align-items: center;
            gap: $spacing-md;
            margin-bottom: $spacing-lg;
            padding: $spacing-md;
            background: linear-gradient(135deg, #e3f2fd 0%, #f3e5f5 100%);
            border-radius: $radius-lg;
            
            .el-avatar {
              border: 3px solid #fff;
              box-shadow: $shadow-sm;
            }
            
            .doctor-details {
              flex: 1;
              
              h4 {
                font-size: 17px;
                color: $text-primary;
                margin-bottom: 4px;
                font-weight: 600;
                
                &::before {
                  content: '👨‍⚕️ ';
                  margin-right: 6px;
                }
              }
              
              p {
                font-size: 14px;
                color: $text-tertiary;
              }
            }
            
            .el-tag {
              border-radius: $radius-sm;
              font-weight: 500;
            }
          }
          
          .answer-content {
            margin-bottom: $spacing-md;
            padding: $spacing-lg;
            background: $bg-secondary;
            border-radius: $radius-lg;
            border-left: 4px solid $success-color;
            
            // HTML渲染内容的样式
            :deep(h2) {
              font-size: 18px;
              font-weight: 600;
              color: $text-primary;
              margin: $spacing-md 0;
              padding-bottom: $spacing-sm;
              border-bottom: 2px solid $border-light;
            }
            
            :deep(p) {
              line-height: 2;
              font-size: 16px;
              color: $text-secondary;
              margin: $spacing-sm 0;
            }
            
            :deep(br) {
              margin: $spacing-xs 0;
            }
            
            :deep(ul), :deep(ol) {
              padding-left: $spacing-lg;
              margin: $spacing-sm 0;
              
              li {
                line-height: 2;
                font-size: 16px;
                color: $text-secondary;
                margin: $spacing-xs 0;
              }
            }
          }
          
          .answer-meta {
            display: flex;
            gap: $spacing-md;
            color: $text-tertiary;
            font-size: 13px;
            
            span {
              display: flex;
              align-items: center;
              gap: 6px;
              padding: 6px 12px;
              background: $bg-primary;
              border-radius: $radius-sm;
              transition: $transition-fast;
              
              &:hover {
                background: $primary-light;
                color: #fff;
              }
            }
            
            .el-button {
              font-weight: 600;
              transition: $transition-fast;
              
              &.el-button--warning {
                // 已点赞状态
                background: rgba(255, 193, 7, 0.1);
                color: #ffc107;
                
                .el-icon {
                  animation: bounce 0.5s ease;
                }
              }
              
              &:hover {
                transform: scale(1.05);
              }
              
              &:active {
                transform: scale(0.95);
              }
            }
          }
        }
      }
    }
  }
}

@media (max-width: 768px) {
  .question-detail {
    padding: $spacing-lg 0;
    
    .detail-container {
      .question-section,
      .answers-section .answer-list .answer-item {
        padding: $spacing-md;
        border-radius: $radius-md;
      }
      
      .question-header h1 {
        font-size: 22px;
      }
      
      .answers-section .section-header h2 {
        font-size: 20px;
      }
    }
  }
}
</style>

