import request from '@/utils/request'

/**
 * 获取浏览历史
 */
export function getUserHistory(targetType = '') {
  return request({
    url: '/history/list',
    method: 'get',
    params: { targetType }
  })
}

/**
 * 清空浏览历史
 */
export function clearHistory(targetType = '') {
  return request({
    url: '/history/clear',
    method: 'delete',
    params: { targetType }
  })
}

/**
 * 删除单条历史记录
 */
export function deleteHistory(id) {
  return request({
    url: `/history/${id}`,
    method: 'delete'
  })
}

