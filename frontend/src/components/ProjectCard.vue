<script setup>
import { ElButton, ElTag } from "element-plus";
import { TopRight, Right } from "@element-plus/icons-vue";
import "element-plus/theme-chalk/el-button.css";
import "element-plus/theme-chalk/el-tag.css";

defineProps({ project: { type: Object, required: true } });
defineEmits(["details"]);
</script>

<template>
  <article
    class="project-card"
    :class="{ 'project-card-live': project.status === 'live' }"
  >
    <div class="card-meta">
      <span class="submission-number"
        >PR {{ String(project.prNumber).padStart(2, "0") }}</span
      >
      <ElTag
        :type="project.status === 'live' ? 'success' : 'info'"
        effect="light"
        round
      >
        <span v-if="project.status === 'live'" class="status-dot" />
        {{ project.status === "live" ? "已上线" : "待上线" }}
      </ElTag>
    </div>
    <h3>{{ project.title }}</h3>
    <p class="card-description">{{ project.description }}</p>
    <div class="card-team">
      <span class="team-avatar" aria-hidden="true">{{
        project.author.slice(0, 1).toUpperCase()
      }}</span>
      <span :title="project.team">{{ project.team }}</span>
    </div>
    <div class="card-actions">
      <ElButton text class="detail-button" @click="$emit('details', project)">
        作品介绍 <Right class="inline-icon" />
      </ElButton>
      <ElButton
        v-if="project.status === 'live'"
        tag="a"
        :href="project.demoUrl"
        type="primary"
        round
      >
        在线体验 <TopRight class="inline-icon" />
      </ElButton>
    </div>
  </article>
</template>
