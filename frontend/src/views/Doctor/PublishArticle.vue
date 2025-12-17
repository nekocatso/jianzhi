<template>
  <div class="publish-article-page">
    <div class="container">
      <div class="page-header">
        <h1>发布文章</h1>
        <p>分享您的专业知识，帮助更多家长</p>
      </div>

      <el-card class="article-form-card">
        <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
          <el-form-item label="文章标题" prop="title">
            <el-input v-model="form.title" placeholder="请输入文章标题" maxlength="100" show-word-limit />
          </el-form-item>

          <el-form-item label="文章摘要" prop="summary">
            <el-input v-model="form.summary" type="textarea" :rows="3" 
                      placeholder="请输入文章摘要，简要描述文章内容" maxlength="200" show-word-limit />
          </el-form-item>

          <el-form-item label="封面图片">
            <div style="width: 100%;">
              <el-upload
                class="upload-component"
                action="/api/file/upload"
                :show-file-list="false"
                :on-success="handleUploadSuccess"
                :on-error="handleUploadError"
                :before-upload="beforeUpload"
                :headers="{ Authorization: `Bearer ${userStore.token}` }"
                accept="image/*"
              >
                <el-button type="primary" :loading="uploading">
                  <el-icon><Upload /></el-icon>
                  {{ uploading ? '上传中...' : '点击上传图片' }}
                </el-button>
              </el-upload>
              <div v-if="form.thumbnail" style="margin-top: 10px;">
                <img :src="getImageUrl(form.thumbnail)" style="max-width: 400px; max-height: 250px; border-radius: 4px;" />
                <el-button text type="danger" size="small" @click="form.thumbnail = ''" style="display: block; margin-top: 5px;">
                  删除图片
                </el-button>
              </div>
              <div style="margin-top: 8px; font-size: 12px; color: #909399;">
                建议尺寸：800x450，支持jpg、png、gif格式，文件大小不超过5MB
              </div>
            </div>
          </el-form-item>

          <el-form-item label="文章分类" prop="categoryId">
            <el-select v-model="form.categoryId" placeholder="请选择文章分类">
              <el-option label="呼吸系统" :value="1" />
              <el-option label="消化系统" :value="2" />
              <el-option label="传染病" :value="3" />
              <el-option label="皮肤科" :value="4" />
              <el-option label="五官科" :value="5" />
              <el-option label="生长发育" :value="6" />
              <el-option label="营养保健" :value="7" />
            </el-select>
          </el-form-item>

          <el-form-item label="文章内容" prop="content">
            <el-input v-model="form.content" type="textarea" :rows="15" 
                      placeholder="请输入文章内容（支持HTML格式）" />
          </el-form-item>

          <el-form-item label="发布状态">
            <el-radio-group v-model="form.status">
              <el-radio label="DRAFT">保存为草稿</el-radio>
              <el-radio label="PENDING">提交审核</el-radio>
            </el-radio-group>
          </el-form-item>

          <el-form-item>
            <el-button type="primary" @click="handleSubmit" :loading="submitting" size="large">
              {{ form.status === 'DRAFT' ? '保存草稿' : '提交审核' }}
            </el-button>
            <el-button @click="handleReset" size="large">重置</el-button>
            <el-button @click="$router.back()" size="large">返回</el-button>
          </el-form-item>
        </el-form>
      </el-card>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '@/store/user'
import { ElMessage } from 'element-plus'
import { Upload } from '@element-plus/icons-vue'
import request from '@/utils/request'

const router = useRouter()
const userStore = useUserStore()

const formRef = ref()
const uploading = ref(false)
const submitting = ref(false)

const form = reactive({
  title: '',
  summary: '',
  content: '',
  thumbnail: '',
  categoryId: 1,
  status: 'PENDING'
})

const rules = {
  title: [{ required: true, message: '请输入标题', trigger: 'blur' }],
  summary: [{ required: true, message: '请输入摘要', trigger: 'blur' }],
  content: [{ required: true, message: '请输入内容', trigger: 'blur' }],
  categoryId: [{ required: true, message: '请选择分类', trigger: 'change' }]
}

const beforeUpload = (file) => {
  const isImage = file.type.startsWith('image/')
  const isLt5M = file.size / 1024 / 1024 < 5

  if (!isImage) {
    ElMessage.error('只能上传图片文件!')
    return false
  }
  if (!isLt5M) {
    ElMessage.error('图片大小不能超过 5MB!')
    return false
  }
  uploading.value = true
  return true
}

const handleUploadSuccess = (response) => {
  uploading.value = false
  if (response.code === 200) {
    form.thumbnail = response.data.url
    ElMessage.success('上传成功')
  } else {
    ElMessage.error(response.message || '上传失败')
  }
}

const handleUploadError = () => {
  uploading.value = false
  ElMessage.error('上传失败')
}

const getImageUrl = (url) => {
  if (!url) return ''
  if (url.startsWith('http://') || url.startsWith('https://')) {
    return url
  }
  return '/api' + url
}

const handleSubmit = async () => {
  if (!formRef.value) return
  
  await formRef.value.validate(async (valid) => {
    if (!valid) return
    
    submitting.value = true
    try {
      await request.post('/article', form)
      ElMessage.success(form.status === 'DRAFT' ? '草稿已保存' : '文章已提交审核，请等待管理员审核')
      router.push('/knowledge')
    } catch (error) {
      ElMessage.error('操作失败')
    } finally {
      submitting.value = false
    }
  })
}

const handleReset = () => {
  formRef.value?.resetFields()
  form.thumbnail = ''
}
</script>

<style scoped lang="scss">
@import '@/styles/theme.scss';

.publish-article-page {
  min-height: 100vh;
  background: $bg-primary;
  padding: $spacing-xxl * 2 0;

  .container {
    max-width: 1100px;
    margin: 0 auto;
    padding: 0 $spacing-lg;
    animation: fadeIn 0.6s ease;
  }

  .page-header {
    text-align: center;
    margin-bottom: $spacing-xxl;

    h1 {
      font-size: 38px;
      color: $text-primary;
      margin-bottom: $spacing-md;
      font-weight: 700;
      position: relative;
      display: inline-block;
      
      &::before {
        content: '✍️ ';
        font-size: 42px;
      }
      
      &::after {
        content: '';
        position: absolute;
        bottom: -10px;
        left: 50%;
        transform: translateX(-50%);
        width: 80px;
        height: 4px;
        background: $bg-gradient-2;
        border-radius: 2px;
      }
    }

    p {
      font-size: 18px;
      color: $text-secondary;
      margin-top: $spacing-lg;
    }
  }

  .article-form-card {
    border-radius: $radius-xl;
    box-shadow: $shadow-lg;
    
    :deep(.el-card__body) {
      padding: $spacing-xxl * 1.5;
    }

    :deep(.el-form-item) {
      margin-bottom: $spacing-xl;
      
      .el-form-item__label {
        font-weight: 600;
        color: $text-primary;
        font-size: 16px;
      }
      
      .el-input__wrapper, .el-textarea__inner, .el-select__wrapper {
        box-shadow: $shadow-sm;
        border-radius: $radius-md;
        transition: $transition-normal;
        
        &:hover, &:focus-within {
          box-shadow: $shadow-md;
          transform: translateY(-2px);
        }
      }
      
      .el-textarea__inner {
        font-size: 15px;
        line-height: 1.8;
      }
    }

    .upload-component {
      :deep(.el-upload) {
        width: auto;
        border-radius: $radius-lg;
        transition: $transition-normal;
        
        &:hover {
          transform: scale(1.05);
          box-shadow: $shadow-md;
        }
      }
    }
    
    .el-button {
      padding: $spacing-sm $spacing-xxl;
      border-radius: $radius-lg;
      font-size: 16px;
      font-weight: 600;
      
      &.el-button--primary {
        background: $bg-gradient-2;
        border: none;
        
        &:hover {
          transform: translateY(-3px);
          box-shadow: $shadow-lg;
        }
      }
      
      &.el-button--default {
        &:hover {
          transform: translateY(-2px);
        }
      }
    }
  }
}

@media (max-width: 768px) {
  .publish-article-page {
    padding: $spacing-lg 0;
    
    .page-header h1 {
      font-size: 28px;
    }
    
    .article-form-card :deep(.el-card__body) {
      padding: $spacing-lg;
    }
  }
}
</style>

