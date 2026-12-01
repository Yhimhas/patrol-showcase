<script setup>
import { ElConfigProvider } from "element-plus";
import zhCn from "element-plus/es/locale/lang/zh-cn";
import GalleryView from "./views/GalleryView.vue";
</script>

<template>
  <a class="skip-link" href="#main-content">跳到主要内容</a>
  <ElConfigProvider :locale="zhCn">
    <GalleryView />
  </ElConfigProvider>
</template>
