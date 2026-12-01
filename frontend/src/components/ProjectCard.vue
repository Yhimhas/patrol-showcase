<script setup>

defineProps({ project: { type: Object, required: true } });
defineEmits(["details"]);
</script>
<template>
  <article class="card project-card" :class="{ 'project-card-live': project.status === 'live' }">
    <div class="card-meta"><span class="submission-number">{{ String(project.prNumber).padStart(2, '0') }}<span> / PR</span></span><span class="status-label" :class="{ 'is-live': project.status === 'live' }"><i/>{{ project.status === 'live' ? '已上线' : '待上线' }}</span></div>
    <h3><button @click="$emit('details', project)">{{ project.title }}</button></h3>
    <p class="card-author">@{{ project.author }}</p>
    <div class="card-bottom"><span class="card-team" :title="project.team">{{ project.team }}</span><a v-if="project.status === 'live'" class="card-action link" :href="project.demoUrl">体验作品</a><button v-else class="card-action link" @click="$emit('details', project)">作品介绍</button></div>
  </article>
</template>
