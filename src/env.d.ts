/// <reference types="vite/client" />

interface ImportMetaEnv {
  readonly VITE_MTPO_URL?: string
  readonly VITE_TONCENTER_URL?: string
}

interface ImportMeta {
  readonly env: ImportMetaEnv
}

declare module "*.svg" {
  const src: string
  export default src
}
