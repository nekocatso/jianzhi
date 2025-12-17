import request from '@/utils/request'

/**
 * 分页查询疾病
 */
export function getDiseasePage(params) {
  return request({
    url: '/disease/page',
    method: 'get',
    params
  })
}

/**
 * 获取疾病详情
 */
export function getDiseaseDetail(id) {
  return request({
    url: `/disease/${id}`,
    method: 'get'
  })
}

/**
 * 根据症状查询相关疾病
 */
export function getDiseasesBySymptoms(symptomIds) {
  return request({
    url: '/disease/by-symptoms',
    method: 'post',
    data: symptomIds
  })
}

/**
 * 创建疾病
 */
export function createDisease(data) {
  return request({
    url: '/disease',
    method: 'post',
    data
  })
}

/**
 * 更新疾病
 */
export function updateDisease(id, data) {
  return request({
    url: `/disease/${id}`,
    method: 'put',
    data
  })
}

/**
 * 删除疾病
 */
export function deleteDisease(id) {
  return request({
    url: `/disease/${id}`,
    method: 'delete'
  })
}

