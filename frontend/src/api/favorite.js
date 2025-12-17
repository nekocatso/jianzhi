import request from '@/utils/request'

/**
 * 检查是否已收藏
 */
export function checkFavorite(targetType, targetId) {
  return request({
    url: '/favorite/check',
    method: 'get',
    params: { targetType, targetId }
  })
}

/**
 * 添加收藏
 */
export function addFavorite(targetType, targetId) {
  return request({
    url: '/favorite',
    method: 'post',
    data: { targetType, targetId }
  })
}

/**
 * 取消收藏
 */
export function removeFavorite(targetType, targetId) {
  return request({
    url: '/favorite',
    method: 'delete',
    params: { targetType, targetId }
  })
}

/**
 * 获取用户收藏列表
 */
export function getUserFavorites(targetType) {
  return request({
    url: '/favorite/list',
    method: 'get',
    params: { targetType }
  })
}

