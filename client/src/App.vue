<template>
  <div class="app">
    <AppSidebar v-model:open="drawerOpen" />

    <div class="main-col">
      <header class="topbar">
        <div class="topbar-left">
          <button
            type="button"
            class="menu-btn"
            :aria-label="t('nav.menu')"
            aria-controls="app-sidebar"
            :aria-expanded="drawerOpen ? 'true' : 'false'"
            @click="drawerOpen = true"
          >
            <svg
              xmlns="http://www.w3.org/2000/svg"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              stroke-width="1.75"
              stroke-linecap="round"
              stroke-linejoin="round"
              aria-hidden="true"
            >
              <path d="M4 6h16" />
              <path d="M4 12h16" />
              <path d="M4 18h16" />
            </svg>
          </button>
          <span class="topbar-title">{{ pageName }}</span>
        </div>
        <div class="topbar-right">
          <LanguageSwitcher />
          <ProfileMenu @show-profile-details="showProfileDetails = true" @show-tasks="showTasks = true" />
        </div>
      </header>
      <FilterBar />
      <main class="main-content">
        <router-view />
      </main>
    </div>

    <ProfileDetailsModal :is-open="showProfileDetails" @close="showProfileDetails = false" />

    <TasksModal
      :is-open="showTasks"
      :tasks="tasks"
      @close="showTasks = false"
      @add-task="addTask"
      @delete-task="deleteTask"
      @toggle-task="toggleTask"
    />
  </div>
</template>

<script>
import { ref, onMounted, computed } from 'vue'
import { useRoute } from 'vue-router'
import { api } from './api'
import { useAuth } from './composables/useAuth'
import { useI18n } from './composables/useI18n'
import FilterBar from './components/FilterBar.vue'
import ProfileMenu from './components/ProfileMenu.vue'
import ProfileDetailsModal from './components/ProfileDetailsModal.vue'
import TasksModal from './components/TasksModal.vue'
import LanguageSwitcher from './components/LanguageSwitcher.vue'
import AppSidebar from './components/AppSidebar.vue'

// Route path -> nav i18n key, shared with the sidebar labels
const PAGE_KEYS = {
  '/': 'nav.overview',
  '/inventory': 'nav.inventory',
  '/orders': 'nav.orders',
  '/spending': 'nav.finance',
  '/demand': 'nav.demandForecast',
  '/reports': 'nav.reports'
}

export default {
  name: 'App',
  components: {
    FilterBar,
    ProfileMenu,
    ProfileDetailsModal,
    TasksModal,
    LanguageSwitcher,
    AppSidebar
  },
  setup() {
    const { currentUser } = useAuth()
    const { t } = useI18n()
    const showProfileDetails = ref(false)
    const showTasks = ref(false)
    const route = useRoute()
    const drawerOpen = ref(false)
    const pageName = computed(() => {
      const key = PAGE_KEYS[route.path]
      return key ? t(key) : ''
    })
    const apiTasks = ref([])

    // Merge mock tasks from currentUser with API tasks
    const tasks = computed(() => {
      return [...currentUser.value.tasks, ...apiTasks.value]
    })

    const loadTasks = async () => {
      try {
        apiTasks.value = await api.getTasks()
      } catch (err) {
        console.error('Failed to load tasks:', err)
      }
    }

    const addTask = async (taskData) => {
      try {
        const newTask = await api.createTask(taskData)
        // Add new task to the beginning of the array
        apiTasks.value.unshift(newTask)
      } catch (err) {
        console.error('Failed to add task:', err)
      }
    }

    const deleteTask = async (taskId) => {
      try {
        // Check if it's a mock task (from currentUser)
        const isMockTask = currentUser.value.tasks.some((t) => t.id === taskId)

        if (isMockTask) {
          // Remove from mock tasks
          const index = currentUser.value.tasks.findIndex((t) => t.id === taskId)
          if (index !== -1) {
            currentUser.value.tasks.splice(index, 1)
          }
        } else {
          // Remove from API tasks
          await api.deleteTask(taskId)
          apiTasks.value = apiTasks.value.filter((t) => t.id !== taskId)
        }
      } catch (err) {
        console.error('Failed to delete task:', err)
      }
    }

    const toggleTask = async (taskId) => {
      try {
        // Check if it's a mock task (from currentUser)
        const mockTask = currentUser.value.tasks.find((t) => t.id === taskId)

        if (mockTask) {
          // Toggle mock task status
          mockTask.status = mockTask.status === 'pending' ? 'completed' : 'pending'
        } else {
          // Toggle API task
          const updatedTask = await api.toggleTask(taskId)
          const index = apiTasks.value.findIndex((t) => t.id === taskId)
          if (index !== -1) {
            apiTasks.value[index] = updatedTask
          }
        }
      } catch (err) {
        console.error('Failed to toggle task:', err)
      }
    }

    onMounted(loadTasks)

    return {
      t,
      drawerOpen,
      pageName,
      showProfileDetails,
      showTasks,
      tasks,
      addTask,
      deleteTask,
      toggleTask
    }
  }
}
</script>

<style>
:root {
  --accent: #4f46e5;
  --accent-soft: #eef2ff;
  --accent-ink: #3730a3;
  --ink: #0f172a;
  --ink-2: #334155;
  --mute: #64748b;
  --line: #e2e8f0;
  --bg: #f8fafc;
  --card: #fff;
  --ok: #16a34a;
  --warn: #d97706;
  --bad: #dc2626;
  --radius: 12px;
  --sidebar: 240px;
  --rail: 72px;
  --topbar: 56px;
  --gap: 24px;
}

* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

body {
  font-family:
    'Inter',
    -apple-system,
    BlinkMacSystemFont,
    'Segoe UI',
    Roboto,
    Oxygen,
    Ubuntu,
    Cantarell,
    sans-serif;
  background: var(--bg);
  color: var(--ink);
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
}

/* Visible focus on every interactive element (skill rule 9) */
a:focus-visible,
button:focus-visible,
input:focus-visible,
select:focus-visible,
textarea:focus-visible,
summary:focus-visible {
  outline: 2px solid var(--accent);
  outline-offset: 2px;
}

.app {
  min-height: 100vh;
}

/* Shell: the main column shifts with the sidebar width.
   AppSidebar renders before .main-col and sets is-rail / is-drawer on itself. */
.main-col {
  display: flex;
  flex-direction: column;
  min-height: 100vh;
  min-width: 0;
  margin-left: var(--sidebar);
  transition: margin-left 200ms ease;
}

.app-sidebar.is-rail ~ .main-col {
  margin-left: var(--rail);
}

.app-sidebar.is-drawer ~ .main-col {
  margin-left: 0;
}

.topbar {
  position: sticky;
  top: 0;
  z-index: 100;
  height: var(--topbar);
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 1rem;
  padding: 0 2rem;
  background: var(--card);
  border-bottom: 1px solid var(--line);
}

.topbar-left,
.topbar-right {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  min-width: 0;
}

.topbar-title {
  font-size: 0.938rem;
  font-weight: 600;
  color: var(--ink);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.menu-btn {
  display: none;
  align-items: center;
  justify-content: center;
  width: 40px;
  height: 40px;
  border: 1px solid var(--line);
  border-radius: 8px;
  background: var(--card);
  color: var(--ink-2);
  cursor: pointer;
  flex-shrink: 0;
}

.menu-btn:hover {
  background: var(--bg);
  color: var(--ink);
}

.menu-btn svg {
  width: 20px;
  height: 20px;
}

@media (max-width: 767.98px) {
  .menu-btn {
    display: inline-flex;
  }

  .topbar {
    padding: 0 1rem;
  }
}

@media (prefers-reduced-motion: reduce) {
  .main-col {
    transition: none;
  }
}

.main-content {
  flex: 1;
  max-width: 1600px;
  width: 100%;
  margin: 0 auto;
  padding: var(--gap) 2rem;
}

@media (max-width: 767.98px) {
  .main-content {
    padding: 1rem;
  }
}

.page-header {
  margin-bottom: var(--gap);
}

.page-header h2 {
  font-size: 1.75rem;
  font-weight: 700;
  color: var(--ink);
  margin-bottom: 0.25rem;
  letter-spacing: -0.025em;
}

.page-header p {
  color: var(--mute);
  font-size: 0.875rem;
}

/* KPI strip: at most 5 cards per row (skill rule 2) */
.stats-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(max(200px, calc((100% - 4 * var(--gap)) / 5)), 1fr));
  gap: var(--gap);
  margin-bottom: var(--gap);
}

.stat-card {
  background: var(--card);
  padding: 1.25rem;
  border-radius: var(--radius);
  border: 1px solid var(--line);
  transition: box-shadow 200ms ease;
}

.stat-card:hover {
  box-shadow: 0 4px 12px rgba(15, 23, 42, 0.06);
}

.stat-label {
  color: var(--mute);
  font-size: 0.813rem;
  font-weight: 500;
  margin-bottom: 0.5rem;
}

.stat-value {
  font-size: 1.875rem;
  line-height: 1.15;
  font-weight: 700;
  color: var(--ink);
  letter-spacing: -0.02em;
  font-variant-numeric: tabular-nums;
}

/* Status shows as colour plus a left border (skill rule 4) */
.stat-card.warning {
  border-left: 3px solid var(--warn);
}

.stat-card.warning .stat-value {
  color: var(--warn);
}

.stat-card.success {
  border-left: 3px solid var(--ok);
}

.stat-card.success .stat-value {
  color: var(--ok);
}

.stat-card.danger {
  border-left: 3px solid var(--bad);
}

.stat-card.danger .stat-value {
  color: var(--bad);
}

.stat-card.info {
  border-left: 3px solid var(--accent);
}

.stat-card.info .stat-value {
  color: var(--accent);
}

.card {
  background: var(--card);
  border-radius: var(--radius);
  padding: 1.25rem;
  border: 1px solid var(--line);
  margin-bottom: var(--gap);
  transition: box-shadow 200ms ease;
}

.card:hover {
  box-shadow: 0 4px 12px rgba(15, 23, 42, 0.05);
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  flex-wrap: wrap;
  gap: 0.75rem;
  margin-bottom: 1rem;
  padding-bottom: 0.875rem;
  border-bottom: 1px solid var(--line);
}

.card-title {
  font-size: 1rem;
  font-weight: 600;
  color: var(--ink);
  letter-spacing: -0.01em;
}

.table-container {
  overflow-x: auto;
}

table {
  width: 100%;
  border-collapse: collapse;
}

thead {
  background: var(--bg);
  border-top: 1px solid var(--line);
  border-bottom: 1px solid var(--line);
}

th {
  text-align: left;
  padding: 0.625rem 0.75rem;
  font-weight: 600;
  color: var(--mute);
  font-size: 0.75rem;
  text-transform: uppercase;
  letter-spacing: 0.04em;
  white-space: nowrap;
}

td {
  padding: 0.625rem 0.75rem;
  border-top: 1px solid var(--line);
  color: var(--ink-2);
  font-size: 0.875rem;
  font-variant-numeric: tabular-nums;
}

tbody tr {
  transition: background-color 150ms ease;
}

tbody tr:hover {
  background: var(--bg);
}

/* Badges: tinted pill, word inside (skill rule 4) */
.badge {
  display: inline-block;
  padding: 0.25rem 0.625rem;
  border-radius: 999px;
  font-size: 0.75rem;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.02em;
  white-space: nowrap;
}

.badge.success,
.badge.increasing {
  background: color-mix(in srgb, var(--ok) 12%, var(--card));
  color: color-mix(in srgb, var(--ok) 70%, var(--ink));
}

.badge.warning,
.badge.medium {
  background: color-mix(in srgb, var(--warn) 14%, var(--card));
  color: color-mix(in srgb, var(--warn) 70%, var(--ink));
}

.badge.danger,
.badge.decreasing,
.badge.high {
  background: color-mix(in srgb, var(--bad) 12%, var(--card));
  color: color-mix(in srgb, var(--bad) 75%, var(--ink));
}

.badge.info,
.badge.stable,
.badge.low {
  background: var(--accent-soft);
  color: var(--accent-ink);
}

.loading {
  text-align: center;
  padding: 3rem;
  color: var(--mute);
  font-size: 0.938rem;
}

.error {
  background: color-mix(in srgb, var(--bad) 6%, var(--card));
  border: 1px solid color-mix(in srgb, var(--bad) 25%, var(--card));
  border-left: 3px solid var(--bad);
  color: color-mix(in srgb, var(--bad) 75%, var(--ink));
  padding: 1rem;
  border-radius: var(--radius);
  margin: 1rem 0;
  font-size: 0.938rem;
}
</style>
