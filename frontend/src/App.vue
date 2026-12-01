<script setup>
import { ElConfigProvider } from "element-plus";
import zhCn from "element-plus/es/locale/lang/zh-cn";
import GalleryView from "./views/GalleryView.vue";
</script>

<template>
  <ElConfigProvider :locale="zhCn">
    <GalleryView />
  </ElConfigProvider>
</template>
