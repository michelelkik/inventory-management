<template>
  <aside
    id="app-sidebar"
    ref="sidebarEl"
    class="app-sidebar"
    :class="{
      'is-rail': isRail,
      'is-drawer': mode === 'drawer',
      'is-open': mode === 'drawer' && open
    }"
    :aria-label="t('nav.menu')"
  >
    <div class="sidebar-logo">
      <span class="logo-mark" aria-hidden="true">{{ logoInitial }}</span>
      <span class="logo-name">{{ t('nav.companyName') }}</span>
    </div>

    <nav class="sidebar-nav">
      <router-link
        v-for="item in items"
        :key="item.to"
        :to="item.to"
        class="sidebar-link"
        :class="{ active: route.path === item.to }"
        :title="isRail ? t(item.key) : null"
        :data-label="t(item.key)"
      >
        <svg
          class="sidebar-icon"
          xmlns="http://www.w3.org/2000/svg"
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          stroke-width="1.75"
          stroke-linecap="round"
          stroke-linejoin="round"
          aria-hidden="true"
        >
          <path v-for="d in item.paths" :key="d" :d="d" />
        </svg>
        <span class="sidebar-label">{{ t(item.key) }}</span>
      </router-link>
    </nav>

    <button
      v-if="mode === 'full'"
      type="button"
      class="collapse-btn"
      :aria-label="collapsed ? t('nav.expand') : t('nav.collapse')"
      :title="collapsed ? t('nav.expand') : t('nav.collapse')"
      :aria-expanded="collapsed ? 'false' : 'true'"
      @click="toggleCollapsed"
    >
      <svg
        class="sidebar-icon"
        xmlns="http://www.w3.org/2000/svg"
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        stroke-width="1.75"
        stroke-linecap="round"
        stroke-linejoin="round"
        aria-hidden="true"
      >
        <template v-if="collapsed">
          <path d="M13 17l5-5-5-5" />
          <path d="M6 17l5-5-5-5" />
        </template>
        <template v-else>
          <path d="M11 17l-5-5 5-5" />
          <path d="M18 17l-5-5 5-5" />
        </template>
      </svg>
      <span class="sidebar-label">{{ t('nav.collapse') }}</span>
    </button>
  </aside>

  <Transition name="backdrop">
    <div v-if="mode === 'drawer' && open" class="sidebar-backdrop" aria-hidden="true" @click="close"></div>
  </Transition>
</template>

<script>
import { ref, computed, watch, nextTick, onMounted, onBeforeUnmount } from 'vue'
import { useRoute } from 'vue-router'
import { useI18n } from '../composables/useI18n'

const STORAGE_KEY = 'sidebarCollapsed'

const NAV_ITEMS = [
  { to: '/', key: 'nav.overview', paths: ['M3 3h7v9H3z', 'M14 3h7v5h-7z', 'M14 12h7v9h-7z', 'M3 16h7v5H3z'] },
  { to: '/inventory', key: 'nav.inventory', paths: ['M21 8l-9-5-9 5v8l9 5 9-5V8z', 'M3 8l9 5 9-5', 'M12 13v8'] },
  {
    to: '/orders',
    key: 'nav.orders',
    paths: [
      'M3 3h2l2.4 12.2a2 2 0 0 0 2 1.6h7.7a2 2 0 0 0 2-1.6L21 7H6',
      'M9 21a1 1 0 1 0 0-2 1 1 0 0 0 0 2z',
      'M18 21a1 1 0 1 0 0-2 1 1 0 0 0 0 2z'
    ]
  },
  { to: '/spending', key: 'nav.finance', paths: ['M12 2v20', 'M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6'] },
  { to: '/demand', key: 'nav.demandForecast', paths: ['M3 17l6-6 4 4 8-8', 'M14 7h7v7'] },
  {
    to: '/reports',
    key: 'nav.reports',
    paths: [
      'M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z',
      'M14 2v6h6',
      'M16 13H8',
      'M16 17H8',
      'M10 9H8'
    ]
  }
]

const readCollapsed = () => {
  try {
    return localStorage.getItem(STORAGE_KEY) === 'true'
  } catch (e) {
    return false
  }
}

const getMode = () => {
  if (typeof window === 'undefined' || !window.matchMedia) return 'full'
  if (window.matchMedia('(max-width: 767.98px)').matches) return 'drawer'
  if (window.matchMedia('(max-width: 1199.98px)').matches) return 'rail'
  return 'full'
}

export default {
  name: 'AppSidebar',
  props: {
    open: { type: Boolean, default: false }
  },
  emits: ['update:open'],
  setup(props, { emit }) {
    const { t } = useI18n()
    const route = useRoute()
    const sidebarEl = ref(null)
    const collapsed = ref(readCollapsed())
    const mode = ref(getMode())

    const isRail = computed(() => mode.value === 'rail' || (mode.value === 'full' && collapsed.value))
    const logoInitial = computed(() => (t('nav.companyName') || '').charAt(0))

    const close = () => {
      if (props.open) emit('update:open', false)
    }

    const toggleCollapsed = () => {
      collapsed.value = !collapsed.value
      try {
        localStorage.setItem(STORAGE_KEY, String(collapsed.value))
      } catch (e) {
        // storage unavailable: keep in-memory state only
      }
    }

    // Element that had focus before the drawer opened (the ☰ button); focus returns there on close.
    let returnFocusEl = null

    const onKeydown = (e) => {
      if (!props.open || mode.value !== 'drawer') return
      if (e.key === 'Escape') {
        close()
        return
      }
      // Focus trap: while the drawer is open, Tab and Shift+Tab cycle inside it.
      if (e.key === 'Tab' && sidebarEl.value) {
        const focusables = sidebarEl.value.querySelectorAll('a[href], button:not([disabled])')
        if (!focusables.length) return
        const first = focusables[0]
        const last = focusables[focusables.length - 1]
        const inside = sidebarEl.value.contains(document.activeElement)
        if (e.shiftKey && (document.activeElement === first || !inside)) {
          e.preventDefault()
          last.focus()
        } else if (!e.shiftKey && (document.activeElement === last || !inside)) {
          e.preventDefault()
          first.focus()
        }
      }
    }

    const mqDrawer = window.matchMedia ? window.matchMedia('(max-width: 767.98px)') : null
    const mqRail = window.matchMedia ? window.matchMedia('(max-width: 1199.98px)') : null
    const onMediaChange = () => {
      mode.value = getMode()
      if (mode.value !== 'drawer') close()
    }

    watch(
      () => route.path,
      () => close()
    )

    watch(
      () => props.open,
      (isOpen) => {
        if (isOpen && mode.value === 'drawer') {
          returnFocusEl = document.activeElement
          nextTick(() => {
            const first = sidebarEl.value && sidebarEl.value.querySelector('.sidebar-link')
            if (first) first.focus()
          })
        } else if (!isOpen && returnFocusEl) {
          // Return focus to the opener (Escape, backdrop click, or route change)
          const el = returnFocusEl
          returnFocusEl = null
          if (document.body.contains(el)) nextTick(() => el.focus())
        }
      }
    )

    onMounted(() => {
      document.addEventListener('keydown', onKeydown)
      if (mqDrawer) mqDrawer.addEventListener('change', onMediaChange)
      if (mqRail) mqRail.addEventListener('change', onMediaChange)
    })

    onBeforeUnmount(() => {
      document.removeEventListener('keydown', onKeydown)
      if (mqDrawer) mqDrawer.removeEventListener('change', onMediaChange)
      if (mqRail) mqRail.removeEventListener('change', onMediaChange)
    })

    return {
      t,
      route,
      sidebarEl,
      items: NAV_ITEMS,
      collapsed,
      mode,
      isRail,
      logoInitial,
      close,
      toggleCollapsed
    }
  }
}
</script>

<style scoped>
.app-sidebar {
  position: fixed;
  top: 0;
  left: 0;
  bottom: 0;
  z-index: 150;
  width: var(--sidebar);
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
  padding: 0.75rem;
  background: var(--card);
  border-right: 1px solid var(--line);
  transition:
    width 200ms ease,
    transform 200ms ease;
}

.app-sidebar.is-rail {
  width: var(--rail);
}

/* Logo */
.sidebar-logo {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  height: calc(var(--topbar) - 0.75rem);
  padding: 0 0.25rem;
  margin-bottom: 0.5rem;
  overflow: hidden;
}

.logo-mark {
  flex-shrink: 0;
  width: 36px;
  height: 36px;
  display: flex;
  align-items: center;
  justify-content: center;
  border-radius: 10px;
  background: var(--accent);
  color: var(--card);
  font-weight: 700;
  font-size: 1rem;
}

.logo-name {
  font-size: 0.938rem;
  font-weight: 700;
  color: var(--ink);
  letter-spacing: -0.01em;
  white-space: nowrap;
}

/* Nav */
.sidebar-nav {
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
}

.sidebar-link,
.collapse-btn {
  position: relative;
  display: flex;
  align-items: center;
  gap: 0.75rem;
  min-height: 40px;
  padding: 0 0.75rem;
  border-radius: 8px;
  color: var(--ink-2);
  font-size: 0.875rem;
  font-weight: 500;
  text-decoration: none;
  white-space: nowrap;
  transition:
    background-color 200ms ease,
    color 200ms ease;
}

.sidebar-link:hover,
.collapse-btn:hover {
  background: var(--bg);
  color: var(--ink);
}

.sidebar-link.active {
  background: var(--accent-soft);
  color: var(--accent-ink);
  font-weight: 600;
}

.sidebar-link.active::before {
  content: '';
  position: absolute;
  left: 0;
  top: 8px;
  bottom: 8px;
  width: 3px;
  border-radius: 0 3px 3px 0;
  background: var(--accent);
}

.sidebar-link.active .sidebar-icon {
  color: var(--accent);
}

.sidebar-icon {
  flex-shrink: 0;
  width: 20px;
  height: 20px;
}

.sidebar-link:focus-visible,
.collapse-btn:focus-visible {
  outline: 2px solid var(--accent);
  outline-offset: 2px;
}

/* Collapse button */
.collapse-btn {
  margin-top: auto;
  width: 100%;
  border: none;
  background: transparent;
  font-family: inherit;
  color: var(--mute);
  cursor: pointer;
}

/* Rail: icons only, labels hidden visually but kept for screen readers */
.is-rail .sidebar-logo {
  justify-content: center;
  padding: 0;
}

.is-rail .sidebar-link,
.is-rail .collapse-btn {
  justify-content: center;
  padding: 0;
}

.is-rail .logo-name,
.is-rail .sidebar-label {
  position: absolute;
  width: 1px;
  height: 1px;
  overflow: hidden;
  clip: rect(0 0 0 0);
  white-space: nowrap;
}

/* Rail tooltip */
.is-rail .sidebar-link::after {
  content: attr(data-label);
  position: absolute;
  left: calc(100% + 10px);
  top: 50%;
  transform: translateY(-50%);
  padding: 0.375rem 0.625rem;
  border-radius: 6px;
  background: var(--ink);
  color: var(--card);
  font-size: 0.75rem;
  font-weight: 500;
  white-space: nowrap;
  pointer-events: none;
  opacity: 0;
  transition: opacity 150ms ease;
}

.is-rail .sidebar-link:hover::after,
.is-rail .sidebar-link:focus-visible::after {
  opacity: 1;
}

/* Drawer (< 768px) */
.app-sidebar.is-drawer {
  z-index: 1100;
  width: var(--sidebar);
  transform: translateX(-100%);
  visibility: hidden;
  transition:
    transform 200ms ease,
    visibility 0s linear 200ms;
}

.app-sidebar.is-drawer.is-open {
  transform: translateX(0);
  visibility: visible;
  box-shadow: 0 10px 30px rgba(15, 23, 42, 0.2);
  transition:
    transform 200ms ease,
    visibility 0s;
}

.sidebar-backdrop {
  position: fixed;
  inset: 0;
  z-index: 1090;
  background: rgba(15, 23, 42, 0.45);
}

.backdrop-enter-active,
.backdrop-leave-active {
  transition: opacity 200ms ease;
}

.backdrop-enter-from,
.backdrop-leave-to {
  opacity: 0;
}

@media (prefers-reduced-motion: reduce) {
  .app-sidebar,
  .app-sidebar.is-drawer,
  .app-sidebar.is-drawer.is-open,
  .sidebar-link,
  .collapse-btn,
  .is-rail .sidebar-link::after,
  .backdrop-enter-active,
  .backdrop-leave-active {
    transition: none;
  }
}
</style>
