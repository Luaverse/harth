<script setup lang="ts">
import { ref } from "vue"
import { withBase } from "vitepress"

const props = defineProps<{
  items: { label: string; src: string; alt?: string }[]
}>()

const active = ref(0)
</script>

<template>
  <div class="shot-gallery">
    <div class="shot-tabs" role="tablist" aria-label="Screenshots">
      <button
        v-for="(item, i) in items"
        :key="item.src"
        type="button"
        class="shot-tab"
        :class="{ active: i === active }"
        role="tab"
        :aria-selected="i === active"
        @click="active = i"
      >
        {{ item.label }}
      </button>
    </div>
    <div class="shot-panel" role="tabpanel">
      <img :src="withBase(items[active].src)" :alt="items[active].alt || items[active].label" />
    </div>
  </div>
</template>

<style scoped>
.shot-gallery {
  margin: 24px 0 8px;
  border: 1px solid var(--vp-c-divider);
  border-radius: 12px;
  overflow: hidden;
  background: var(--vp-c-bg-soft);
}

.shot-tabs {
  display: flex;
  gap: 4px;
  padding: 6px 8px;
  border-bottom: 1px solid var(--vp-c-divider);
  overflow-x: auto;
}

.shot-tab {
  padding: 4px 12px;
  border-radius: 6px;
  font-size: 13px;
  font-weight: 500;
  color: var(--vp-c-text-2);
  white-space: nowrap;
  transition: color 0.2s, background-color 0.2s;
}

.shot-tab:hover {
  color: var(--vp-c-text-1);
}

.shot-tab.active {
  color: var(--vp-c-brand-1);
  background: var(--vp-c-bg);
  font-weight: 600;
  box-shadow: 0 1px 2px rgba(0, 0, 0, 0.08);
}

.shot-panel {
  display: flex;
  justify-content: center;
  padding: 16px;
}

.shot-panel img {
  width: 100%;
  height: auto;
  border-radius: 8px;
  border: 1px solid var(--vp-c-divider);
}
</style>
