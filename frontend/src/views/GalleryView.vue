<script setup>
import { computed, nextTick, onMounted, onUnmounted, ref, watch } from "vue";
import { ElAlert, ElButton, ElDialog, ElEmpty, ElInput, ElOption, ElSelect, ElSkeleton, ElPagination } from "element-plus";
import { ArrowLeft, ArrowRight, TopRight, Search, Close } from "@element-plus/icons-vue";
import "element-plus/theme-chalk/el-alert.css";
import "element-plus/theme-chalk/el-button.css";
import "element-plus/theme-chalk/el-dialog.css";
import "element-plus/theme-chalk/el-overlay.css";
import "element-plus/theme-chalk/el-empty.css";
import "element-plus/theme-chalk/el-input.css";
import "element-plus/theme-chalk/el-select.css";
import "element-plus/theme-chalk/el-option.css";
import "element-plus/theme-chalk/el-skeleton.css";
import "element-plus/theme-chalk/el-pagination.css";
import ProjectCard from "../components/ProjectCard.vue";
import { getProjects } from "../services/projects";

const projects = ref([]), updatedAt = ref(""), loading = ref(true), error = ref("");
const query = ref(""), status = ref("all"), sort = ref("featured"), page = ref(1);
const selected = ref(null), dialogOpen = ref(false), previewId = ref(null);
const compact = ref(false), tablet = ref(false), shortDesktop = ref(false);
let controller, stopMotion;
const media = window.matchMedia("(max-width: 639px)");
const tabletMedia = window.matchMedia("(min-width: 640px) and (max-width: 1023px)");
const shortMedia = window.matchMedia("(min-width: 1024px) and (max-height: 820px)");
const setCompact = () => { compact.value = media.matches; tablet.value = tabletMedia.matches; shortDesktop.value = shortMedia.matches; };
const pageSize = computed(() => compact.value || shortDesktop.value ? 3 : tablet.value ? 4 : 6);
const liveProjects = computed(() => projects.value.filter(p => p.status === "live"));
const featured = computed(() => liveProjects.value[0]);
const allPreviewProjects = computed(() => [featured.value, ...projects.value.filter(p => p.id !== featured.value?.id)].filter(Boolean));
const previewPosition = computed(() => Math.max(0, allPreviewProjects.value.findIndex(p => p.id === previewId.value)));
const preview = computed(() => allPreviewProjects.value[previewPosition.value]);
const previewProjects = computed(() => {
  const start = Math.floor(previewPosition.value / 3) * 3;
  return allPreviewProjects.value.slice(start, start + 3);
});
function movePreview(direction) {
  const project = allPreviewProjects.value[previewPosition.value + direction];
  if (project) previewId.value = project.id;
}
const filters = computed(() => [
  { value: "all", label: "全部作品", count: projects.value.length },
  { value: "live", label: "已上线", count: liveProjects.value.length },
  { value: "pending", label: "待上线", count: projects.value.length - liveProjects.value.length },
]);
const filteredProjects = computed(() => {
  const keyword = query.value.trim().toLocaleLowerCase();
  return projects.value.filter(p => (status.value === "all" || p.status === status.value) && `${p.title} ${p.team} ${p.author} ${p.description}`.toLocaleLowerCase().includes(keyword))
    .sort((a, b) => sort.value === "newest" ? b.prNumber - a.prNumber : Number(b.status === "live") - Number(a.status === "live") || a.prNumber - b.prNumber);
});
const visibleProjects = computed(() => filteredProjects.value.slice((page.value - 1) * pageSize.value, page.value * pageSize.value));
watch([query, status, sort, pageSize], () => { page.value = 1; });
async function load() {
  controller?.abort();
  const request = new AbortController(); controller = request;
  loading.value = true; error.value = "";
  try { const data = await getProjects({ signal: request.signal }); projects.value = data.projects; updatedAt.value = data.updatedAt; }
  catch (failure) { if (failure.name !== "AbortError") error.value = failure.message || "作品信息暂时无法加载。"; }
  finally { if (!request.signal.aborted) loading.value = false; }
}
function showDetails(project) { selected.value = project; dialogOpen.value = true; }
function resetFilters() { query.value = ""; status.value = "all"; }
async function mountDesignSystem() {
  await nextTick();
  stopMotion = await window.patrolShowcaseDesign.mount();
}
onMounted(async () => { setCompact(); media.addEventListener("change", setCompact); tabletMedia.addEventListener("change", setCompact); shortMedia.addEventListener("change", setCompact); await load(); await mountDesignSystem(); });
onUnmounted(() => { controller?.abort(); media.removeEventListener("change", setCompact); tabletMedia.removeEventListener("change", setCompact); shortMedia.removeEventListener("change", setCompact); stopMotion?.(); });
</script>

<template>
  <header class="nav nav--split site-header">
    <div class="wrap nav__bar">
      <a class="skip-link" href="#main-content">跳到主要内容</a>
      <a class="nav__logo brand" href="#main-content" aria-label="作品展首页">作品展<span class="brand-point" aria-hidden="true" /></a>
      <nav class="header-links" aria-label="主导航">
        <a class="nav__link" href="#projects">作品列表</a>
        <a class="nav__link" href="https://github.com/Yhimhas/patrol-sim" target="_blank" rel="noopener noreferrer">项目仓库 <TopRight class="inline-icon" /></a>
      </nav>
      <span class="header-note">培训班结课项目</span>
    </div>
  </header>
  <main id="main-content">
    <section class="hero hero--collage" data-enter aria-labelledby="hero-title">
      <div class="wrap">
        <div class="hero-text grid hero__grid">
          <div class="hero__text span-5">

            <h1 id="hero-title">巡检仿真<br />结课作品</h1>
            <p class="hero__lead">基于 Web 的智能巡检机器人<br class="desktop-break" />二维仿真系统</p>
            <div class="btn-row">
              <a v-if="featured" class="btn btn--primary" :href="featured.demoUrl">体验作品 <ArrowRight class="m-arrow inline-icon" /></a>
              <a class="btn btn--secondary" href="#projects">查看作品 <span aria-hidden="true">↓</span></a>
            </div>
            <p v-if="!loading && !error" class="hero-fact"><span>{{ String(projects.length).padStart(2, '0') }}</span> 组作品<span class="fact-divider" aria-hidden="true">/</span>{{ liveProjects.length }} 组已上线</p>
          </div>
          <div class="hero__art span-6 start-7" data-enter-media data-moment="cursor-spotlight" data-moment-opts='{"grid":false}'>
            <div class="hero-fx" data-fx="grain-gradient" data-fx-params='{"speed":0.15,"grain":0.2,"tint":0.08}' aria-hidden="true" />
            <div class="app-frame preview-window">
              <div class="window-bar">
                <span class="window-dots" aria-hidden="true"><i/><i/><i/></span>
                <span>作品 / {{ preview ? String(preview.prNumber).padStart(2, '0') : '…' }}</span>
                <div class="preview-navigation" role="group" aria-label="作品速览切换">
                  <span class="preview-count" role="status" :aria-label="`第 ${preview ? previewPosition + 1 : 0} 件作品，共 ${allPreviewProjects.length} 件`">{{ preview ? previewPosition + 1 : 0 }} / {{ allPreviewProjects.length }}</span>
                  <button type="button" aria-label="上一件作品" :disabled="!preview || previewPosition === 0" @click="movePreview(-1)"><ArrowLeft class="inline-icon" /></button>
                  <button type="button" aria-label="下一件作品" :disabled="!preview || previewPosition >= allPreviewProjects.length - 1" @click="movePreview(1)"><ArrowRight class="inline-icon" /></button>
                </div>
              </div>
              <div v-if="preview" class="preview-body">
                <div class="preview-index" role="group" aria-label="切换预览作品">
                  <button v-for="item in previewProjects" :key="item.id" :aria-pressed="preview.id === item.id" :class="{ 'is-selected': preview.id === item.id }" @click="previewId = item.id"><span class="preview-number">{{ String(item.prNumber).padStart(2, '0') }}</span><span>{{ item.team }}</span><ArrowRight class="inline-icon" /></button>
                </div>
                <div class="preview-detail">
                  <div class="preview-meta"><span class="status-label" :class="{ 'is-live': preview.status === 'live' }"><i/>{{ preview.status === 'live' ? '已上线' : '待上线' }}</span><span>PR #{{ preview.prNumber }}</span></div>
                  <p class="preview-title">{{ preview.title }}</p>
                  <p class="preview-author">提交者 @{{ preview.author }}</p>
                  <button class="preview-more link" @click="showDetails(preview)">查看作品介绍</button>
                </div>
              </div>
              <div v-else class="preview-loading"><ElSkeleton :rows="5" /><span>{{ error ? '作品信息加载失败' : '正在加载作品' }}</span></div>
            </div>
            <div v-if="preview?.status === 'live'" class="featured-note">
              <span class="note-symbol" aria-hidden="true"><TopRight /></span>
              <div><span class="status-label is-live"><i/>可在线体验</span><p>{{ preview.team }}</p></div>
              <a :href="preview.demoUrl" class="note-link" :aria-label="`打开${preview.title}`"><ArrowRight /></a>
            </div>
          </div>
        </div>
      </div>
    </section>
    <section id="projects" class="section projects-section ground-surface" aria-labelledby="projects-heading">
      <div class="wrap catalog-wrap">
        <div class="catalog-heading"><div class="catalog-title"><h2 id="projects-heading">作品列表</h2><span class="heading-count">{{ String(projects.length).padStart(2, '0') }}</span></div><span v-if="updatedAt" class="data-note">更新于 {{ updatedAt }}</span></div>
        <div class="filter-bar">
          <div class="status-filters" role="group" aria-label="按上线状态筛选"><button v-for="filter in filters" :key="filter.value" :class="{ active: status === filter.value }" :aria-pressed="status === filter.value" @click="status = filter.value">{{ filter.label }} <span>{{ filter.count }}</span></button></div>
          <div class="search-controls">
            <label class="search-field"><span>搜索作品或小组</span><ElInput v-model="query" placeholder="输入名称或关键词" :prefix-icon="Search" clearable aria-label="搜索作品或小组" /></label>
            <label class="sort-field"><span>排序</span><ElSelect v-model="sort" aria-label="作品排序"><ElOption label="上线优先" value="featured" /><ElOption label="最新报名" value="newest" /></ElSelect></label>
          </div>
        </div>
        <div v-if="loading" class="project-grid" aria-busy="true" aria-label="正在加载作品"><ElSkeleton v-for="n in pageSize" :key="n" :rows="4" class="loading-card" /></div>
        <div v-else-if="error" class="error-state" role="alert"><ElAlert :title="error" type="error" :closable="false" show-icon/><ElButton class="btn btn--secondary" @click="load">重新加载</ElButton></div>
        <template v-else>
          <p class="results-count" role="status">{{ query.trim() ? `搜索“${query.trim()}” · ` : '' }}共 {{ filteredProjects.length }} 组作品</p>
          <div v-if="visibleProjects.length" class="project-grid"><ProjectCard v-for="project in visibleProjects" :key="project.id" :project="project" @details="showDetails" /></div>
          <ElEmpty v-else :description="projects.length ? '没有找到符合条件的作品' : '暂无作品'"><ElButton v-if="projects.length" class="btn btn--secondary" @click="resetFilters">清除筛选</ElButton></ElEmpty>
          <div v-if="filteredProjects.length > pageSize" class="pagination-row"><span>第 {{ page }} / {{ Math.ceil(filteredProjects.length / pageSize) }} 页</span><ElPagination v-model:current-page="page" :page-size="pageSize" :total="filteredProjects.length" layout="prev, next" :pager-count="5" /></div>
        </template>
        <footer class="catalog-footer"><a class="brand" href="#main-content">作品展<span class="brand-point" aria-hidden="true" /></a><a class="btn btn--secondary" href="https://github.com/Yhimhas/patrol-sim/pulls" target="_blank" rel="noopener noreferrer">查看结课提交</a></footer>
      </div>
    </section>
  </main>
  <ElDialog v-model="dialogOpen" :title="selected?.title || '作品介绍'" width="680px" class="project-dialog" align-center append-to-body :z-index="3000" destroy-on-close :close-icon="Close">
    <template v-if="selected"><div class="dialog-meta"><span class="status-label" :class="{ 'is-live': selected.status === 'live' }"><i/>{{ selected.status === 'live' ? '已上线' : '待上线' }}</span><span>PR #{{ selected.prNumber }} · @{{ selected.author }}</span></div><h3>{{ selected.team }}</h3><p>{{ selected.description }}</p><template v-if="selected.completed"><h3>核心功能</h3><p>{{ selected.completed }}</p></template></template>
    <template #footer><div class="dialog-actions"><ElButton tag="a" :href="selected?.submissionUrl" target="_blank" rel="noopener noreferrer" class="btn btn--secondary">查看项目材料 <TopRight class="inline-icon" /></ElButton><ElButton v-if="selected?.status === 'live'" tag="a" :href="selected.demoUrl" class="btn btn--primary">体验作品 <ArrowRight class="inline-icon" /></ElButton><ElButton v-else class="btn btn--secondary" @click="dialogOpen = false">关闭介绍</ElButton></div></template>
  </ElDialog>
</template>
