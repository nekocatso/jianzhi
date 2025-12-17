<template>
  <div class="auth-page">
    <div class="auth-container">
      <!-- 角色选择阶段 -->
      <div class="auth-card" v-if="step === 1">
        <h2>选择注册身份</h2>
        <p class="role-desc">请选择您要注册的账户类型</p>
        
        <div class="role-cards">
          <div 
            class="role-card" 
            :class="{ active: selectedRole === 'USER' }"
            @click="selectRole('USER')"
          >
            <div class="role-icon">👨‍👩‍👧‍👦</div>
            <h3>家长用户</h3>
            <p>为孩子获取专业的健康指导</p>
            <div class="role-features">
              <span>健康知识</span>
              <span>在线咨询</span>
              <span>孩子档案</span>
            </div>
          </div>
          
          <div 
            class="role-card" 
            :class="{ active: selectedRole === 'DOCTOR' }"
            @click="selectRole('DOCTOR')"
          >
            <div class="role-icon">👩‍⚕️</div>
            <h3>医生专家</h3>
            <p>为家长提供专业医疗建议</p>
            <div class="role-features">
              <span>在线解疑</span>
              <span>专业认证</span>
              <span>文章发布</span>
            </div>
          </div>
          
        </div>
        
        <el-button 
          type="primary" 
          size="large" 
          :disabled="!selectedRole"
          @click="nextStep"
          class="next-btn"
        >
          下一步
        </el-button>
      </div>
      
      <!-- 注册信息填写阶段 -->
      <div class="auth-card" v-else-if="step === 2">
        <div class="step-header">
          <el-button text @click="prevStep" class="back-btn">
            <el-icon><ArrowLeft /></el-icon>
            返回
          </el-button>
          <h2>{{ getRoleTitle() }}</h2>
        </div>
        
        <el-form :model="registerForm" :rules="rules" ref="formRef" @submit.prevent="handleRegister">
          <!-- 基本信息 -->
          <div class="form-section">
            <h3>基本信息</h3>
            <el-form-item prop="username">
              <el-input v-model="registerForm.username" placeholder="请输入用户名" size="large">
                <template #prefix>
                  <el-icon><User /></el-icon>
                </template>
              </el-input>
            </el-form-item>
            
            <el-form-item prop="realName">
              <el-input v-model="registerForm.realName" placeholder="请输入真实姓名" size="large">
                <template #prefix>
                  <el-icon><Avatar /></el-icon>
                </template>
              </el-input>
            </el-form-item>
            
            <el-form-item prop="email">
              <el-input v-model="registerForm.email" placeholder="请输入邮箱" size="large">
                <template #prefix>
                  <el-icon><Message /></el-icon>
                </template>
              </el-input>
            </el-form-item>
            
            <el-form-item prop="phone">
              <el-input v-model="registerForm.phone" placeholder="请输入手机号" size="large">
                <template #prefix>
                  <el-icon><Phone /></el-icon>
                </template>
              </el-input>
            </el-form-item>
            
            <el-form-item prop="password">
              <el-input v-model="registerForm.password" type="password" placeholder="请输入密码" size="large">
                <template #prefix>
                  <el-icon><Lock /></el-icon>
                </template>
              </el-input>
            </el-form-item>
            
            <el-form-item prop="confirmPassword">
              <el-input v-model="registerForm.confirmPassword" type="password" placeholder="请确认密码" size="large">
                <template #prefix>
                  <el-icon><Lock /></el-icon>
                </template>
              </el-input>
            </el-form-item>
          </div>
          
          <!-- 医生专业信息 -->
          <div class="form-section" v-if="selectedRole === 'DOCTOR'">
            <h3>专业信息</h3>
            <el-form-item prop="title">
              <el-input v-model="registerForm.title" placeholder="请输入职称（如：主任医师）" size="large">
                <template #prefix>
                  <el-icon><Medal /></el-icon>
                </template>
              </el-input>
            </el-form-item>
            
            <el-form-item prop="department">
              <el-input v-model="registerForm.department" placeholder="请输入科室（如：儿科）" size="large">
                <template #prefix>
                  <el-icon><OfficeBuilding /></el-icon>
                </template>
              </el-input>
            </el-form-item>
            
            <el-form-item prop="licenseNumber">
              <el-input v-model="registerForm.licenseNumber" placeholder="请输入医师执业证号" size="large">
                <template #prefix>
                  <el-icon><Tickets /></el-icon>
                </template>
              </el-input>
            </el-form-item>
          </div>
          
          <el-form-item>
            <el-button type="primary" size="large" :loading="loading" @click="handleRegister" style="width: 100%">
              完成注册
            </el-button>
          </el-form-item>
        </el-form>
        
        <div class="auth-footer">
          已有账号？ <router-link to="/login">立即登录</router-link>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '@/store/user'
import { ElMessage } from 'element-plus'
import { 
  User, Lock, Message, Avatar, Phone, Medal, 
  OfficeBuilding, Tickets, ArrowLeft 
} from '@element-plus/icons-vue'

const router = useRouter()
const userStore = useUserStore()

const formRef = ref()
const loading = ref(false)
const step = ref(1) // 1: 角色选择, 2: 信息填写
const selectedRole = ref('')

const registerForm = reactive({
  username: '',
  realName: '',
  email: '',
  phone: '',
  password: '',
  confirmPassword: '',
  role: '',
  // 医生专业信息
  title: '',
  department: '',
  licenseNumber: ''
})

const validateConfirmPassword = (rule, value, callback) => {
  if (value !== registerForm.password) {
    callback(new Error('两次输入的密码不一致'))
  } else {
    callback()
  }
}

const rules = {
  username: [
    { required: true, message: '请输入用户名', trigger: 'blur' },
    { min: 3, max: 20, message: '用户名长度在 3 到 20 个字符', trigger: 'blur' }
  ],
  realName: [
    { required: true, message: '请输入真实姓名', trigger: 'blur' }
  ],
  email: [
    { required: true, message: '请输入邮箱', trigger: 'blur' },
    { type: 'email', message: '请输入有效的邮箱地址', trigger: 'blur' }
  ],
  phone: [
    { required: true, message: '请输入手机号', trigger: 'blur' },
    { pattern: /^1[3-9]\d{9}$/, message: '请输入有效的手机号', trigger: 'blur' }
  ],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' },
    { min: 6, max: 20, message: '密码长度在 6 到 20 个字符', trigger: 'blur' }
  ],
  confirmPassword: [
    { required: true, message: '请确认密码', trigger: 'blur' },
    { validator: validateConfirmPassword, trigger: 'blur' }
  ],
  // 医生专业信息验证
  title: [
    { required: true, message: '请输入职称', trigger: 'blur' }
  ],
  department: [
    { required: true, message: '请输入科室', trigger: 'blur' }
  ],
  licenseNumber: [
    { required: true, message: '请输入医师执业证号', trigger: 'blur' }
  ]
}

// 角色选择
const selectRole = (role) => {
  selectedRole.value = role
}

// 获取角色标题
const getRoleTitle = () => {
  const roleMap = {
    'USER': '👨‍👩‍👧‍👦 家长用户注册',
    'DOCTOR': '👩‍⚕️ 医生专家注册'
  }
  return roleMap[selectedRole.value] || '注册'
}

// 下一步
const nextStep = () => {
  if (!selectedRole.value) {
    ElMessage.warning('请选择注册身份')
    return
  }
  registerForm.role = selectedRole.value
  step.value = 2
}

// 上一步
const prevStep = () => {
  step.value = 1
}

const handleRegister = async () => {
  if (!formRef.value) return
  
  await formRef.value.validate(async (valid) => {
    if (!valid) return
    
    loading.value = true
    try {
      await userStore.register(registerForm)
      ElMessage.success('注册成功，请登录')
      router.push('/login')
    } catch (error) {
      ElMessage.error(error.message || '注册失败')
    } finally {
      loading.value = false
    }
  })
}
</script>

<style scoped lang="scss">
@import '@/styles/theme.scss';

.auth-page {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #fa709a 0%, #fee140 100%);
  position: relative;
  overflow: hidden;
  
  &::before {
    content: '';
    position: absolute;
    top: -50%;
    right: -50%;
    width: 200%;
    height: 200%;
    background: radial-gradient(circle, rgba(255,255,255,0.15) 1px, transparent 1px);
    background-size: 40px 40px;
    animation: floatReverse 25s linear infinite;
  }
  
  @keyframes floatReverse {
    0% { transform: translate(0, 0) rotate(0deg); }
    100% { transform: translate(-50px, -50px) rotate(360deg); }
  }
  
  .auth-container {
    width: 100%;
    max-width: 600px;
    padding: $spacing-lg;
    position: relative;
    z-index: 1;
    animation: fadeIn 0.8s ease;
  }
  
  .auth-card {
    background: rgba(255, 255, 255, 0.98);
    border-radius: $radius-xl;
    padding: $spacing-xxl * 1.5;
    box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
    backdrop-filter: blur(10px);
    border: 2px solid rgba(255, 255, 255, 0.5);
    max-width: 900px;
    
    h2 {
      text-align: center;
      margin-bottom: $spacing-md;
      color: $text-primary;
      font-size: 32px;
      font-weight: 700;
      position: relative;
      
      &::before {
        content: '🎯 ';
        font-size: 36px;
        display: block;
        margin-bottom: $spacing-sm;
        animation: bounce 2s ease infinite;
      }
      
      &::after {
        content: '';
        position: absolute;
        bottom: -10px;
        left: 50%;
        transform: translateX(-50%);
        width: 60px;
        height: 4px;
        background: $bg-gradient-5;
        border-radius: 2px;
      }
    }
    
    .role-desc {
      text-align: center;
      color: $text-secondary;
      font-size: 16px;
      margin-bottom: $spacing-xl;
    }
    
    .role-cards {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: $spacing-md;
      margin-bottom: $spacing-xl;
      width: 100%;
      box-sizing: border-box;
      
      .role-card {
        background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
        border-radius: $radius-lg;
        padding: $spacing-md;
        cursor: pointer;
        transition: $transition-normal;
        border: 3px solid transparent;
        text-align: center;
        box-sizing: border-box;
        min-height: 180px;
        display: flex;
        flex-direction: column;
        justify-content: center;
        
        &:hover {
          transform: translateY(-5px);
          box-shadow: $shadow-hover;
        }
        
        &.active {
          border-color: $primary-color;
          background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
          color: white;
          transform: translateY(-5px) scale(1.02);
          
          .role-icon {
            transform: scale(1.2);
          }
        }
        
        .role-icon {
          font-size: 48px;
          margin-bottom: $spacing-sm;
          transition: $transition-normal;
        }
        
        h3 {
          font-size: 20px;
          font-weight: 600;
          margin-bottom: $spacing-sm;
          color: inherit;
        }
        
        p {
          font-size: 14px;
          margin-bottom: $spacing-md;
          opacity: 0.9;
        }
        
        .role-features {
          display: flex;
          flex-wrap: nowrap;
          gap: 4px;
          justify-content: center;
          margin-top: $spacing-xs;
          
          span {
            background: rgba(255, 255, 255, 0.2);
            padding: 2px 6px;
            border-radius: 10px;
            font-size: 10px;
            font-weight: 500;
            border: 1px solid rgba(255, 255, 255, 0.3);
            transition: $transition-fast;
            white-space: nowrap;
            flex-shrink: 0;
          }
        }
        
        &.active .role-features span {
          background: rgba(255, 255, 255, 0.25);
          border-color: rgba(255, 255, 255, 0.4);
        }
      }
    }
    
    .next-btn {
      width: 100%;
      padding: $spacing-md;
      font-size: 18px;
      font-weight: 600;
      background: $bg-gradient-5;
      border: none;
      
      &:disabled {
        opacity: 0.5;
        cursor: not-allowed;
      }
      
      &:not(:disabled):hover {
        transform: translateY(-3px);
        box-shadow: $shadow-lg;
      }
    }
    
    .step-header {
      display: flex;
      align-items: center;
      margin-bottom: $spacing-lg;
      
      .back-btn {
        margin-right: $spacing-md;
        padding: $spacing-xs $spacing-sm;
        border-radius: $radius-md;
        
        &:hover {
          background: $bg-primary;
        }
      }
      
      h2 {
        margin: 0;
        font-size: 24px;
        
        &::before, &::after {
          display: none;
        }
      }
    }
    
    .form-section {
      margin-bottom: $spacing-xl;
      
      h3 {
        color: $text-primary;
        font-size: 18px;
        font-weight: 600;
        margin-bottom: $spacing-md;
        padding-bottom: $spacing-xs;
        border-bottom: 2px solid $border-light;
        
        &::before {
          content: '📝 ';
          margin-right: $spacing-xs;
        }
      }
    }
    
    :deep(.el-form) {
      .el-form-item {
        margin-bottom: $spacing-md;
        
        .el-input__wrapper, .el-select__wrapper {
          box-shadow: $shadow-sm;
          border-radius: $radius-lg;
          padding: 8px 15px;
          transition: $transition-normal;
          
          &:hover, &:focus-within {
            box-shadow: $shadow-md;
            transform: translateY(-2px);
          }
        }
        
        .el-input__prefix-inner {
          font-size: 18px;
          color: $warning-color;
        }
      }
      
      .el-button {
        width: 100%;
        padding: $spacing-md;
        font-size: 17px;
        border-radius: $radius-lg;
        font-weight: 600;
        background: $bg-gradient-5;
        border: none;
        margin-top: $spacing-md;
        
        &:hover {
          transform: translateY(-3px);
          box-shadow: $shadow-lg;
        }
      }
    }
    
    .auth-footer {
      text-align: center;
      margin-top: $spacing-lg;
      color: $text-tertiary;
      font-size: 15px;
      
      a {
        color: $warning-color;
        text-decoration: none;
        font-weight: 600;
        transition: $transition-fast;
        
        &:hover {
          color: lighten($warning-color, 10%);
          transform: scale(1.05);
          display: inline-block;
        }
      }
    }
  }
}

@media (max-width: 768px) {
  .auth-page {
    .auth-container {
      padding: $spacing-md;
    }
    
    .auth-card {
      padding: $spacing-lg;
      
      h2 {
        font-size: 26px;
      }
      
      .role-cards {
        grid-template-columns: 1fr 1fr;
        gap: $spacing-sm;
        
        .role-card {
          padding: $spacing-md;
          
          .role-icon {
            font-size: 36px;
          }
          
          h3 {
            font-size: 16px;
            margin-bottom: 6px;
          }
          
          p {
            font-size: 12px;
            margin-bottom: $spacing-sm;
          }
          
          .role-features span {
            font-size: 10px;
            padding: 2px 8px;
          }
        }
      }
      
      .step-header {
        flex-direction: column;
        align-items: flex-start;
        
        .back-btn {
          margin-bottom: $spacing-sm;
          margin-right: 0;
        }
      }
    }
  }
}
</style>

