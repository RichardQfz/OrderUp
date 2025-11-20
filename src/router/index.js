import { createRouter, createWebHistory } from 'vue-router'

const routes = [
  {
    path: '/',
    name: 'Menu',
    component: () => import('../views/CustomerMenu.vue')
  },
  {
    path: '/cart',
    name: 'Cart',
    component: () => import('../views/Cart.vue')
  },
  {
    path: '/kitchen',
    name: 'Kitchen',
    component: () => import('../views/KitchenDisplay.vue')
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

export default router
