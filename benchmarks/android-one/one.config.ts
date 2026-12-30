import type { OneProjectOptions } from 'one'

export default {
  app: { name: 'Framebind One Twin', version: '1.0.0' },
  web: { defaultRenderMode: 'spa' },
  native: {
    app: {
      ios: { bundleId: 'dev.framebind.onetwin' },
      android: { applicationId: 'dev.framebind.onetwin' },
    },
  },
} satisfies OneProjectOptions
