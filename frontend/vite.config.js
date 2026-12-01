import { defineConfig } from "vite";
import vue from "@vitejs/plugin-vue";

export default defineConfig({
  plugins: [vue()],
  server: {
    port: 5173,
    strictPort: true,
    proxy: {
      "/g/": {
        target: "https://pg.talang.team",
        changeOrigin: true,
      },
    },
  },
});
