import type { APIRoute } from 'astro';
import { getCollection } from 'astro:content';
import { CLOSED_SOURCE_PROJECTS, ESPRESSO_PROJECTS } from '../data/projects';

export const GET: APIRoute = async ({ site }) => {
  const origin = site?.origin || 'https://bitsbyteslab.com';
  const allPosts = (await getCollection('blog')).sort(
    (a, b) => b.data.pubDate.valueOf() - a.data.pubDate.valueOf()
  );
  const projectDocs = await getCollection('projects');

  const sections: string[] = [
    `# bitsbyteslab — Full Technical Corpus (llms-full.txt)`,
    ``,
    `> Complete plain-Markdown compilation of bitsbyteslab indie dev projects, open-source GitHub repositories, and bilingual (zh-CN / EN) technical sharing essays for LLM context windows, AI search indexing, and local RAG ingestion.`,
    ``,
    `- Canonical Index: ${origin}/llms.txt`,
    `- GitHub Profile: https://github.com/twn39`,
    ``,
    `================================================================================`,
    `PART 1: OPEN SOURCE REPOSITORY SPECIFICATIONS`,
    `================================================================================`,
    ``,
  ];

  for (const proj of ESPRESSO_PROJECTS) {
    const enDoc = projectDocs.find((d) => d.data.projectSlug === proj.slug && d.data.lang === 'en');
    const normalizedEnBody = enDoc?.body
      ? enDoc.body.replace(/\]\(\/((?!\/)[^)\s]+)\)/g, `](${origin}/$1)`).trim()
      : '';

    sections.push(
      `## Repository: ${proj.repo} (${proj.version})`,
      `- Project Page (EN / ZH): ${origin}/en/projects/${proj.slug}/ | ${origin}/projects/${proj.slug}/`,
      `- Markdown Endpoints (EN / ZH): ${origin}/en/projects/${proj.slug}.md | ${origin}/projects/${proj.slug}.md`,
      `- GitHub URL: ${proj.repoUrl}`,
      ...(proj.docsUrl ? [`- Full Docs: ${proj.docsUrl}`] : []),
      `- Primary Language: ${proj.primaryLang} | License: ${proj.license} | Stars: ${proj.stars}`,
      `- Runtime Platform: ${proj.runtimePlatform}`,
      `- EN Summary: ${proj.i18n.en.tagline} — ${proj.i18n.en.summary}`,
      `- ZH Summary: ${proj.i18n.zh.tagline} — ${proj.i18n.zh.summary}`,
      `- Key Engineering Highlights:`,
      ...proj.i18n.en.highlights.map((h) => `  * ${h}`),
      ...(normalizedEnBody ? [``, normalizedEnBody] : []),
      ``
    );
  }

  sections.push(
    `================================================================================`,
    `PART 1B: CLOSED-SOURCE & PROPRIETARY SYSTEM SPECIFICATIONS`,
    `================================================================================`,
    ``
  );

  for (const proj of CLOSED_SOURCE_PROJECTS) {
    sections.push(
      `## App Store Application: ${proj.i18n.en.displayName} / ${proj.i18n.zh.displayName} (${proj.version} · ${proj.deliveryModel})`,
      `- App Store (US): ${proj.appStoreUrl.en}`,
      `- App Store (CN): ${proj.appStoreUrl.zh}`,
      `- Core Stack: ${proj.scaleMetric}`,
      `- EN Summary: ${proj.i18n.en.tagline} — ${proj.i18n.en.summary}`,
      `- ZH Summary: ${proj.i18n.zh.tagline} — ${proj.i18n.zh.summary}`,
      `- Key Architecture Highlights:`,
      ...proj.i18n.en.highlights.map((h) => `  * ${h}`),
      ``
    );
  }

  sections.push(
    `================================================================================`,
    `PART 2: FULL TECHNICAL BLOG ESSAYS (ENGLISH & CHINESE)`,
    `================================================================================`,
    ``
  );

  for (const post of allPosts) {
    const htmlPath =
      post.data.lang === 'zh'
        ? `${origin}/blog/${post.data.translationSlug}/`
        : `${origin}/en/blog/${post.data.translationSlug}/`;

    const normalizedBody = (post.body ?? '').replace(
      /\]\(\/((?!\/)[^)\s]+)\)/g,
      `](${origin}/$1)`
    );

    sections.push(
      `---`,
      `# [${post.data.lang.toUpperCase()}] ${post.data.title}`,
      `- Description: ${post.data.description}`,
      `- Canonical URL: ${htmlPath}`,
      ...(post.data.project ? [`- Related Project: ${post.data.project}`] : []),
      `- Published: ${post.data.pubDate.toISOString().slice(0, 10)}`,
      `- Tags: ${post.data.tags.join(', ')}`,
      ``,
      normalizedBody,
      ``
    );
  }

  return new Response(sections.join('\n'), {
    headers: {
      'Content-Type': 'text/plain; charset=utf-8',
    },
  });
};
