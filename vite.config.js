import { defineConfig } from 'vite';
import tailwindcss from '@tailwindcss/vite';
import { resolve } from 'path';

export default defineConfig({
  plugins: [tailwindcss()],
  build: {
    rollupOptions: {
      input: {
        main: resolve(__dirname, 'index.html'),
        tracker: resolve(__dirname, 'tracker.html'),
        docs: resolve(__dirname, 'docs.html'),
        pages: resolve(__dirname, 'pages.html'),
        builder: resolve(__dirname, 'builder.html'),
        media: resolve(__dirname, 'media.html'),
        menu: resolve(__dirname, 'menu.html'),
        settings: resolve(__dirname, 'settings.html'),
        community: resolve(__dirname, 'community.html'),
      },
    },
  },
});
