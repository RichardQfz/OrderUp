import { createI18n } from 'vue-i18n'

const messages = {
  en: {
    nav: {
      menu: 'Menu',
      cart: 'Cart',
      kitchen: 'Kitchen'
    },
    menu: {
      title: 'Our Menu',
      addToCart: 'Add to Cart',
      outOfStock: 'Out of Stock',
      category: {
        all: 'All',
        mains: 'Mains',
        sides: 'Sides',
        drinks: 'Drinks',
        combos: 'Combo Meals'
      }
    },
    cart: {
      title: 'Your Order',
      empty: 'Your cart is empty',
      customerName: 'Your Name',
      namePlaceholder: 'Enter your name for pickup',
      nameRequired: 'Name is required',
      total: 'Total',
      placeOrder: 'Place Order',
      orderSuccess: 'Order placed successfully!',
      yourNumber: 'Your order number is',
      remove: 'Remove'
    },
    kitchen: {
      title: 'Kitchen Display System',
      newOrders: 'New Orders',
      cooking: 'Cooking',
      ready: 'Ready for Pickup',
      completed: 'Completed',
      noOrders: 'No orders',
      customer: 'Customer',
      items: 'Items',
      time: 'Time',
      actions: {
        startCooking: 'Start Cooking',
        markReady: 'Ready',
        complete: 'Complete'
      }
    },
    options: {
      select: 'Select',
      addOns: 'Add-ons'
    },
    common: {
      loading: 'Loading...',
      error: 'Error',
      close: 'Close',
      confirm: 'Confirm',
      cancel: 'Cancel'
    }
  },
  zh: {
    nav: {
      menu: '菜单',
      cart: '购物车',
      kitchen: '厨房'
    },
    menu: {
      title: '我们的菜单',
      addToCart: '加入购物车',
      outOfStock: '已售罄',
      category: {
        all: '全部',
        mains: '主食',
        sides: '小吃',
        drinks: '饮品',
        combos: '套餐'
      }
    },
    cart: {
      title: '您的订单',
      empty: '购物车是空的',
      customerName: '您的姓名',
      namePlaceholder: '请输入取餐名字',
      nameRequired: '姓名为必填项',
      total: '总计',
      placeOrder: '提交订单',
      orderSuccess: '订单提交成功！',
      yourNumber: '您的订单号是',
      remove: '移除'
    },
    kitchen: {
      title: '厨房显示系统',
      newOrders: '新订单',
      cooking: '制作中',
      ready: '待取餐',
      completed: '已完成',
      noOrders: '暂无订单',
      customer: '顾客',
      items: '商品',
      time: '时间',
      actions: {
        startCooking: '开始制作',
        markReady: '完成',
        complete: '完成取餐'
      }
    },
    options: {
      select: '选择',
      addOns: '加料'
    },
    common: {
      loading: '加载中...',
      error: '错误',
      close: '关闭',
      confirm: '确认',
      cancel: '取消'
    }
  }
}

const i18n = createI18n({
  legacy: false,
  locale: navigator.language.startsWith('zh') ? 'zh' : 'en',
  fallbackLocale: 'en',
  messages
})

export default i18n
