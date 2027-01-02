<template>
  <div class="random-manga cards">
    <div class="head">
      <div class="title">
        <span class="dot"></span>
        随机漫游
      </div>
      <div class="sub">选平台和标签，随机挑一本</div>
    </div>

    <div class="row">
      <span class="label">平台</span>
      <div class="chips">
        <button
          v-for="p in platforms"
          :key="p.key"
          type="button"
          :class="{ chip: true, active: selected.includes(p.key) }"
          @click="togglePlatform(p.key)"
        >
          {{ p.name }}
        </button>
      </div>
    </div>

    <div class="row">
      <span class="label">标签</span>
      <div class="chips wrap">
        <button
          v-for="t in tags"
          :key="t"
          type="button"
          :class="{ chip: true, active: tag === t }"
          @click="tag = t"
        >
          {{ t }}
        </button>
      </div>
    </div>

    <div class="actions">
      <button class="primary" type="button" :disabled="loading" @click="roll">
        <span v-if="loading" class="loading-dot"></span>
        {{ loading ? "搜索中…" : "随机来一本" }}
      </button>
      <a v-if="result" class="ghost" :href="resultLink" target="_blank" rel="noopener">去阅读</a>
    </div>

    <Transition name="fade">
      <div v-if="result" class="result">
        <div class="cover" @click="blurCover = !blurCover">
          <img
            v-if="result.cover && !coverFail"
            :src="result.cover"
            alt=""
            referrerpolicy="no-referrer"
            :class="{ blurred: blurCover }"
            @error="coverFail = true"
          />
          <div v-else class="cover-fallback">{{ platformName(result.platform) }}</div>
        </div>
        <div class="meta">
          <div class="name" :title="result.title">{{ result.title }}</div>
          <div class="tags">{{ (result.tags || []).slice(0, 3).join(" · ") }}</div>
          <div class="plat">{{ platformName(result.platform) }}</div>
        </div>
      </div>
    </Transition>

    <div v-if="error" class="error">{{ error }}</div>
    <div class="note">内容来自第三方聚合站，可能包含成人内容</div>
  </div>
</template>

<script setup>
const SPACE = "https://soliar-mango-searchplus.hf.space";

const platforms = [
  { key: "jm", name: "JM" },
  { key: "eh", name: "EH" },
  { key: "pixiv", name: "Pixiv" },
];

const tags = [
  "百合",
  "恋爱",
  "校园",
  "奇幻",
  "科幻",
  "治愈",
  "搞笑",
  "悬疑",
  "冒险",
  "日常",
  "女装",
  "魔法",
];

const selected = ref(["jm", "pixiv"]);
const tag = ref("百合");
const loading = ref(false);
const error = ref("");
const result = ref(null);
const blurCover = ref(true);
const coverFail = ref(false);

const resultLink = computed(() => (result.value ? `${SPACE}${result.value.url}` : "#"));

const platformName = (p) => ({ jm: "JM", eh: "E-Hentai", pixiv: "Pixiv" })[p] || p;

const togglePlatform = (key) => {
  const i = selected.value.indexOf(key);
  if (i >= 0) {
    if (selected.value.length > 1) selected.value.splice(i, 1);
  } else {
    selected.value.push(key);
  }
};

// 读取 SSE 流，收集结果后随机取一本
const collect = async (keyword, signal) => {
  const res = await fetch(`${SPACE}/stream_search?search=${encodeURIComponent(keyword)}`, { signal });
  if (!res.ok || !res.body) throw new Error("接口返回异常");

  const reader = res.body.getReader();
  const decoder = new TextDecoder();
  const items = [];
  const started = Date.now();
  let buffer = "";
  let stopped = false;

  const stop = () => {
    stopped = true;
    reader.cancel().catch(() => {});
  };

  while (!stopped) {
    const { done, value } = await reader.read();
    if (done) break;
    buffer += decoder.decode(value, { stream: true });

    let idx = buffer.indexOf("\n\n");
    while (idx >= 0) {
      const chunk = buffer.slice(0, idx);
      buffer = buffer.slice(idx + 2);
      const line = chunk.split("\n").find((l) => l.startsWith("data:"));
      if (line) {
        try {
          const d = JSON.parse(line.slice(5).trim());
          if (d.event === "finish") {
            stop();
            break;
          }
          if (d.url && selected.value.includes(d.platform)) items.push(d);
        } catch {
          /* 忽略坏包 */
        }
      }
      idx = buffer.indexOf("\n\n");
    }

    if (items.length >= 30 || Date.now() - started > 7000) stop();
  }

  return items;
};

const roll = async () => {
  if (loading.value) return;
  loading.value = true;
  error.value = "";
  const ctrl = new AbortController();
  const timer = setTimeout(() => ctrl.abort(), 15000);

  try {
    const items = await collect(tag.value, ctrl.signal);
    if (!items.length) throw new Error("没有搜到结果，换个标签试试");
    result.value = items[Math.floor(Math.random() * items.length)];
    blurCover.value = true;
    coverFail.value = false;
  } catch (e) {
    error.value =
      e?.name === "AbortError" ? "请求超时，换个标签再试一次" : e?.message || "请求失败";
  } finally {
    clearTimeout(timer);
    loading.value = false;
  }
};
</script>

<style lang="scss" scoped>
.random-manga {
  width: 100%;
  max-width: 460px;
  padding: 18px 20px 16px;
  margin-top: 1rem;
  animation: fade 0.5s;

  .head {
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    gap: 8px;

    .title {
      display: flex;
      align-items: center;
      gap: 8px;
      font-size: 1.05rem;
      font-weight: 600;
      letter-spacing: 0.02em;

      .dot {
        width: 8px;
        height: 8px;
        border-radius: 50%;
        background: linear-gradient(135deg, var(--accent-1), var(--accent-2));
        box-shadow: 0 0 12px var(--accent-2);
      }
    }

    .sub {
      font-size: 0.75rem;
      opacity: 0.62;
    }
  }

  .row {
    display: flex;
    align-items: flex-start;
    gap: 10px;
    margin-top: 12px;

    .label {
      flex: none;
      font-size: 0.75rem;
      opacity: 0.62;
      padding-top: 6px;
      width: 28px;
    }
  }

  .chips {
    display: flex;
    align-items: center;
    gap: 6px;
    overflow-x: auto;
    scrollbar-width: none;
    padding-bottom: 2px;

    &::-webkit-scrollbar {
      display: none;
    }

    &.wrap {
      flex-wrap: wrap;
      overflow: visible;
    }
  }

  .chip {
    flex: none;
    padding: 4px 11px;
    font-size: 0.76rem;
    color: rgb(255 255 255 / 78%);
    border: 1px solid rgb(255 255 255 / 16%);
    border-radius: 999px;
    background: rgb(255 255 255 / 6%);
    cursor: pointer;
    transition: 0.25s;

    &:hover {
      background: rgb(255 255 255 / 14%);
      border-color: rgb(255 255 255 / 28%);
    }

    &.active {
      color: #fff;
      background: linear-gradient(135deg, var(--accent-1), var(--accent-2));
      border-color: transparent;
      box-shadow: 0 4px 14px rgb(0 0 0 / 28%);
    }
  }

  .actions {
    display: flex;
    align-items: center;
    gap: 10px;
    margin-top: 14px;
  }

  .primary {
    flex: 1;
    height: 38px;
    border: none;
    border-radius: 12px;
    font-size: 0.9rem;
    font-weight: 600;
    color: #fff;
    background: linear-gradient(135deg, var(--accent-1), var(--accent-2));
    cursor: pointer;
    box-shadow: 0 8px 22px rgb(0 0 0 / 28%);
    transition: 0.25s;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 8px;

    &:hover:not(:disabled) {
      filter: brightness(1.08);
      transform: translateY(-1px);
    }

    &:disabled {
      opacity: 0.75;
      cursor: progress;
    }
  }

  .loading-dot {
    width: 12px;
    height: 12px;
    border: 2px solid rgb(255 255 255 / 40%);
    border-top-color: #fff;
    border-radius: 50%;
    animation: spin 0.8s linear infinite;
  }

  .ghost {
    flex: none;
    height: 38px;
    padding: 0 16px;
    display: flex;
    align-items: center;
    border-radius: 12px;
    font-size: 0.85rem;
    color: #fff;
    border: 1px solid rgb(255 255 255 / 22%);
    background: rgb(255 255 255 / 8%);
    transition: 0.25s;

    &:hover {
      background: rgb(255 255 255 / 16%);
      text-decoration: none;
    }
  }

  .result {
    display: flex;
    gap: 12px;
    margin-top: 14px;
    padding-top: 14px;
    border-top: 1px solid rgb(255 255 255 / 12%);
  }

  .cover {
    flex: none;
    width: 62px;
    height: 84px;
    border-radius: 10px;
    overflow: hidden;
    background: rgb(255 255 255 / 8%);
    cursor: pointer;

    img {
      width: 100%;
      height: 100%;
      object-fit: cover;
      transition: filter 0.3s;
      &.blurred {
        filter: blur(8px) saturate(0.8);
      }
    }

    .cover-fallback {
      width: 100%;
      height: 100%;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 0.7rem;
      opacity: 0.6;
    }
  }

  .meta {
    min-width: 0;
    display: flex;
    flex-direction: column;
    justify-content: center;
    gap: 4px;

    .name {
      font-size: 0.92rem;
      font-weight: 600;
      overflow: hidden;
      text-overflow: ellipsis;
      white-space: nowrap;
    }

    .tags {
      font-size: 0.74rem;
      opacity: 0.66;
      overflow: hidden;
      text-overflow: ellipsis;
      white-space: nowrap;
    }

    .plat {
      align-self: flex-start;
      font-size: 0.68rem;
      padding: 1px 8px;
      border-radius: 999px;
      background: rgb(255 255 255 / 12%);
      opacity: 0.9;
    }
  }

  .error {
    margin-top: 10px;
    font-size: 0.78rem;
    color: #ffb4b4;
  }

  .note {
    margin-top: 10px;
    font-size: 0.68rem;
    opacity: 0.45;
  }

  @media (max-width: 720px) {
    max-width: 100%;
    padding: 16px;
  }
}

@keyframes spin {
  to {
    transform: rotate(360deg);
  }
}
</style>
