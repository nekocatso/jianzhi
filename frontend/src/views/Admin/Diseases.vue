<template>
  <div class="admin-diseases">
    <div class="page-header">
      <h1>疾病管理</h1>
      <el-button type="primary" @click="handleCreate">新增疾病</el-button>
    </div>
    
    <div class="table-card">
      <el-table :data="diseases" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="name" label="疾病名称" width="150" />
        <el-table-column prop="alias" label="别名" width="150" show-overflow-tooltip />
        <el-table-column prop="description" label="简介" min-width="200" show-overflow-tooltip />
        <el-table-column prop="viewCount" label="浏览量" width="100" />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="row.status === 1 ? 'success' : 'info'">
              {{ row.status === 1 ? '已上架' : '已下架' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="250">
          <template #default="{ row }">
            <el-button text type="primary" size="small" @click="handleEdit(row)">编辑</el-button>
            <el-button text type="warning" size="small" v-if="row.status === 1" @click="handleToggleStatus(row)">下架</el-button>
            <el-button text type="success" size="small" v-else @click="handleToggleStatus(row)">上架</el-button>
            <el-button text type="danger" size="small" @click="handleDelete(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
    </div>
    
    <!-- 编辑对话框 -->
    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑疾病' : '新增疾病'" width="60%" @close="handleDialogClose">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="疾病名称" prop="name">
          <el-input v-model="form.name" placeholder="请输入疾病名称" />
        </el-form-item>
        <el-form-item label="别名">
          <el-input v-model="form.alias" placeholder="请输入别名，多个用逗号分隔" />
        </el-form-item>
        <el-form-item label="简介" prop="description">
          <el-input v-model="form.description" type="textarea" :rows="3" placeholder="请输入疾病简介" />
        </el-form-item>
        <el-form-item label="症状">
          <el-input v-model="form.symptoms" type="textarea" :rows="2" placeholder="请输入症状，多个用逗号分隔" />
        </el-form-item>
        <el-form-item label="病因">
          <el-input v-model="form.causes" type="textarea" :rows="2" placeholder="请输入病因" />
        </el-form-item>
        <el-form-item label="预防措施">
          <el-input v-model="form.prevention" type="textarea" :rows="2" placeholder="请输入预防措施" />
        </el-form-item>
        <el-form-item label="治疗方案">
          <el-input v-model="form.treatment" type="textarea" :rows="3" placeholder="请输入治疗方案" />
        </el-form-item>
        <el-form-item label="状态">
          <el-radio-group v-model="form.status">
            <el-radio :label="0">下架</el-radio>
            <el-radio :label="1">上架</el-radio>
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
import { getDiseaseList, deleteDisease } from '@/api/admin'
import { ElMessage, ElMessageBox } from 'element-plus'
import request from '@/utils/request'

const loading = ref(false)
const submitting = ref(false)
const dialogVisible = ref(false)
const isEdit = ref(false)
const diseases = ref([])
const formRef = ref()

const form = reactive({
  id: null,
  name: '',
  alias: '',
  description: '',
  symptoms: '',
  causes: '',
  prevention: '',
  treatment: '',
  status: 1
})

const rules = {
  name: [{ required: true, message: '请输入疾病名称', trigger: 'blur' }],
  description: [{ required: true, message: '请输入疾病简介', trigger: 'blur' }]
}

const loadDiseases = async () => {
  loading.value = true
  try {
    const res = await getDiseaseList({ page: 1, size: 20 })
    diseases.value = res.records || []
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
    name: '',
    alias: '',
    description: '',
    symptoms: '',
    causes: '',
    prevention: '',
    treatment: '',
    status: 1
  })
  dialogVisible.value = true
}

const handleEdit = (row) => {
  isEdit.value = true
  Object.assign(form, {
    id: row.id,
    name: row.name,
    alias: row.alias || '',
    description: row.description || '',
    symptoms: row.symptoms || '',
    causes: row.causes || '',
    prevention: row.prevention || '',
    treatment: row.treatment || '',
    status: row.status
  })
  dialogVisible.value = true
}

const handleDialogClose = () => {
  formRef.value?.resetFields()
}

const handleSubmit = async () => {
  if (!formRef.value) return
  
  await formRef.value.validate(async (valid) => {
    if (!valid) return
    
    submitting.value = true
    try {
      if (isEdit.value) {
        await request.put(`/disease/${form.id}`, form)
        ElMessage.success('更新成功')
      } else {
        await request.post('/disease', form)
        ElMessage.success('创建成功')
      }
      dialogVisible.value = false
      loadDiseases()
    } catch (error) {
      ElMessage.error(isEdit.value ? '更新失败' : '创建失败')
    } finally {
      submitting.value = false
    }
  })
}

const handleToggleStatus = async (row) => {
  try {
    const newStatus = row.status === 1 ? 0 : 1
    const action = newStatus === 1 ? '上架' : '下架'
    
    await ElMessageBox.confirm(`确定要${action}这个疾病吗？`, '提示', {
      type: 'warning'
    })
    
    // 获取完整的疾病信息
    const fullData = await request.get(`/disease/${row.id}`)
    // 更新状态
    await request.put(`/disease/${row.id}`, {
      ...fullData.data,
      status: newStatus
    })
    ElMessage.success(`${action}成功`)
    loadDiseases()
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('操作失败')
    }
  }
}

const handleDelete = async (row) => {
  try {
    await ElMessageBox.confirm('确定要删除这个疾病吗？', '提示', {
      type: 'warning'
    })
    await deleteDisease(row.id)
    ElMessage.success('删除成功')
    loadDiseases()
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('删除失败')
    }
  }
}

onMounted(() => {
  loadDiseases()
})
</script>

<style scoped lang="scss">
.admin-diseases {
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

