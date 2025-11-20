<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { supabase } from '../lib/supabase'

const router = useRouter()
const { t } = useI18n()

// State
const cart = ref([])
const customerName = ref('')
const submitting = ref(false)
const orderSuccess = ref(false)
const orderNumber = ref(null)

// Load cart from localStorage
const loadCart = () => {
  cart.value = JSON.parse(localStorage.getItem('cart') || '[]')
}

// Calculate total
const total = computed(() => {
  return cart.value.reduce((sum, item) => sum + item.itemTotal, 0)
})

// Remove item from cart
const removeItem = (index) => {
  cart.value.splice(index, 1)
  localStorage.setItem('cart', JSON.stringify(cart.value))
}

// Update quantity
const updateQuantity = (index, delta) => {
  const item = cart.value[index]
  const unitPrice = item.itemTotal / item.quantity

  item.quantity += delta

  if (item.quantity <= 0) {
    removeItem(index)
  } else {
    item.itemTotal = unitPrice * item.quantity
    localStorage.setItem('cart', JSON.stringify(cart.value))
  }
}

// Submit order
const submitOrder = async () => {
  if (!customerName.value.trim()) {
    alert(t('cart.nameRequired'))
    return
  }

  if (cart.value.length === 0) {
    alert(t('cart.empty'))
    return
  }

  submitting.value = true

  try {
    // Prepare order data
    const orderData = {
      customer_name: customerName.value.trim(),
      status: 'new',
      total_price: total.value,
      items: cart.value.map(item => ({
        id: item.id,
        name: item.name,
        quantity: item.quantity,
        selected_options: item.options,
        item_total: item.itemTotal
      }))
    }

    // Insert order into Supabase
    const { data, error } = await supabase
      .from('orders')
      .insert([orderData])
      .select()
      .single()

    if (error) throw error

    // Success!
    orderNumber.value = data.id
    orderSuccess.value = true

    // Clear cart
    cart.value = []
    localStorage.removeItem('cart')
    customerName.value = ''

    // Request notification permission if not granted
    if ('Notification' in window && Notification.permission === 'default') {
      Notification.requestPermission()
    }

  } catch (error) {
    console.error('Error submitting order:', error)
    alert('Failed to submit order. Please try again.')
  } finally {
    submitting.value = false
  }
}

// Go back to menu
const backToMenu = () => {
  orderSuccess.value = false
  router.push('/')
}

onMounted(() => {
  loadCart()
})
</script>

<template>
  <div class="container mx-auto px-4 py-8 max-w-4xl">
    <!-- Success Modal -->
    <dialog :open="orderSuccess" class="modal">
      <div class="modal-box text-center">
        <h3 class="font-bold text-2xl mb-4">🎉 {{ t('cart.orderSuccess') }}</h3>
        <p class="text-lg mb-2">{{ t('cart.yourNumber') }}</p>
        <p class="text-5xl font-bold text-primary my-6">#{{ orderNumber }}</p>
        <p class="text-sm text-gray-600 mb-6">
          We'll notify you when your order is ready for pickup!
        </p>
        <button @click="backToMenu" class="btn btn-primary btn-wide">
          {{ t('common.close') }}
        </button>
      </div>
      <div class="modal-backdrop bg-black/50"></div>
    </dialog>

    <!-- Header -->
    <div class="flex items-center gap-4 mb-8">
      <button @click="router.push('/')" class="btn btn-circle btn-ghost">
        ←
      </button>
      <h1 class="text-4xl font-bold">{{ t('cart.title') }}</h1>
    </div>

    <!-- Empty Cart -->
    <div v-if="cart.length === 0" class="text-center py-20">
      <p class="text-2xl text-gray-500 mb-8">{{ t('cart.empty') }}</p>
      <button @click="router.push('/')" class="btn btn-primary btn-lg">
        {{ t('menu.title') }}
      </button>
    </div>

    <!-- Cart Items -->
    <div v-else class="space-y-6">
      <!-- Items List -->
      <div class="card bg-base-100 shadow-xl">
        <div class="card-body">
          <div
            v-for="(item, index) in cart"
            :key="index"
            class="flex items-center gap-4 pb-4 mb-4 border-b last:border-0 last:mb-0 last:pb-0"
          >
            <!-- Item Info -->
            <div class="flex-1">
              <h3 class="font-bold text-lg">{{ item.name }}</h3>
              <p v-if="item.options.length > 0" class="text-sm text-gray-600">
                {{ item.options.join(', ') }}
              </p>
              <p class="text-primary font-semibold mt-1">
                ${{ (item.itemTotal / item.quantity).toFixed(2) }} × {{ item.quantity }}
                = ${{ item.itemTotal.toFixed(2) }}
              </p>
            </div>

            <!-- Quantity Controls -->
            <div class="join">
              <button
                @click="updateQuantity(index, -1)"
                class="btn btn-sm join-item"
              >
                -
              </button>
              <button class="btn btn-sm join-item no-animation">
                {{ item.quantity }}
              </button>
              <button
                @click="updateQuantity(index, 1)"
                class="btn btn-sm join-item"
              >
                +
              </button>
            </div>

            <!-- Remove Button -->
            <button
              @click="removeItem(index)"
              class="btn btn-ghost btn-sm text-error"
            >
              🗑️
            </button>
          </div>

          <!-- Total -->
          <div class="flex justify-between items-center text-2xl font-bold pt-4 border-t">
            <span>{{ t('cart.total') }}:</span>
            <span class="text-primary">${{ total.toFixed(2) }}</span>
          </div>
        </div>
      </div>

      <!-- Customer Info -->
      <div class="card bg-base-100 shadow-xl">
        <div class="card-body">
          <h2 class="card-title mb-4">{{ t('cart.customerName') }}</h2>
          <input
            v-model="customerName"
            type="text"
            :placeholder="t('cart.namePlaceholder')"
            class="input input-bordered w-full input-lg"
            maxlength="50"
          />
          <p class="text-sm text-gray-600 mt-2">
            We'll use this name to call you when your order is ready.
          </p>
        </div>
      </div>

      <!-- Submit Button -->
      <button
        @click="submitOrder"
        :disabled="submitting || !customerName.trim()"
        class="btn btn-primary btn-lg btn-block"
      >
        <span v-if="submitting" class="loading loading-spinner"></span>
        <span v-else>{{ t('cart.placeOrder') }}</span>
      </button>
    </div>
  </div>
</template>
