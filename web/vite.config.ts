import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

export default defineConfig({
  plugins: [react()],
  server: {
    host: "127.0.0.1",
    port: 5173,
    fs: {
      // The project itself plus the shared cue WAVs in ../sounds.
      allow: [".", "../sounds"],
    },
    proxy: {
      "/api": {
        target: "http://127.0.0.1:8780",
        changeOrigin: false,
      },
    },
  },
  build: {
    outDir: "dist",
    sourcemap: false,
    // One bundle served from localhost: splitting it would not make it load
    // any faster, so the default 500 kB warning is only noise here.
    chunkSizeWarningLimit: 700,
  },
});
