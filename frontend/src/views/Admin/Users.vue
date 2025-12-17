<template>
  <div class="admin-users">
    <div class="page-header">
      <h1>用户管理</h1>
    </div>
    
    <div class="table-card">
      <div class="table-toolbar">
        <el-input v-model="searchKeyword" placeholder="搜索用户" style="width: 300px;" clearable>
          <template #append>
            <el-button icon="Search" @click="loadUsers">搜索</el-button>
          </template>
        </el-input>
        <el-select v-model="selectedRole" placeholder="角色筛选" clearable @change="loadUsers">
          <el-option label="全部" value="" />
          <el-option label="普通用户" value="USER" />
          <el-option label="医生" value="DOCTOR" />
          <el-option label="管理员" value="ADMIN" />
        </el-select>
      </div>
      
      <el-table :data="users" v-loading="loading" stripe>
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="username" label="用户名" />
        <el-table-column prop="realName" label="真实姓名" />
        <el-table-column prop="email" label="邮箱" />
        <el-table-column prop="role" label="角色">
          <template #default="{ row }">
            <el-tag v-if="row.role === 'ADMIN'" type="danger">管理员</el-tag>
            <el-tag v-else-if="row.role === 'DOCTOR'" type="success">医生</el-tag>
            <el-tag v-else type="info">普通用户</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="status" label="状态">
          <template #default="{ row }">
            <el-tag :type="row.status === 1 ? 'success' : 'danger'">
              {{ row.status === 1 ? '正常' : '禁用' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="200">
          <template #default="{ row }">
            <el-button text type="primary" size="small">编辑</el-button>
            <el-button text :type="row.status === 1 ? 'warning' : 'success'" size="small" @click="handleToggleStatus(row)">
              {{ row.status === 1 ? '禁用' : '启用' }}
            </el-button>
          </template>
        </el-table-column>
      </el-table>
      
      <el-pagination
        v-if="total > 0"
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        :total="total"
        layout="total, prev, pager, next, jumper"
        @current-change="loadUsers"
      />
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getUserList, updateUserStatus } from '@/api/admin'
import { ElMessage } from 'element-plus'

const loading = ref(false)
const searchKeyword = ref('')
const selectedRole = ref('')
const currentPage = ref(1)
const pageSize = ref(10)
const total = ref(0)
const users = ref([])

const loadUsers = async () => {
  loading.value = true
  try {
    const params = {
      page: currentPage.value,
      size: pageSize.value,
      keyword: searchKeyword.value,
      role: selectedRole.value
    }
    const res = await getUserList(params)
    users.value = res.records || []
    total.value = res.total || 0
  } catch (error) {
    ElMessage.error('加载失败')
  } finally {
    loading.value = false
  }
}

const handleToggleStatus = async (row) => {
  try {
    const newStatus = row.status === 1 ? 0 : 1
    await updateUserStatus(row.id, newStatus)
    ElMessage.success('操作成功')
    loadUsers()
  } catch (error) {
    ElMessage.error('操作失败')
  }
}

onMounted(() => {
  loadUsers()
})
</script>

<style scoped lang="scss">
.admin-users {
  .page-header {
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
    
    .table-toolbar {
      display: flex;
      gap: 15px;
      margin-bottom: 20px;
    }
  }
}
</style>

