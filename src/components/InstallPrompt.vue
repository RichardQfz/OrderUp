<script setup>
import { ref, onMounted } from 'vue'
import { useI18n } from 'vue-i18n'

const { t } = useI18n()

const showInstallPrompt = ref(false)
let deferredPrompt = null

onMounted(() => {
  // Listen for the beforeinstallprompt event
  window.addEventListener('beforeinstallprompt', (e) => {
    // Prevent the mini-infobar from appearing on mobile
    e.preventDefault()
    // Save the event so it can be triggered later
    deferredPrompt = e
    // Show the install button
    showInstallPrompt.value = true
  })

  // Check if already installed
  if (window.matchMedia('(display-mode: standalone)').matches) {
    showInstallPrompt.value = false
  }
})

const installApp = async () => {
  if (!deferredPrompt) return

  // Show the install prompt
  deferredPrompt.prompt()

  // Wait for the user to respond to the prompt
  const { outcome } = await deferredPrompt.userChoice

  console.log(`User response to the install prompt: ${outcome}`)

  // Clear the deferredPrompt
  deferredPrompt = null
  showInstallPrompt.value = false
}

const dismissPrompt = () => {
  showInstallPrompt.value = false
  // Remember user dismissed it (optional: use localStorage to not show again for a while)
  localStorage.setItem('installPromptDismissed', Date.now().toString())
}
</script>

<template>
  <div
    v-if="showInstallPrompt"
    class="alert alert-info shadow-lg fixed bottom-4 left-4 right-4 md:left-auto md:w-96 z-50"
  >
    <div>
      <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" class="stroke-current flex-shrink-0 w-6 h-6">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
      </svg>
      <div>
        <h3 class="font-bold">Install Food Van App</h3>
        <div class="text-xs">Add to home screen for quick access</div>
      </div>
    </div>
    <div class="flex-none">
      <button @click="dismissPrompt" class="btn btn-sm btn-ghost">Later</button>
      <button @click="installApp" class="btn btn-sm btn-primary">Install</button>
    </div>
  </div>
</template>
