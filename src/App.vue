<script setup>
import { ref } from 'vue'
import { useI18n } from 'vue-i18n'
import InstallPrompt from './components/InstallPrompt.vue'

const { locale } = useI18n()

const toggleLanguage = () => {
  locale.value = locale.value === 'en' ? 'zh' : 'en'
}
</script>

<template>
  <div class="min-h-screen bg-base-200">
    <!-- 语言切换按钮 -->
    <div class="navbar bg-base-100 shadow-lg">
      <div class="flex-1">
        <a class="btn btn-ghost normal-case text-xl">🚚 Food Van</a>
      </div>
      <div class="flex-none">
        <button @click="toggleLanguage" class="btn btn-ghost btn-sm">
          {{ locale === 'en' ? '中文' : 'EN' }}
        </button>
      </div>
    </div>

    <!-- 路由视图 -->
    <main>
      <router-view />
    </main>

    <!-- PWA 安装提示 -->
    <InstallPrompt />
  </div>
</template>

<style>
/* 全局样式可以在这里添加 */
</style>
