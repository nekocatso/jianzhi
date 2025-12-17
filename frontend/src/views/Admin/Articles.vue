<template>
  <div class="admin-articles">
    <div class="page-header">
      <h1>文章管理</h1>
      <el-button type="primary" @click="handleCreate">新建文章</el-button>
    </div>
    
    <div class="table-card">
      <el-table :data="articles" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column label="缩略图" width="100">
          <template #default="{ row }">
            <img v-if="row.thumbnail" :src="getImageUrl(row.thumbnail)" 
                 style="width: 60px; height: 60px; object-fit: cover; border-radius: 4px;" />
            <div v-else style="width: 60px; height: 60px; background: #f5f7fa; border-radius: 4px; display: flex; align-items: center; justify-content: center; color: #909399;">
              <el-icon :size="24"><Document /></el-icon>
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="title" label="标题" min-width="200" show-overflow-tooltip />
        <el-table-column prop="summary" label="摘要" width="200" show-overflow-tooltip />
        <el-table-column prop="viewCount" label="浏览量" width="100" />
        <el-table-column prop="likeCount" label="点赞" width="80" />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="getStatusType(row.status)">
              {{ getStatusText(row.status) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="320">
          <template #default="{ row }">
            <el-button text type="primary" size="small" @click="handleEdit(row)">编辑</el-button>
            <el-button text type="success" size="small" v-if="row.status === 'PENDING'" @click="handleAudit(row, 'approve')">通过</el-button>
            <el-button text type="danger" size="small" v-if="row.status === 'PENDING'" @click="handleAudit(row, 'reject')">拒绝</el-button>
            <el-button text type="warning" size="small" v-if="row.status === 'PUBLISHED'" @click="handleToggleStatus(row)">下架</el-button>
            <el-button text type="success" size="small" v-if="row.status === 'DRAFT' || row.status === 'REJECTED'" @click="handleToggleStatus(row)">发布</el-button>
            <el-button text type="danger" size="small" @click="handleDelete(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
    </div>
    
    <!-- 编辑对话框 -->
    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑文章' : '新建文章'" width="70%" @close="handleDialogClose">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="标题" prop="title">
          <el-input v-model="form.title" placeholder="请输入文章标题" />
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
              <img :src="getImageUrl(form.thumbnail)" style="max-width: 300px; max-height: 200px; border-radius: 4px;" />
              <el-button text type="danger" size="small" @click="form.thumbnail = ''" style="display: block; margin-top: 5px;">
                删除图片
              </el-button>
            </div>
            <div style="margin-top: 8px; font-size: 12px; color: #909399;">
              支持jpg、png、gif格式，文件大小不超过5MB
            </div>
          </div>
        </el-form-item>
        <el-form-item label="摘要" prop="summary">
          <el-input v-model="form.summary" type="textarea" :rows="2" placeholder="请输入文章摘要" />
        </el-form-item>
        <el-form-item label="内容" prop="content">
          <el-input v-model="form.content" type="textarea" :rows="10" placeholder="请输入文章内容（支持HTML）" />
        </el-form-item>
        <el-form-item label="状态">
          <el-radio-group v-model="form.status">
            <el-radio label="DRAFT">草稿</el-radio>
            <el-radio label="PUBLISHED">发布</el-radio>
          </el-radio-group>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit" :loading="submitting">保存</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { getArticleList, deleteArticle } from '@/api/admin'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Upload, Document } from '@element-plus/icons-vue'
import { useUserStore } from '@/store/user'
import request from '@/utils/request'

const userStore = useUserStore()

const loading = ref(false)
const submitting = ref(false)
const dialogVisible = ref(false)
const isEdit = ref(false)
const articles = ref([])
const formRef = ref()

const form = reactive({
  id: null,
  title: '',
  summary: '',
  content: '',
  thumbnail: '',
  authorId: null,
  categoryId: 1, // 默认分类ID
  status: 'DRAFT'
})

const uploading = ref(false)

const rules = {
  title: [{ required: true, message: '请输入标题', trigger: 'blur' }],
  summary: [{ required: true, message: '请输入摘要', trigger: 'blur' }],
  content: [{ required: true, message: '请输入内容', trigger: 'blur' }]
}

const loadArticles = async () => {
  loading.value = true
  try {
    const res = await getArticleList({ page: 1, size: 20 })
    articles.value = res.records || []
  } catch (error) {
    ElMessage.error('加载失败')
  } finally {
    loading.value = false
  }
}

const handleCreate = () => {
  isEdit.value = false
  Object.assign(form, {
    id: null,
    title: '',
    summary: '',
    content: '',
    thumbnail: '',
    authorId: null, // 后端会自动设置
    categoryId: 1, // 默认分类
    status: 'DRAFT'
  })
  dialogVisible.value = true
}

const handleEdit = async (row) => {
  isEdit.value = true
  // 获取完整的文章数据
  try {
    const fullData = await request.get(`/article/${row.id}`)
    Object.assign(form, {
      id: fullData.id,
      title: fullData.title,
      summary: fullData.summary,
      content: fullData.content,
      thumbnail: fullData.thumbnail || '',
      authorId: fullData.authorId, // 保留作者ID
      categoryId: fullData.categoryId, // 保留分类ID
      status: fullData.status
    })
  } catch (error) {
    ElMessage.error('获取文章详情失败')
    return
  }
  dialogVisible.value = true
}

const handleDialogClose = () => {
  formRef.value?.resetFields()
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
  ElMessage.error('上传失败，请重试')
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
      if (isEdit.value) {
        await request.put(`/article/${form.id}`, form)
        ElMessage.success('更新成功')
      } else {
        await request.post('/article', form)
        ElMessage.success('创建成功')
      }
      dialogVisible.value = false
      loadArticles()
    } catch (error) {
      ElMessage.error(isEdit.value ? '更新失败' : '创建失败')
    } finally {
      submitting.value = false
    }
  })
}

const handleToggleStatus = async (row) => {
  try {
    const newStatus = row.status === 'PUBLISHED' ? 'DRAFT' : 'PUBLISHED'
    const action = newStatus === 'PUBLISHED' ? '上架' : '下架'
    
    await ElMessageBox.confirm(`确定要${action}这篇文章吗？`, '提示', {
      type: 'warning'
    })
    
    // 获取完整的文章信息
    const fullData = await request.get(`/article/${row.id}`)
    // 更新状态
    await request.put(`/article/${row.id}`, {
      ...fullData.data,
      status: newStatus
    })
    ElMessage.success(`${action}成功`)
    loadArticles()
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('操作失败')
    }
  }
}

const handleDelete = async (row) => {
  try {
    await ElMessageBox.confirm('确定要删除这篇文章吗？', '提示', {
      type: 'warning'
    })
    await deleteArticle(row.id)
    ElMessage.success('删除成功')
    loadArticles()
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('删除失败')
    }
  }
}

// 处理审核
const handleAudit = async (row, action) => {
  try {
    const isApprove = action === 'approve'
    const title = isApprove ? '审核通过' : '审核拒绝'
    const status = isApprove ? 'PUBLISHED' : 'REJECTED'
    
    let remarks = ''
    if (!isApprove) {
      const result = await ElMessageBox.prompt('请输入拒绝原因', '审核拒绝', {
        inputType: 'textarea',
        inputPlaceholder: '请详细说明拒绝原因，以便作者修改...'
      })
      remarks = result.value
    } else {
      await ElMessageBox.confirm(`确定要${title}这篇文章吗？`, '提示', {
        type: 'success'
      })
    }
    
    if (!userStore.user?.id) {
      ElMessage.error('用户信息异常，请重新登录')
      return
    }
    
    await request.post(`/article/audit/${row.id}`, {
      status: status,
      remarks: remarks,
      auditorId: userStore.user.id
    })
    
    ElMessage.success(`${title}成功`)
    loadArticles()
  } catch (error) {
    if (error !== 'cancel') {
      console.error('审核失败:', error)
      ElMessage.error(error.response?.data?.message || '操作失败，请稍后重试')
    }
  }
}

// 获取状态显示类型
const getStatusType = (status) => {
  const statusTypeMap = {
    'DRAFT': 'info',
    'PENDING': 'warning', 
    'PUBLISHED': 'success',
    'REJECTED': 'danger'
  }
  return statusTypeMap[status] || 'info'
}

// 获取状态显示文本
const getStatusText = (status) => {
  const statusTextMap = {
    'DRAFT': '草稿',
    'PENDING': '待审核',
    'PUBLISHED': '已发布', 
    'REJECTED': '审核拒绝'
  }
  return statusTextMap[status] || status
}

onMounted(() => {
  loadArticles()
})
</script>

<style lang="scss">
.upload-component {
  >>> .el-upload {
    display: inline-block;
  }
}
</style>

<style scoped lang="scss">
.admin-articles {
  .page-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 20px;
    
    h1 {
      color: #303133;
    }
  }
  
  .table-card {
    background: #fff;
    border-radius: 8px;
    padding: 20px;
    box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
  }
}
</style>

