<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { supabase } from '../lib/supabase'

const router = useRouter()
const { t } = useI18n()

// State
const menuItems = ref([])
const loading = ref(true)
const selectedCategory = ref('all')
const cart = ref(JSON.parse(localStorage.getItem('cart') || '[]'))
const showOptionsModal = ref(false)
const selectedItem = ref(null)
const selectedOptions = ref({})

// Fetch menu items
const fetchMenu = async () => {
  try {
    loading.value = true
    const { data, error } = await supabase
      .from('menu')
      .select('*')
      .eq('is_available', true)
      .order('category')

    if (error) throw error
    menuItems.value = data
  } catch (error) {
    console.error('Error fetching menu:', error)
    alert('Failed to load menu')
  } finally {
    loading.value = false
  }
}

// Get unique categories
const categories = computed(() => {
  const cats = ['all', ...new Set(menuItems.value.map(item => item.category))]
  return cats
})

// Filter items by category
const filteredItems = computed(() => {
  if (selectedCategory.value === 'all') {
    return menuItems.value
  }
  return menuItems.value.filter(item => item.category === selectedCategory.value)
})

// Cart count
const cartCount = computed(() => {
  return cart.value.reduce((sum, item) => sum + item.quantity, 0)
})

// Open options modal
const openOptionsModal = (item) => {
  selectedItem.value = item
  selectedOptions.value = {}

  // Initialize options
  if (item.config && item.config.options) {
    item.config.options.forEach(option => {
      if (option.type === 'select') {
        selectedOptions.value[option.name] = option.choices[0]
      } else if (option.type === 'multiselect') {
        selectedOptions.value[option.name] = []
      }
    })
  }

  showOptionsModal.value = true
}

// Add to cart
const addToCart = () => {
  if (!selectedItem.value) return

  // Calculate item total with add-ons
  let itemTotal = parseFloat(selectedItem.value.price)
  const optionsText = []

  if (selectedItem.value.config && selectedItem.value.config.options) {
    selectedItem.value.config.options.forEach(option => {
      const selected = selectedOptions.value[option.name]

      if (option.type === 'select') {
        optionsText.push(selected)
        // Check if option has price modifier
        const match = selected.match(/\(\+?([\d.]+)\)/)
        if (match) {
          itemTotal += parseFloat(match[1])
        }
      } else if (option.type === 'multiselect' && selected.length > 0) {
        selected.forEach(choice => {
          optionsText.push(choice.name || choice)
          if (choice.price) {
            itemTotal += parseFloat(choice.price)
          }
        })
      }
    })
  }

  const cartItem = {
    id: selectedItem.value.id,
    name: selectedItem.value.name,
    price: selectedItem.value.price,
    quantity: 1,
    options: optionsText,
    itemTotal: itemTotal
  }

  // Check if same item with same options exists
  const existingIndex = cart.value.findIndex(item =>
    item.id === cartItem.id && JSON.stringify(item.options) === JSON.stringify(cartItem.options)
  )

  if (existingIndex > -1) {
    cart.value[existingIndex].quantity++
    cart.value[existingIndex].itemTotal += itemTotal
  } else {
    cart.value.push(cartItem)
  }

  // Save to localStorage
  localStorage.setItem('cart', JSON.stringify(cart.value))

  showOptionsModal.value = false
  selectedItem.value = null
}

// Quick add (no options)
const quickAdd = (item) => {
  if (item.config && item.config.options && item.config.options.length > 0) {
    openOptionsModal(item)
  } else {
    selectedItem.value = item
    addToCart()
  }
}

// Toggle multiselect option
const toggleMultiOption = (optionName, choice) => {
  if (!selectedOptions.value[optionName]) {
    selectedOptions.value[optionName] = []
  }

  const index = selectedOptions.value[optionName].findIndex(c =>
    (c.name || c) === (choice.name || choice)
  )

  if (index > -1) {
    selectedOptions.value[optionName].splice(index, 1)
  } else {
    selectedOptions.value[optionName].push(choice)
  }
}

// Check if multi option is selected
const isMultiOptionSelected = (optionName, choice) => {
  if (!selectedOptions.value[optionName]) return false
  return selectedOptions.value[optionName].some(c =>
    (c.name || c) === (choice.name || choice)
  )
}

onMounted(() => {
  fetchMenu()
})
</script>

<template>
  <div class="container mx-auto px-4 py-8 max-w-6xl">
    <!-- Header -->
    <div class="flex justify-between items-center mb-8">
      <h1 class="text-4xl font-bold">{{ t('menu.title') }}</h1>
      <button @click="router.push('/cart')" class="btn btn-primary">
        🛒 {{ t('nav.cart') }}
        <span v-if="cartCount > 0" class="badge badge-secondary">{{ cartCount }}</span>
      </button>
    </div>

    <!-- Category Filter -->
    <div class="tabs tabs-boxed mb-8 overflow-x-auto">
      <a
        v-for="cat in categories"
        :key="cat"
        @click="selectedCategory = cat"
        :class="['tab', { 'tab-active': selectedCategory === cat }]"
      >
        {{ t(`menu.category.${cat}`) }}
      </a>
    </div>

    <!-- Loading -->
    <div v-if="loading" class="flex justify-center py-20">
      <span class="loading loading-spinner loading-lg"></span>
    </div>

    <!-- Menu Grid -->
    <div v-else class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
      <div
        v-for="item in filteredItems"
        :key="item.id"
        class="card bg-base-100 shadow-xl hover:shadow-2xl transition-shadow"
      >
        <figure class="h-48">
          <img
            :src="item.image_url || 'https://via.placeholder.com/400'"
            :alt="item.name"
            class="w-full h-full object-cover"
          />
        </figure>
        <div class="card-body">
          <h2 class="card-title">{{ item.name }}</h2>
          <p class="text-2xl font-bold text-primary">${{ item.price.toFixed(2) }}</p>
          <div class="card-actions justify-end mt-4">
            <button
              @click="quickAdd(item)"
              class="btn btn-primary btn-block"
            >
              {{ t('menu.addToCart') }}
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- Options Modal -->
    <dialog :open="showOptionsModal" class="modal" @click.self="showOptionsModal = false">
      <div class="modal-box max-w-2xl">
        <h3 class="font-bold text-lg mb-4">{{ selectedItem?.name }}</h3>

        <div v-if="selectedItem?.config?.options" class="space-y-6">
          <div v-for="option in selectedItem.config.options" :key="option.name">
            <label class="label">
              <span class="label-text font-semibold">{{ option.name }}</span>
            </label>

            <!-- Select (Radio) -->
            <div v-if="option.type === 'select'" class="space-y-2">
              <label
                v-for="choice in option.choices"
                :key="choice"
                class="label cursor-pointer justify-start gap-4 border rounded-lg p-3 hover:bg-base-200"
              >
                <input
                  type="radio"
                  :name="option.name"
                  :value="choice"
                  v-model="selectedOptions[option.name]"
                  class="radio radio-primary"
                />
                <span class="label-text">{{ choice }}</span>
              </label>
            </div>

            <!-- Multiselect (Checkbox) -->
            <div v-else-if="option.type === 'multiselect'" class="space-y-2">
              <label
                v-for="choice in option.choices"
                :key="choice.name || choice"
                class="label cursor-pointer justify-start gap-4 border rounded-lg p-3 hover:bg-base-200"
              >
                <input
                  type="checkbox"
                  :checked="isMultiOptionSelected(option.name, choice)"
                  @change="toggleMultiOption(option.name, choice)"
                  class="checkbox checkbox-primary"
                />
                <span class="label-text">
                  {{ choice.name || choice }}
                  <span v-if="choice.price" class="text-primary font-semibold">
                    +${{ choice.price.toFixed(2) }}
                  </span>
                </span>
              </label>
            </div>
          </div>
        </div>

        <div class="modal-action">
          <button @click="showOptionsModal = false" class="btn">{{ t('common.cancel') }}</button>
          <button @click="addToCart" class="btn btn-primary">{{ t('common.confirm') }}</button>
        </div>
      </div>
      <div class="modal-backdrop bg-black/50"></div>
    </dialog>
  </div>
</template>
