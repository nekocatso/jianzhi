import request from '@/utils/request'

/**
 * 分页查询文章
 */
export function getArticlePage(params) {
  return request({
    url: '/article/page',
    method: 'get',
    params
  })
}

/**
 * 获取文章详情
 */
export function getArticleDetail(id) {
  return request({
    url: `/article/${id}`,
    method: 'get'
  })
}

/**
 * 创建文章
 */
export function createArticle(data) {
  return request({
    url: '/article',
    method: 'post',
    data
  })
}

/**
 * 更新文章
 */
export function updateArticle(id, data) {
  return request({
    url: `/article/${id}`,
    method: 'put',
    data
  })
}

/**
 * 删除文章
 */
export function deleteArticle(id) {
  return request({
    url: `/article/${id}`,
    method: 'delete'
  })
}

/**
 * 获取推荐文章
 */
export function getFeaturedArticles(limit = 10) {
  return request({
    url: '/article/featured',
    method: 'get',
    params: { limit }
  })
}

/**
 * 获取热门文章
 */
export function getHotArticles(limit = 10) {
  return request({
    url: '/article/hot',
    method: 'get',
    params: { limit }
  })
}

/**
 * 获取推荐文章（基于用户历史）
 */
export function getRecommendedArticles(userId, limit = 10) {
  return request({
    url: '/article/recommended',
    method: 'get',
    params: { userId, limit }
  })
}

