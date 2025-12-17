import request from '@/utils/request'

// 用户管理
export function getUserList(params) {
  return request({
    url: '/user/page',
    method: 'get',
    params
  })
}

export function updateUserStatus(userId, status) {
  return request({
    url: `/user/${userId}/status`,
    method: 'put',
    data: { status }
  })
}

// 文章管理
export function getArticleList(params) {
  return request({
    url: '/article/page',
    method: 'get',
    params
  })
}

export function deleteArticle(id) {
  return request({
    url: `/article/${id}`,
    method: 'delete'
  })
}

// 疾病管理
export function getDiseaseList(params) {
  return request({
    url: '/disease/admin/page',
    method: 'get',
    params
  })
}

export function deleteDisease(id) {
  return request({
    url: `/disease/${id}`,
    method: 'delete'
  })
}

