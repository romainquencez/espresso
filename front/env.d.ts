/// <reference types="vite/client" />

interface ImportMetaEnv {
  readonly VITE_TITLE: string
  readonly VITE_DESCRIPTION: string
  readonly VITE_URL: string
  readonly VITE_API_URL: string
  readonly VITE_THEME_COLOR_LIGHT: string
  readonly VITE_THEME_COLOR_DARK: string
  readonly VITE_VERSION: string
}

interface ImportMeta {
  readonly env: ImportMetaEnv
}
