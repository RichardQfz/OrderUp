<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useI18n } from 'vue-i18n'
import { supabase } from '../lib/supabase'

const { t } = useI18n()

// State
const orders = ref([])
const loading = ref(true)
let realtimeChannel = null

// Audio for new order notification
const playNotificationSound = () => {
  // Create a simple "ding" sound using Web Audio API
  const audioContext = new (window.AudioContext || window.webkitAudioContext)()
  const oscillator = audioContext.createOscillator()
  const gainNode = audioContext.createGain()

  oscillator.connect(gainNode)
  gainNode.connect(audioContext.destination)

  oscillator.frequency.value = 800
  oscillator.type = 'sine'

  gainNode.gain.setValueAtTime(0.3, audioContext.currentTime)
  gainNode.gain.exponentialRampToValueAtTime(0.01, audioContext.currentTime + 0.5)

  oscillator.start(audioContext.currentTime)
  oscillator.stop(audioContext.currentTime + 0.5)
}

// Fetch all orders
const fetchOrders = async () => {
  try {
    loading.value = true
    const { data, error } = await supabase
      .from('orders')
      .select('*')
      .neq('status', 'completed')
      .order('created_at', { ascending: true })

    if (error) throw error
    orders.value = data || []
  } catch (error) {
    console.error('Error fetching orders:', error)
  } finally {
    loading.value = false
  }
}

// Filter orders by status
const newOrders = computed(() => orders.value.filter(o => o.status === 'new'))
const cookingOrders = computed(() => orders.value.filter(o => o.status === 'cooking'))
const readyOrders = computed(() => orders.value.filter(o => o.status === 'ready'))

// Update order status
const updateOrderStatus = async (orderId, newStatus) => {
  try {
    const { error } = await supabase
      .from('orders')
      .update({ status: newStatus })
      .eq('id', orderId)

    if (error) throw error

    // Update local state
    const order = orders.value.find(o => o.id === orderId)
    if (order) {
      order.status = newStatus
    }

    // If status is ready, try to send browser notification to customer
    if (newStatus === 'ready') {
      // This would require storing customer's device token
      // For now, we'll show it in the UI
    }

    // Remove from list if completed
    if (newStatus === 'completed') {
      orders.value = orders.value.filter(o => o.id !== orderId)
    }
  } catch (error) {
    console.error('Error updating order:', error)
    alert('Failed to update order status')
  }
}

// Format time ago
const timeAgo = (timestamp) => {
  const now = new Date()
  const created = new Date(timestamp)
  const diffMinutes = Math.floor((now - created) / 60000)

  if (diffMinutes < 1) return 'Just now'
  if (diffMinutes === 1) return '1 min ago'
  if (diffMinutes < 60) return `${diffMinutes} mins ago`

  const diffHours = Math.floor(diffMinutes / 60)
  if (diffHours === 1) return '1 hour ago'
  return `${diffHours} hours ago`
}

// Setup Realtime subscription
const setupRealtime = () => {
  realtimeChannel = supabase
    .channel('orders-channel')
    .on(
      'postgres_changes',
      {
        event: 'INSERT',
        schema: 'public',
        table: 'orders'
      },
      (payload) => {
        console.log('New order received:', payload.new)
        orders.value.unshift(payload.new)
        playNotificationSound()

        // Show browser notification
        if ('Notification' in window && Notification.permission === 'granted') {
          new Notification('New Order! 🔔', {
            body: `Order #${payload.new.id} from ${payload.new.customer_name}`,
            icon: '/vite.svg'
          })
        }
      }
    )
    .on(
      'postgres_changes',
      {
        event: 'UPDATE',
        schema: 'public',
        table: 'orders'
      },
      (payload) => {
        console.log('Order updated:', payload.new)
        const index = orders.value.findIndex(o => o.id === payload.new.id)
        if (index > -1) {
          orders.value[index] = payload.new
        }

        // Remove completed orders
        if (payload.new.status === 'completed') {
          orders.value = orders.value.filter(o => o.id !== payload.new.id)
        }
      }
    )
    .subscribe()
}

onMounted(async () => {
  await fetchOrders()
  setupRealtime()

  // Request notification permission
  if ('Notification' in window && Notification.permission === 'default') {
    Notification.requestPermission()
  }
})

onUnmounted(() => {
  if (realtimeChannel) {
    supabase.removeChannel(realtimeChannel)
  }
})
</script>

<template>
  <div class="min-h-screen bg-base-300 p-4">
    <!-- Header -->
    <div class="mb-6">
      <h1 class="text-4xl font-bold text-center mb-2">{{ t('kitchen.title') }}</h1>
      <p class="text-center text-gray-600">
        🔴 Live - Auto-refreshing
      </p>
    </div>

    <!-- Loading -->
    <div v-if="loading" class="flex justify-center py-20">
      <span class="loading loading-spinner loading-lg"></span>
    </div>

    <!-- Orders Board -->
    <div v-else class="grid grid-cols-1 lg:grid-cols-3 gap-6">
      <!-- New Orders Column -->
      <div class="bg-base-100 rounded-lg shadow-xl p-4">
        <div class="flex items-center justify-between mb-4">
          <h2 class="text-xl font-bold">{{ t('kitchen.newOrders') }}</h2>
          <span class="badge badge-primary badge-lg">{{ newOrders.length }}</span>
        </div>

        <div v-if="newOrders.length === 0" class="text-center py-10 text-gray-500">
          {{ t('kitchen.noOrders') }}
        </div>

        <div v-else class="space-y-4">
          <div
            v-for="order in newOrders"
            :key="order.id"
            class="card bg-yellow-50 border-2 border-yellow-400 shadow-lg"
          >
            <div class="card-body p-4">
              <div class="flex justify-between items-start mb-2">
                <h3 class="text-3xl font-bold">#{order.id}</h3>
                <span class="badge badge-warning">NEW</span>
              </div>

              <p class="text-lg font-semibold mb-2">
                👤 {{ order.customer_name }}
              </p>

              <div class="bg-white rounded p-3 mb-3">
                <div
                  v-for="(item, idx) in order.items"
                  :key="idx"
                  class="mb-2 last:mb-0"
                >
                  <p class="font-bold">{{ item.quantity }}× {{ item.name }}</p>
                  <p
                    v-if="item.selected_options.length > 0"
                    class="text-sm text-gray-600 ml-4"
                  >
                    {{ item.selected_options.join(', ') }}
                  </p>
                </div>
              </div>

              <p class="text-sm text-gray-600 mb-3">
                ⏰ {{ timeAgo(order.created_at) }}
              </p>

              <button
                @click="updateOrderStatus(order.id, 'cooking')"
                class="btn btn-primary btn-block"
              >
                {{ t('kitchen.actions.startCooking') }}
              </button>
            </div>
          </div>
        </div>
      </div>

      <!-- Cooking Column -->
      <div class="bg-base-100 rounded-lg shadow-xl p-4">
        <div class="flex items-center justify-between mb-4">
          <h2 class="text-xl font-bold">{{ t('kitchen.cooking') }}</h2>
          <span class="badge badge-info badge-lg">{{ cookingOrders.length }}</span>
        </div>

        <div v-if="cookingOrders.length === 0" class="text-center py-10 text-gray-500">
          {{ t('kitchen.noOrders') }}
        </div>

        <div v-else class="space-y-4">
          <div
            v-for="order in cookingOrders"
            :key="order.id"
            class="card bg-blue-50 border-2 border-blue-400 shadow-lg"
          >
            <div class="card-body p-4">
              <div class="flex justify-between items-start mb-2">
                <h3 class="text-3xl font-bold">#{order.id}</h3>
                <span class="badge badge-info">COOKING</span>
              </div>

              <p class="text-lg font-semibold mb-2">
                👤 {{ order.customer_name }}
              </p>

              <div class="bg-white rounded p-3 mb-3">
                <div
                  v-for="(item, idx) in order.items"
                  :key="idx"
                  class="mb-2 last:mb-0"
                >
                  <p class="font-bold">{{ item.quantity }}× {{ item.name }}</p>
                  <p
                    v-if="item.selected_options.length > 0"
                    class="text-sm text-gray-600 ml-4"
                  >
                    {{ item.selected_options.join(', ') }}
                  </p>
                </div>
              </div>

              <p class="text-sm text-gray-600 mb-3">
                ⏰ {{ timeAgo(order.created_at) }}
              </p>

              <button
                @click="updateOrderStatus(order.id, 'ready')"
                class="btn btn-success btn-block"
              >
                {{ t('kitchen.actions.markReady') }}
              </button>
            </div>
          </div>
        </div>
      </div>

      <!-- Ready for Pickup Column -->
      <div class="bg-base-100 rounded-lg shadow-xl p-4">
        <div class="flex items-center justify-between mb-4">
          <h2 class="text-xl font-bold">{{ t('kitchen.ready') }}</h2>
          <span class="badge badge-success badge-lg">{{ readyOrders.length }}</span>
        </div>

        <div v-if="readyOrders.length === 0" class="text-center py-10 text-gray-500">
          {{ t('kitchen.noOrders') }}
        </div>

        <div v-else class="space-y-4">
          <div
            v-for="order in readyOrders"
            :key="order.id"
            class="card bg-green-50 border-2 border-green-400 shadow-lg animate-pulse"
          >
            <div class="card-body p-4">
              <div class="flex justify-between items-start mb-2">
                <h3 class="text-3xl font-bold">#{order.id}</h3>
                <span class="badge badge-success">READY</span>
              </div>

              <p class="text-2xl font-bold mb-2 text-green-700">
                📢 {{ order.customer_name }}!
              </p>

              <div class="bg-white rounded p-3 mb-3">
                <div
                  v-for="(item, idx) in order.items"
                  :key="idx"
                  class="mb-2 last:mb-0"
                >
                  <p class="font-bold">{{ item.quantity }}× {{ item.name }}</p>
                </div>
              </div>

              <p class="text-lg font-semibold text-green-700 mb-3">
                💵 ${{ order.total_price.toFixed(2) }}
              </p>

              <button
                @click="updateOrderStatus(order.id, 'completed')"
                class="btn btn-outline btn-success btn-block"
              >
                {{ t('kitchen.actions.complete') }}
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
