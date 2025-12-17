import { createRouter, createWebHistory } from 'vue-router'
import { useUserStore } from '@/store/user'

const routes = [
  {
    path: '/',
    name: 'Layout',
    component: () => import('@/views/Layout.vue'),
    redirect: '/home',
    children: [
      {
        path: '/home',
        name: 'Home',
        component: () => import('@/views/Home.vue'),
        meta: { title: '首页' }
      },
      {
        path: '/knowledge',
        name: 'Knowledge',
        component: () => import('@/views/Knowledge/Index.vue'),
        meta: { title: '知识库' }
      },
      {
        path: '/knowledge/:id',
        name: 'KnowledgeDetail',
        component: () => import('@/views/Knowledge/Detail.vue'),
        meta: { title: '知识详情' }
      },
      {
        path: '/disease',
        name: 'Disease',
        component: () => import('@/views/Disease/Index.vue'),
        meta: { title: '疾病百科' }
      },
      {
        path: '/disease/:id',
        name: 'DiseaseDetail',
        component: () => import('@/views/Disease/Detail.vue'),
        meta: { title: '疾病详情' }
      },
      {
        path: '/symptom',
        name: 'Symptom',
        component: () => import('@/views/Symptom.vue'),
        meta: { title: '症状查询' }
      },
      {
        path: '/question',
        name: 'Question',
        component: () => import('@/views/Question/Index.vue'),
        meta: { title: '专家答疑' }
      },
      {
        path: '/question/:id',
        name: 'QuestionDetail',
        component: () => import('@/views/Question/Detail.vue'),
        meta: { title: '问题详情' }
      },
      {
        path: '/publish-article',
        name: 'PublishArticle',
        component: () => import('@/views/Doctor/PublishArticle.vue'),
        meta: { title: '发布文章', requiresAuth: true }
      },
      {
        path: '/doctor/my-articles',
        name: 'DoctorMyArticles',
        component: () => import('@/views/Doctor/MyArticles.vue'),
        meta: { title: '我的文章', requiresAuth: true, requiresRole: 'DOCTOR' }
      },
      {
        path: '/user',
        name: 'User',
        component: () => import('@/views/User/Index.vue'),
        meta: { title: '个人中心', requiresAuth: true },
        children: [
          {
            path: 'profile',
            name: 'UserProfile',
            component: () => import('@/views/User/Profile.vue'),
            meta: { title: '个人信息' }
          },
          {
            path: 'favorites',
            name: 'UserFavorites',
            component: () => import('@/views/User/Favorites.vue'),
            meta: { title: '我的收藏' }
          },
          {
            path: 'history',
            name: 'UserHistory',
            component: () => import('@/views/User/History.vue'),
            meta: { title: '浏览历史' }
          }
        ]
      }
    ]
  },
  {
    path: '/login',
    name: 'Login',
    component: () => import('@/views/Auth/Login.vue'),
    meta: { title: '登录' }
  },
  {
    path: '/register',
    name: 'Register',
    component: () => import('@/views/Auth/Register.vue'),
    meta: { title: '注册' }
  },
  {
    path: '/admin',
    name: 'Admin',
    component: () => import('@/views/Admin/Layout.vue'),
    redirect: '/admin/dashboard',
    meta: { title: '管理后台', requiresAuth: true, requiresRole: 'ADMIN' },
    children: [
      {
        path: 'dashboard',
        name: 'AdminDashboard',
        component: () => import('@/views/Admin/Dashboard.vue'),
        meta: { title: '数据概览' }
      },
      {
        path: 'users',
        name: 'AdminUsers',
        component: () => import('@/views/Admin/Users.vue'),
        meta: { title: '用户管理' }
      },
      {
        path: 'articles',
        name: 'AdminArticles',
        component: () => import('@/views/Admin/Articles.vue'),
        meta: { title: '文章管理' }
      },
      {
        path: 'diseases',
        name: 'AdminDiseases',
        component: () => import('@/views/Admin/Diseases.vue'),
        meta: { title: '疾病管理' }
      }
    ]
  }
]

const router = createRouter({
  history: createWebHistory(process.env.BASE_URL),
  routes
})

// 路由守卫
router.beforeEach((to, from, next) => {
  // 设置页面标题
  document.title = to.meta.title ? `${to.meta.title} - 儿童健康科普网站` : '儿童健康科普网站'
  
  // 检查是否需要登录
  if (to.meta.requiresAuth) {
    const userStore = useUserStore()
    if (!userStore.isLoggedIn) {
      next({ name: 'Login', query: { redirect: to.fullPath } })
      return
    }
    
    // 检查角色权限
    if (to.meta.requiresRole && userStore.user.role !== to.meta.requiresRole) {
      next({ name: 'Home' })
      return
    }
  }
  
  next()
})

export default router

