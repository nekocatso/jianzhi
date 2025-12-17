<template>
  <div class="user-profile">
    <h2>个人信息</h2>
    
    <!-- 头像上传区域 -->
    <div class="avatar-section">
      <div class="avatar-preview">
        <el-avatar :size="120" :src="avatarUrl || undefined">
          {{ profileForm.username?.charAt(0) || 'U' }}
        </el-avatar>
      </div>
      <div class="avatar-upload">
        <el-upload
          class="avatar-uploader"
          name="file"
          :action="uploadAction"
          :headers="uploadHeaders"
          :show-file-list="false"
          :on-success="handleAvatarSuccess"
          :on-error="handleAvatarError"
          :before-upload="beforeAvatarUpload"
          accept="image/*"
        >
          <el-button type="primary">
            <el-icon><Upload /></el-icon>
            <span>上传头像</span>
          </el-button>
        </el-upload>
        <div class="upload-tips">
          <p>支持 JPG、PNG 格式，文件不超过 2MB</p>
        </div>
      </div>
    </div>
    
    <el-divider />
    
    <el-form :model="profileForm" :rules="rules" ref="formRef" label-width="100px">
      <el-form-item label="用户名">
        <el-input v-model="profileForm.username" disabled />
      </el-form-item>
      <el-form-item label="真实姓名" prop="realName">
        <el-input v-model="profileForm.realName" />
      </el-form-item>
      <el-form-item label="邮箱" prop="email">
        <el-input v-model="profileForm.email" />
      </el-form-item>
      <el-form-item label="手机号" prop="phone">
        <el-input v-model="profileForm.phone" />
      </el-form-item>
      <el-form-item label="个人简介">
        <el-input v-model="profileForm.introduction" type="textarea" :rows="4" />
      </el-form-item>
      
      <!-- 家长角色的孩子信息 -->
      <template v-if="isParent">
        <el-divider content-position="left">
          <span class="divider-text">👶 孩子信息</span>
        </el-divider>
        
        <el-form-item label="孩子姓名" prop="childName">
          <el-input v-model="profileForm.childName" placeholder="请输入孩子姓名" />
        </el-form-item>
        
        <el-form-item label="孩子性别">
          <el-radio-group v-model="profileForm.childGender">
            <el-radio label="男">男孩 👦</el-radio>
            <el-radio label="女">女孩 👧</el-radio>
          </el-radio-group>
        </el-form-item>
        
        <el-form-item label="出生日期" prop="childBirthDate">
          <el-date-picker
            v-model="profileForm.childBirthDate"
            type="date"
            placeholder="选择孩子出生日期"
            format="YYYY-MM-DD"
            value-format="YYYY-MM-DD"
            :disabledDate="disabledDate"
            style="width: 100%"
          />
        </el-form-item>
        
        <el-form-item label="当前年龄" v-if="childAge">
          <el-tag type="success" size="large">{{ childAge }}</el-tag>
        </el-form-item>
        
        <el-form-item label="过敏史">
          <el-input 
            v-model="profileForm.childAllergies" 
            type="textarea" 
            :rows="3"
            placeholder="如：花粉过敏、食物过敏、药物过敏等（无则填写'无'）" 
          />
        </el-form-item>
        
        <el-form-item label="既往病史">
          <el-input 
            v-model="profileForm.childMedicalHistory" 
            type="textarea" 
            :rows="3"
            placeholder="如：先天性疾病、手术史、住院史等（无则填写'无'）" 
          />
        </el-form-item>
        
        <el-form-item label="疫苗接种">
          <el-select 
            v-model="profileForm.vaccinationStatus" 
            placeholder="请选择疫苗接种情况"
            style="width: 100%"
          >
            <el-option label="按时接种" value="complete" />
            <el-option label="部分接种" value="partial" />
            <el-option label="延迟接种" value="delayed" />
            <el-option label="未接种" value="none" />
          </el-select>
        </el-form-item>
      </template>
      
      <!-- 医生角色的专业信息 -->
      <template v-if="isDoctor">
        <el-divider content-position="left">
          <span class="divider-text">👩‍⚕️ 专业信息</span>
        </el-divider>
        
        <el-form-item label="职称" prop="title">
          <el-input v-model="profileForm.title" placeholder="如：主任医师、副主任医师" />
        </el-form-item>
        
        <el-form-item label="科室" prop="department">
          <el-input v-model="profileForm.department" placeholder="如：儿科、儿童内科" />
        </el-form-item>
        
        <el-form-item label="执业证号" prop="licenseNumber">
          <el-input v-model="profileForm.licenseNumber" placeholder="医师执业证书编号" />
        </el-form-item>
        
        <el-form-item label="专业特长">
          <el-input 
            v-model="profileForm.specialties" 
            type="textarea" 
            :rows="3"
            placeholder="请详细描述您的专业特长和擅长领域" 
          />
        </el-form-item>
      </template>
      
      <el-form-item>
        <el-button type="primary" @click="handleSave" :loading="loading">保存修改</el-button>
      </el-form-item>
    </el-form>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted, computed } from 'vue'
import { useUserStore } from '@/store/user'
import { ElMessage } from 'element-plus'
import { Upload } from '@element-plus/icons-vue'
import request from '@/utils/request'

const userStore = useUserStore()
const formRef = ref()
const loading = ref(false)
const avatarUrl = ref('')

// 上传配置
const uploadAction = computed(() => {
  // 直接使用后端API地址
  return 'http://localhost:8080/api/file/upload'
})

const uploadHeaders = computed(() => {
  const token = localStorage.getItem('token')
  return {
    'Authorization': token ? `Bearer ${token}` : ''
  }
})

const profileForm = reactive({
  username: '',
  realName: '',
  email: '',
  phone: '',
  introduction: '',
  avatar: '',
  // 孩子信息（家长角色）
  childName: '',
  childGender: '',
  childBirthDate: '',
  childAllergies: '',
  childMedicalHistory: '',
  vaccinationStatus: '',
  // 专业信息（医生角色）
  title: '',
  department: '',
  licenseNumber: '',
  specialties: ''
})

// 角色检测
const isParent = computed(() => {
  return !userStore.user?.role || userStore.user?.role === 'USER'
})

const isDoctor = computed(() => {
  return userStore.user?.role === 'DOCTOR'
})

// 计算孩子年龄
const childAge = computed(() => {
  if (!profileForm.childBirthDate) return ''
  
  const birthDate = new Date(profileForm.childBirthDate)
  const today = new Date()
  let years = today.getFullYear() - birthDate.getFullYear()
  let months = today.getMonth() - birthDate.getMonth()
  let days = today.getDate() - birthDate.getDate()
  
  if (days < 0) {
    months--
    days += new Date(today.getFullYear(), today.getMonth(), 0).getDate()
  }
  
  if (months < 0) {
    years--
    months += 12
  }
  
  if (years > 0) {
    return months > 0 ? `${years}岁${months}个月` : `${years}岁`
  } else if (months > 0) {
    return days > 0 ? `${months}个月${days}天` : `${months}个月`
  } else {
    return `${days}天`
  }
})

// 禁用未来日期
const disabledDate = (time) => {
  return time.getTime() > Date.now()
}

const rules = {
  email: [
    { type: 'email', message: '请输入有效的邮箱地址', trigger: 'blur' }
  ]
}

// 获取图片完整URL
const getImageUrl = (url) => {
  if (!url) return ''
  // 如果是完整的http/https URL，直接返回
  if (url.startsWith('http://') || url.startsWith('https://')) {
    return url
  }
  // 如果是相对路径，拼接后端服务器地址
  // 注意：前端开发服务器是3000端口，后端API是8080端口
  return 'http://localhost:8080/api' + url
}

const loadUserInfo = () => {
  const user = userStore.user
  if (!user) {
    ElMessage.warning('请先登录')
    return
  }
  Object.assign(profileForm, {
    username: user.username,
    realName: user.realName || '',
    email: user.email || '',
    phone: user.phone || '',
    introduction: user.introduction || '',
    avatar: user.avatar || '',
    // 孩子信息
    childName: user.childName || '',
    childGender: user.childGender || '',
    childBirthDate: user.childBirthDate || '',
    childAllergies: user.childAllergies || '',
    childMedicalHistory: user.childMedicalHistory || '',
    vaccinationStatus: user.vaccinationStatus || '',
    // 医生专业信息
    title: user.title || '',
    department: user.department || '',
    licenseNumber: user.licenseNumber || '',
    specialties: user.specialties || ''
  })
  avatarUrl.value = getImageUrl(user.avatar)
}

// 头像上传成功
const handleAvatarSuccess = async (response) => {
  console.log('✅ 上传响应:', response)
  
  // Element Plus Upload组件会直接传递后端返回的原始响应
  if (response && response.code === 200) {
    const imageUrl = response.data.url
    console.log('📸 图片URL:', imageUrl)
    console.log('🖼️ 完整图片URL:', getImageUrl(imageUrl))
    
    avatarUrl.value = getImageUrl(imageUrl)
    profileForm.avatar = imageUrl
    
    // 自动保存到数据库
    try {
      const userId = userStore.user?.id
      console.log('👤 用户ID:', userId)
      console.log('💾 准备保存头像到数据库...')
      
      if (userId) {
        const updateData = { avatar: imageUrl }
        console.log('📤 更新数据:', updateData)
        
        // request工具会自动处理响应，无需再判断code
        await request.put(`/user/${userId}`, updateData)
        console.log('✅ 头像保存成功')
        
        // 更新用户store中的头像
        userStore.user.avatar = imageUrl
        ElMessage.success('头像上传并保存成功！')
      } else {
        console.error('❌ 用户ID为空')
        ElMessage.error('用户信息获取失败')
      }
    } catch (error) {
      console.error('❌ 保存头像失败:', error)
      console.error('错误详情:', error.response || error.message)
      ElMessage.warning('头像上传成功，但保存失败，请点击保存按钮')
    }
  } else {
    console.error('❌ 上传失败，响应:', response)
    ElMessage.error(response?.message || '头像上传失败')
  }
}

// 头像上传错误
const handleAvatarError = (error) => {
  console.error('上传错误:', error)
  ElMessage.error('头像上传失败，请重试')
}

// 头像上传前的校验
const beforeAvatarUpload = (file) => {
  console.log('准备上传文件:', file.name, file.type, file.size)
  console.log('上传URL:', uploadAction.value)
  console.log('上传请求头:', uploadHeaders.value)
  
  const isImage = file.type.startsWith('image/')
  const isLt2M = file.size / 1024 / 1024 < 2
  
  if (!isImage) {
    ElMessage.error('只能上传图片文件！')
    return false
  }
  if (!isLt2M) {
    ElMessage.error('图片大小不能超过 2MB！')
    return false
  }
  
  ElMessage.info('正在上传...')
  return true
}

const handleSave = async () => {
  if (!formRef.value) return
  
  await formRef.value.validate(async (valid) => {
    if (!valid) return
    
    loading.value = true
    try {
      const userId = userStore.user?.id
      if (!userId) {
        ElMessage.error('用户信息获取失败')
        return
      }
      
      console.log('💾 保存用户信息:', profileForm)
      
      // 调用更新接口 - request工具已经处理了响应，直接返回data
      await request.put(`/user/${userId}`, profileForm)
      
      // 更新 store 中的用户信息
      Object.assign(userStore.user, profileForm)
      ElMessage.success('保存成功')
    } catch (error) {
      console.error('保存失败:', error)
      ElMessage.error('保存失败')
    } finally {
      loading.value = false
    }
  })
}

onMounted(() => {
  loadUserInfo()
})
</script>

<style scoped lang="scss">
@import '@/styles/theme.scss';

.user-profile {
  animation: fadeIn 0.6s ease;
  
  h2 {
    margin-bottom: $spacing-xl;
    color: $text-primary;
    font-size: 28px;
    font-weight: 700;
    padding-bottom: $spacing-md;
    border-bottom: 3px solid $border-light;
    position: relative;
    
    &::before {
      content: '👤 ';
      font-size: 32px;
    }
    
    &::after {
      content: '';
      position: absolute;
      bottom: -3px;
      left: 0;
      width: 80px;
      height: 3px;
      background: $primary-gradient;
      border-radius: 2px;
    }
  }
  
  .avatar-section {
    display: flex;
    align-items: center;
    gap: $spacing-xxl;
    margin-bottom: $spacing-xl;
    padding: $spacing-xl;
    background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
    border-radius: $radius-xl;
    animation: fadeIn 0.8s ease 0.2s both;
    
    .avatar-preview {
      .el-avatar {
        border: 4px solid #fff;
        box-shadow: $shadow-lg;
        transition: $transition-normal;
        
        &:hover {
          transform: scale(1.05) rotate(5deg);
          box-shadow: 0 8px 30px rgba(0, 0, 0, 0.2);
        }
      }
    }
    
    .avatar-upload {
      flex: 1;
      
      .avatar-uploader {
        :deep(.el-upload) {
          display: inline-block;
          cursor: pointer;
          
          .el-button {
            padding: $spacing-sm $spacing-xl;
            border-radius: $radius-lg;
            font-weight: 600;
            background: $bg-gradient-3;
            border: none;
            font-size: 16px;
            cursor: pointer;
            pointer-events: auto;
            
            &:hover {
              transform: translateY(-3px);
              box-shadow: $shadow-md;
            }
          }
        }
      }
      
      .upload-tips {
        margin-top: $spacing-sm;
        
        p {
          color: $text-tertiary;
          font-size: 13px;
          line-height: 1.6;
          
          &::before {
            content: '💡 ';
            margin-right: 4px;
          }
        }
      }
    }
  }
  
  :deep(.el-divider) {
    margin: $spacing-xl 0;
    border-top: 2px dashed $border-light;
    
    .divider-text {
      background: $bg-primary;
      padding: 0 $spacing-md;
      color: $primary-color;
      font-weight: 600;
      font-size: 16px;
    }
  }
  
  .el-form {
    max-width: 700px;
    
    :deep(.el-form-item) {
      margin-bottom: $spacing-lg;
      
      .el-form-item__label {
        font-weight: 600;
        color: $text-primary;
      }
      
      .el-input__wrapper, .el-select__wrapper {
        box-shadow: $shadow-sm;
        border-radius: $radius-md;
        transition: $transition-normal;
        
        &:hover {
          box-shadow: $shadow-md;
        }
      }
    }
    
    .el-button {
      padding: $spacing-sm $spacing-xxl;
      border-radius: $radius-lg;
      font-weight: 600;
      
      &.el-button--primary {
        background: $primary-gradient;
        border: none;
        
        &:hover {
          transform: translateY(-2px);
          box-shadow: $shadow-md;
        }
      }
    }
  }
}

@media (max-width: 768px) {
  .user-profile {
    .avatar-section {
      flex-direction: column;
      text-align: center;
      
      .avatar-upload {
        width: 100%;
        
        .avatar-uploader :deep(.el-upload .el-button) {
          width: 100%;
        }
      }
    }
  }
}
</style>

