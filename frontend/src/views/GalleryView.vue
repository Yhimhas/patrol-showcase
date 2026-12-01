<script setup>
import { computed, onMounted, onUnmounted, ref } from "vue";
import {
  ElAlert,
  ElButton,
  ElDialog,
  ElEmpty,
  ElInput,
  ElOption,
  ElSelect,
  ElSkeleton,
  ElTag,
} from "element-plus";
import { ArrowRight, TopRight, Search } from "@element-plus/icons-vue";
import "element-plus/theme-chalk/el-alert.css";
import "element-plus/theme-chalk/el-button.css";
import "element-plus/theme-chalk/el-dialog.css";
import "element-plus/theme-chalk/el-empty.css";
import "element-plus/theme-chalk/el-input.css";
import "element-plus/theme-chalk/el-select.css";
import "element-plus/theme-chalk/el-option.css";
import "element-plus/theme-chalk/el-skeleton.css";
import "element-plus/theme-chalk/el-tag.css";
import ProjectCard from "../components/ProjectCard.vue";
import { getProjects } from "../services/projects";

const projects = ref([]);
const updatedAt = ref("");
const loading = ref(true);
const error = ref("");
const query = ref("");
const status = ref("all");
const sort = ref("featured");
const selected = ref(null);
const dialogOpen = ref(false);
let controller;

const liveProjects = computed(() =>
  projects.value.filter((project) => project.status === "live"),
);
const featured = computed(() => liveProjects.value[0]);
const filters = computed(() => [
  { value: "all", label: "全部作品", count: projects.value.length },
  { value: "live", label: "已上线", count: liveProjects.value.length },
  {
    value: "pending",
    label: "待上线",
    count: projects.value.length - liveProjects.value.length,
  },
]);
const filteredProjects = computed(() => {
  const keyword = query.value.trim().toLocaleLowerCase();
  return projects.value
    .filter((project) => {
      const matchesStatus =
        status.value === "all" || project.status === status.value;
      const text =
        `${project.title} ${project.team} ${project.author} ${project.description}`.toLocaleLowerCase();
      return matchesStatus && text.includes(keyword);
    })
    .sort((left, right) => {
      if (sort.value === "newest") return right.prNumber - left.prNumber;
      return (
        Number(right.status === "live") - Number(left.status === "live") ||
        left.prNumber - right.prNumber
      );
    });
});

async function load() {
  controller?.abort();
  const requestController = new AbortController();
  controller = requestController;
  loading.value = true;
  error.value = "";
  try {
    const data = await getProjects({ signal: requestController.signal });
    projects.value = data.projects;
    updatedAt.value = data.updatedAt;
  } catch (failure) {
    if (failure.name !== "AbortError")
      error.value = failure.message || "作品信息暂时无法加载。";
  } finally {
    if (!requestController.signal.aborted) loading.value = false;
  }
}

function showDetails(project) {
  selected.value = project;
  dialogOpen.value = true;
}

function resetFilters() {
  query.value = "";
  status.value = "all";
}

onMounted(load);
onUnmounted(() => controller?.abort());
</script>

<template>
  <header class="site-header">
    <div class="header-content page-width">
      <a href="#" class="brand" aria-label="作品展首页">
        <span class="brand-mark" aria-hidden="true"><i /><i /><i /><i /></span>
        <span>作品展</span>
      </a>
      <nav aria-label="主导航">
        <a class="nav-active" href="#projects">作品列表</a>
        <a
          href="https://github.com/Yhimhas/patrol-sim"
          target="_blank"
          rel="noopener noreferrer"
        >
          项目仓库 <TopRight class="inline-icon" />
        </a>
      </nav>
    </div>
  </header>

  <main id="main-content" class="page-width">
    <section class="hero" aria-labelledby="hero-title">
      <div class="hero-copy">
        <h1 id="hero-title">结课作品</h1>
        <p class="hero-description">基于 Web 的智能巡检机器人二维仿真系统</p>
      </div>
      <div class="hero-stage">
        <div class="map-art" aria-hidden="true">
          <div class="map-plane">
            <div class="map-obstacle obstacle-a" />
            <div class="map-obstacle obstacle-b" />
            <div class="map-obstacle obstacle-c" />
            <div class="map-route route-a" />
            <div class="map-route route-b" />
            <div class="map-route route-c" />
            <div class="map-waypoint waypoint-a" />
            <div class="map-waypoint waypoint-b" />
            <div class="map-robot"><span /><i /><i /></div>
          </div>
        </div>
        <div v-if="featured" class="featured-card">
          <div>
            <p><span class="status-dot" /> 已上线</p>
            <h2>{{ featured.title }}</h2>
            <span>{{ featured.team }}</span>
          </div>
          <ElButton
            tag="a"
            :href="featured.demoUrl"
            circle
            type="primary"
            :aria-label="`体验${featured.title}`"
            ><TopRight
          /></ElButton>
        </div>
      </div>
    </section>

    <section
      id="projects"
      class="projects-section"
      aria-labelledby="projects-heading"
    >
      <div class="section-heading">
        <h2 id="projects-heading">作品列表</h2>
      </div>
      <div class="filter-bar">
        <div class="status-filters" role="group" aria-label="按上线状态筛选">
          <button
            v-for="filter in filters"
            :key="filter.value"
            :class="{ active: status === filter.value }"
            :aria-pressed="status === filter.value"
            @click="status = filter.value"
          >
            {{ filter.label }} <span>{{ filter.count }}</span>
          </button>
        </div>
        <div class="search-controls">
          <ElInput
            v-model="query"
            aria-label="搜索作品或小组"
            placeholder="搜索作品、小组…"
            :prefix-icon="Search"
            clearable
          />
          <ElSelect v-model="sort" aria-label="作品排序" class="sort-select"
            ><ElOption label="上线优先" value="featured" /><ElOption
              label="最新报名"
              value="newest"
          /></ElSelect>
        </div>
      </div>

      <div
        v-if="loading"
        class="project-grid"
        aria-label="正在加载作品"
        aria-busy="true"
      >
        <ElSkeleton
          v-for="index in 3"
          :key="index"
          :rows="5"
          animated
          class="loading-card"
        />
      </div>
      <div v-else-if="error" class="error-state" role="alert">
        <ElAlert
          :title="error"
          type="error"
          :closable="false"
          show-icon
        /><ElButton @click="load">重新加载</ElButton>
      </div>
      <template v-else>
        <p class="results-count" aria-live="polite">
          {{ filteredProjects.length }} 组作品<span v-if="query.trim()">
            · 搜索“{{ query.trim() }}”</span
          >
        </p>
        <div v-if="filteredProjects.length" class="project-grid">
          <ProjectCard
            v-for="project in filteredProjects"
            :key="project.id"
            :project="project"
            @details="showDetails"
          />
        </div>
        <ElEmpty
          v-else
          :description="
            projects.length ? '没有找到符合条件的作品' : '作品正在准备中'
          "
          ><ElButton v-if="projects.length" @click="resetFilters"
            >查看全部作品</ElButton
          ></ElEmpty
        >
      </template>
      <p v-if="updatedAt && !error" class="data-note">更新于 {{ updatedAt }}</p>
    </section>
  </main>

  <footer class="site-footer page-width">
    <a
      href="https://github.com/Yhimhas/patrol-sim/pulls"
      target="_blank"
      rel="noopener noreferrer"
      >查看结课提交 <TopRight class="inline-icon"
    /></a>
  </footer>

  <ElDialog
    v-model="dialogOpen"
    :title="selected?.title || '作品介绍'"
    width="620px"
    class="project-dialog"
    align-center
    destroy-on-close
  >
    <template v-if="selected">
      <div class="dialog-meta">
        <ElTag :type="selected.status === 'live' ? 'success' : 'info'" round>{{
          selected.status === "live" ? "已上线" : "待上线"
        }}</ElTag><span
          >PR #{{ selected.prNumber }} · @{{ selected.author }}</span
        >
      </div>
      <h3>{{ selected.team }}</h3>
      <p>{{ selected.description }}</p>
      <template v-if="selected.completed"
        ><h3>核心功能</h3>
        <p>{{ selected.completed }}</p></template
      >
    </template>
    <template #footer
      ><div class="dialog-actions">
        <ElButton
          tag="a"
          :href="selected?.submissionUrl"
          target="_blank"
          rel="noopener noreferrer"
          >查看项目材料 <TopRight class="inline-icon" /></ElButton
        ><ElButton
          v-if="selected?.status === 'live'"
          tag="a"
          :href="selected.demoUrl"
          type="primary"
          >在线体验 <ArrowRight class="inline-icon" /></ElButton
        ><ElButton v-else @click="dialogOpen = false">关闭</ElButton>
      </div></template
    >
  </ElDialog>
</template>
