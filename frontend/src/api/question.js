import request from '@/utils/request'

/**
 * 分页查询问题
 */
export function getQuestionPage(params) {
  return request({
    url: '/question/page',
    method: 'get',
    params
  })
}

/**
 * 获取问题详情
 */
export function getQuestionDetail(id) {
  return request({
    url: `/question/${id}`,
    method: 'get'
  })
}

/**
 * 创建问题
 */
export function createQuestion(data) {
  return request({
    url: '/question',
    method: 'post',
    data
  })
}

/**
 * 创建回答
 */
export function createAnswer(data) {
  return request({
    url: '/question/answer',
    method: 'post',
    data
  })
}

/**
 * 设置最佳答案
 */
export function setBestAnswer(id) {
  return request({
    url: `/question/answer/best/${id}`,
    method: 'post'
  })
}

/**
 * 关闭问题
 */
export function closeQuestion(id) {
  return request({
    url: `/question/close/${id}`,
    method: 'post'
  })
}

