<template>
  <div class="question-page">
    <div class="container">
      <div class="page-header">
        <div class="header-content">
          <h1>专家答疑</h1>
          <p>专业医生为您解答儿童健康问题</p>
        </div>
        <div class="expert-consultation">
          <div class="consultation-card">
            <div class="consultation-icon">
              <el-icon :size="32"><UserFilled /></el-icon>
            </div>
            <div class="consultation-info" v-if="!isDoctor">
              <h3>在线咨询</h3>
              <p>专业儿科医生 24小时在线</p>
            </div>
            <div class="consultation-info" v-else>
              <h3>在线解疑</h3>
              <p>{{ pendingQuestionsCount }}个问题待回答</p>
            </div>
            <el-button v-if="!isDoctor" type="primary" size="large" @click="showAskDialog = true">
              <el-icon><EditPen /></el-icon>
              立即咨询
            </el-button>
            <el-button v-else type="primary" size="large" @click="goToAnswerQuestion">
              <el-icon><ChatDotSquare /></el-icon>
              开始解疑
            </el-button>
          </div>
        </div>
      </div>
      
      <div class="question-list" v-loading="loading">
        <div class="question-item" v-for="question in questions" :key="question.id"
             @click="$router.push(`/question/${question.id}`)">
          <div class="question-header">
            <h3>{{ question.title }}</h3>
            <el-tag :type="question.status === 'ANSWERED' ? 'success' : 'info'">
              {{ question.status === 'ANSWERED' ? '已回答' : '待回答' }}
            </el-tag>
          </div>
          <p class="ellipsis-2">{{ question.content }}</p>
          <div class="question-meta">
            <span><el-icon><User /></el-icon> {{ question.user?.username || '匿名用户' }}</span>
            <span><el-icon><View /></el-icon> {{ question.viewCount }} 次浏览</span>
            <span><el-icon><Clock /></el-icon> {{ question.createdAt }}</span>
          </div>
        </div>
      </div>
      
      <el-pagination
        v-if="total > 0"
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        :total="total"
        layout="total, prev, pager, next"
        @current-change="loadQuestions"
      />
    </div>
    
    <!-- 提问对话框 -->
    <el-dialog v-model="showAskDialog" title="我要提问" width="600px">
      <el-form :model="questionForm" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="问题标题" prop="title">
          <el-input v-model="questionForm.title" placeholder="请简要描述您的问题" />
        </el-form-item>
        <el-form-item label="问题详情" prop="content">
          <el-input v-model="questionForm.content" type="textarea" :rows="6"
                    placeholder="请详细描述孩子的症状和情况" />
        </el-form-item>
        <el-form-item label="孩子年龄" prop="childAge">
          <el-input v-model="questionForm.childAge" placeholder="例如：3岁" />
        </el-form-item>
        <el-form-item label="匿名提问">
          <el-switch v-model="questionForm.isAnonymous" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="showAskDialog = false">取消</el-button>
        <el-button type="primary" @click="handleAsk" :loading="submitting">提交问题</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted, computed } from 'vue'
import { useRouter } from 'vue-router'
import { getQuestionPage, createQuestion } from '@/api/question'
import { useUserStore } from '@/store/user'
import { ElMessage } from 'element-plus'
import { User, View, Clock, UserFilled, EditPen, ChatDotSquare } from '@element-plus/icons-vue'

const router = useRouter()
const userStore = useUserStore()
const loading = ref(false)
const submitting = ref(false)
const showAskDialog = ref(false)
const currentPage = ref(1)
const pageSize = ref(10)
const total = ref(0)
const questions = ref([])
const formRef = ref()
const pendingQuestionsCount = ref(0)

// 检查是否为医生角色
const isDoctor = computed(() => {
  return userStore.user?.role === 'DOCTOR'
})

const questionForm = reactive({
  title: '',
  content: '',
  childAge: '',
  isAnonymous: false
})

const rules = {
  title: [{ required: true, message: '请输入问题标题', trigger: 'blur' }],
  content: [{ required: true, message: '请详细描述问题', trigger: 'blur' }]
}

const loadQuestions = async () => {
  loading.value = true
  try {
    const result = await getQuestionPage({
      current: currentPage.value,
      size: pageSize.value
    })
    questions.value = result.records
    total.value = result.total
    
    // 如果是医生，统计待回答问题数量
    if (isDoctor.value) {
      pendingQuestionsCount.value = questions.value.filter(q => q.status !== 'ANSWERED').length
    }
  } catch (error) {
    console.error('加载问题失败:', error)
  } finally {
    loading.value = false
  }
}

const handleAsk = async () => {
  if (!userStore.isLoggedIn) {
    ElMessage.warning('请先登录')
    return
  }
  
  if (!formRef.value) return
  
  await formRef.value.validate(async (valid) => {
    if (!valid) return
    
    submitting.value = true
    try {
      await createQuestion({
        ...questionForm,
        userId: userStore.user.id,
        isAnonymous: questionForm.isAnonymous ? 1 : 0
      })
      ElMessage.success('提问成功')
      showAskDialog.value = false
      Object.assign(questionForm, { title: '', content: '', childAge: '', isAnonymous: false })
      loadQuestions()
    } catch (error) {
      ElMessage.error('提问失败')
    } finally {
      submitting.value = false
    }
  })
}

// 医生点击开始解疑时的处理
const goToAnswerQuestion = () => {
  // 查找第一个待回答的问题
  const pendingQuestion = questions.value.find(q => q.status !== 'ANSWERED')
  
  if (pendingQuestion) {
    // 跳转到该问题的详情页
    router.push(`/question/${pendingQuestion.id}`)
  } else {
    ElMessage.info('暂无待回答的问题')
  }
}

onMounted(() => {
  loadQuestions()
})
</script>

<style scoped lang="scss">
@import '@/styles/theme.scss';

.question-page {
  min-height: 100vh;
  background: $bg-primary;
  padding: $spacing-xxl 0;
  
  .page-header {
    margin-bottom: $spacing-xxl;
    animation: fadeIn 0.6s ease;
    display: grid;
    grid-template-columns: 1fr auto;
    gap: $spacing-xl;
    align-items: center;
    
    .header-content {
      text-align: left;
      
      h1 {
        font-size: 42px;
        color: $text-primary;
        margin-bottom: $spacing-md;
        font-weight: 700;
        
        &::before {
          content: '💬 ';
          font-size: 48px;
        }
      }
      
      p {
        color: $text-secondary;
        font-size: 18px;
        margin: 0;
      }
    }
    
    .expert-consultation {
      .consultation-card {
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        border-radius: $radius-xl;
        padding: $spacing-lg;
        display: flex;
        align-items: center;
        gap: $spacing-md;
        color: white;
        box-shadow: $shadow-lg;
        transition: $transition-normal;
        
        &:hover {
          transform: translateY(-5px);
          box-shadow: 0 15px 40px rgba(102, 126, 234, 0.3);
        }
        
        .consultation-icon {
          width: 60px;
          height: 60px;
          background: rgba(255, 255, 255, 0.2);
          border-radius: $radius-lg;
          display: flex;
          align-items: center;
          justify-content: center;
          backdrop-filter: blur(10px);
        }
        
        .consultation-info {
          flex: 1;
          
          h3 {
            font-size: 18px;
            font-weight: 600;
            margin: 0 0 4px 0;
          }
          
          p {
            font-size: 14px;
            opacity: 0.9;
            margin: 0;
          }
        }
        
        .el-button {
          padding: 12px 24px;
          font-size: 16px;
          border-radius: $radius-lg;
          font-weight: 600;
          background: rgba(255, 255, 255, 0.95);
          color: #667eea;
          border: none;
          display: flex;
          align-items: center;
          gap: 6px;
          
          &:hover {
            background: white;
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.1);
          }
        }
      }
    }
  }
  
  @media (max-width: 992px) {
    .page-header {
      grid-template-columns: 1fr;
      gap: $spacing-lg;
      text-align: center;
      
      .header-content {
        text-align: center;
      }
      
      .expert-consultation .consultation-card {
        flex-direction: column;
        text-align: center;
        gap: $spacing-sm;
        
        .consultation-info h3 {
          margin-bottom: $spacing-xs;
        }
      }
    }
  }
  
  .question-list {
    margin-bottom: $spacing-xl;
    
    .question-item {
      background: #fff;
      border-radius: $radius-lg;
      padding: $spacing-lg;
      margin-bottom: $spacing-md;
      cursor: pointer;
      transition: $transition-normal;
      box-shadow: $shadow-card;
      position: relative;
      border-left: 4px solid transparent;
      
      &:hover {
        transform: translateX(12px);
        box-shadow: $shadow-hover;
        border-left-color: $primary-color;
      }
      
      .question-header {
        display: flex;
        justify-content: space-between;
        align-items: flex-start;
        margin-bottom: $spacing-sm;
        gap: $spacing-md;
        
        h3 {
          font-size: 19px;
          color: $text-primary;
          flex: 1;
          font-weight: 600;
          line-height: 1.5;
          transition: $transition-fast;
          
          &:hover {
            color: $primary-color;
          }
        }
        
        .el-tag {
          flex-shrink: 0;
          border-radius: $radius-sm;
          font-weight: 500;
          border: none;
          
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
      
      p {
        color: $text-secondary;
        line-height: 1.7;
        margin-bottom: $spacing-md;
        display: -webkit-box;
        -webkit-box-orient: vertical;
        -webkit-line-clamp: 2;
        overflow: hidden;
      }
      
      .question-meta {
        display: flex;
        gap: $spacing-lg;
        color: $text-tertiary;
        font-size: 13px;
        flex-wrap: wrap;
        
        span {
          display: flex;
          align-items: center;
          gap: 5px;
          padding: 4px 10px;
          background: $bg-primary;
          border-radius: $radius-sm;
          transition: $transition-fast;
          
          &:hover {
            background: $primary-light;
            color: #fff;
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
      &.is-active {
        background: $bg-gradient-2;
      }
    }
  }
  
  :deep(.el-dialog) {
    border-radius: $radius-xl;
    
    .el-dialog__header {
      background: $bg-gradient-2;
      color: #fff;
      border-radius: $radius-xl $radius-xl 0 0;
    }
  }
}

@media (max-width: 768px) {
  .question-page {
    padding: $spacing-lg 0;
    
    .page-header h1 {
      font-size: 32px;
    }
  }
}
</style>

