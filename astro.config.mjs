import { defineConfig } from 'astro/config';
import fs from 'node:fs';
import path from 'node:path';
import { unified } from '@astrojs/markdown-remark';
import sitemap from '@astrojs/sitemap';
import tailwindcss from '@tailwindcss/vite';
import remarkMath from 'remark-math';
import rehypeTex2math from './src/lib/rehype-tex2math.mjs';
import rehypeFigureCaption from './src/lib/rehype-figure-caption.mjs';

const SITE = 'https://bitsbyteslab.com';

function collectContentLastmod() {
  const map = new Map();
  const blogLocales = [
    { dir: 'zh', prefix: '/blog' },
    { dir: 'en', prefix: '/en/blog' },
  ];

  for (const { dir, prefix } of blogLocales) {
    const dirPath = path.resolve(`./src/content/blog/${dir}`);
    if (!fs.existsSync(dirPath)) continue;
    for (const file of fs.readdirSync(dirPath)) {
      if (!file.endsWith('.md')) continue;
      const raw = fs.readFileSync(path.join(dirPath, file), 'utf-8');
      const fmMatch = raw.match(/^---\n([\s\S]*?)\n---/);
      if (!fmMatch) continue;
      const fm = fmMatch[1];
      const slug = fm.match(/^translationSlug:\s*["']?([^"'\n]+)["']?/m)?.[1]?.trim();
      const updated = fm.match(/^updatedDate:\s*["']?([^"'\n]+)["']?/m)?.[1]?.trim();
      const pub = fm.match(/^pubDate:\s*["']?([^"'\n]+)["']?/m)?.[1]?.trim();
      const dateStr = updated || pub;
      if (slug && dateStr) {
        const parsed = new Date(dateStr);
        if (!Number.isNaN(parsed.valueOf())) {
          map.set(`${SITE}${prefix}/${slug}/`, parsed.toISOString());
        }
      }
    }
  }

  const projectLocales = [
    { dir: 'zh', prefix: '/projects' },
    { dir: 'en', prefix: '/en/projects' },
  ];

  for (const { dir, prefix } of projectLocales) {
    const dirPath = path.resolve(`./src/content/projects/${dir}`);
    if (!fs.existsSync(dirPath)) continue;
    for (const file of fs.readdirSync(dirPath)) {
      if (!file.endsWith('.md')) continue;
      const raw = fs.readFileSync(path.join(dirPath, file), 'utf-8');
      const fmMatch = raw.match(/^---\n([\s\S]*?)\n---/);
      if (!fmMatch) continue;
      const fm = fmMatch[1];
      const slug = fm.match(/^projectSlug:\s*["']?([^"'\n]+)["']?/m)?.[1]?.trim();
      const updated = fm.match(/^updatedDate:\s*["']?([^"'\n]+)["']?/m)?.[1]?.trim();
      if (slug && updated) {
        const parsed = new Date(updated);
        if (!Number.isNaN(parsed.valueOf())) {
          map.set(`${SITE}${prefix}/${slug}/`, parsed.toISOString());
        }
      }
    }
  }

  return map;
}

const contentLastmod = collectContentLastmod();

function readSiteLastmod() {
  try {
    const raw = fs.readFileSync(path.resolve('./src/data/github-profile.json'), 'utf-8');
    const parsed = JSON.parse(raw);
    if (parsed?.fetchedAt) return new Date(parsed.fetchedAt).toISOString();
  } catch {
    // ignore
  }
  return undefined;
}

const siteLastmod = readSiteLastmod();

// https://astro.build/config
export default defineConfig({
  site: SITE,
  integrations: [
    sitemap({
      filter: (page) => !page.endsWith('/404/') && !page.endsWith('/404.html'),
      i18n: {
        defaultLocale: 'zh',
        locales: {
          zh: 'zh-CN',
          en: 'en',
        },
      },
      serialize(item) {
        const itemLastmod = contentLastmod.get(item.url);
        if (itemLastmod) {
          item.lastmod = itemLastmod;
        } else if (siteLastmod) {
          item.lastmod = siteLastmod;
        }
        return item;
      },
    }),
  ],
  i18n: {
    defaultLocale: 'zh',
    locales: ['zh', 'en'],
    routing: {
      prefixDefaultLocale: false,
    },
  },
  markdown: {
    processor: unified({
      remarkPlugins: [remarkMath],
      rehypePlugins: [rehypeTex2math, rehypeFigureCaption],
    }),
    shikiConfig: {
      themes: {
        light: 'github-light-default',
        dark: 'github-dark-default',
      },
      wrap: false,
    },
  },
  vite: {
    plugins: [tailwindcss()],
  },
  experimental: {
    parallelPrerender: true,
  },
});
