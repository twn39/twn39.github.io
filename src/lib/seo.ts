import type { CollectionEntry } from 'astro:content';
import {
  getClosedProjectBySlug,
  getProjectBySlug,
  type AppFaqItem,
  type EspressoClosedProject,
  type EspressoProject,
} from '../data/projects';
import githubProfile from '../data/github-profile.json';
import { localizePath, useTranslations, type Lang } from '../i18n/ui';

export type JsonLdNode = Record<string, unknown>;

export interface BreadcrumbItem {
  name: string;
  path: string;
}

function getIds(origin: string) {
  return {
    personId: `${origin}/#person`,
    websiteId: `${origin}/#website`,
  };
}

function buildBaseEntities(origin: string): JsonLdNode[] {
  const { personId, websiteId } = getIds(origin);

  const person: JsonLdNode = {
    '@type': 'Person',
    '@id': personId,
    name: 'Tang Weinan (twn39)',
    alternateName: 'twn39',
    jobTitle: 'Independent Software Engineer',
    description:
      'Indie developer building C++/Python nanobind libraries, Rust compilers, and native Swift/Metal/CoreML Apple apps at bitsbyteslab.',
    url: origin,
    image: githubProfile.avatarUrl || `${origin}/og-default.png`,
    sameAs: ['https://github.com/twn39'],
    knowsAbout: [
      'C++17',
      'Python',
      'nanobind',
      'Rust',
      'Swift',
      'Metal',
      'CoreML',
      'Computational Photography',
      'Document Intelligence',
      'Computer Algebra',
    ],
  };

  const webSite: JsonLdNode = {
    '@type': 'WebSite',
    '@id': websiteId,
    url: origin,
    name: 'bitsbyteslab',
    alternateName: 'bitsbyteslab · 独立开发与技术分享',
    description:
      'Bilingual technical engineering lab showcasing open-source C++/Python/Rust libraries, native iOS/macOS apps, and deep-dive engineering articles.',
    inLanguage: ['zh-CN', 'en'],
    publisher: { '@id': personId },
  };

  return [person, webSite];
}

function buildBreadcrumbList(origin: string, items: BreadcrumbItem[], pageUrl: string): JsonLdNode {
  return {
    '@type': 'BreadcrumbList',
    '@id': `${pageUrl}#breadcrumb`,
    itemListElement: items.map((item, idx) => ({
      '@type': 'ListItem',
      position: idx + 1,
      name: item.name,
      item: new URL(item.path, origin).toString(),
    })),
  };
}

function buildSoftwareSourceCode(
  origin: string,
  lang: Lang,
  proj: EspressoProject,
  useDetailId = false
): JsonLdNode {
  const { personId } = getIds(origin);
  const detailUrl = new URL(localizePath(`/projects/${proj.slug}/`, lang), origin).toString();
  const id = useDetailId
    ? `${detailUrl}#code`
    : `${origin}${localizePath('/projects/', lang)}#${proj.slug}`;

  return {
    '@type': 'SoftwareSourceCode',
    '@id': id,
    name: proj.name,
    description: proj.i18n[lang].summary,
    codeRepository: proj.repoUrl,
    url: detailUrl,
    ...(proj.docsUrl ? { sameAs: proj.docsUrl } : {}),
    programmingLanguage: proj.languages.map((l) => l.name),
    runtimePlatform: proj.runtimePlatform,
    softwareVersion: proj.version,
    license: proj.license,
    author: { '@id': personId },
  };
}

function getClosedAppCategory(slug: string): string {
  switch (slug) {
    case 'photocleaner':
      return 'PhotoAndVideoApplication';
    case 'docscanner':
      return 'BusinessApplication';
    case 'symmath':
      return 'EducationApplication';
    case 'cappuccino':
    case 'corehud':
      return 'UtilitiesApplication';
    default:
      return 'PhotoAndVideoApplication';
  }
}

function buildClosedAppEntity(
  origin: string,
  lang: Lang,
  app: EspressoClosedProject,
  useLandingId = false
): JsonLdNode {
  const { personId } = getIds(origin);
  const os =
    app.deliveryModel === 'iOS'
      ? 'iOS'
      : app.deliveryModel === 'macOS'
        ? 'macOS'
        : 'iOS, macOS';
  const landingUrl = new URL(localizePath(`/apps/${app.slug}/`, lang), origin).toString();
  const id = useLandingId
    ? `${landingUrl}#app`
    : `${origin}${localizePath('/closed-source/', lang)}#${app.slug}`;

  return {
    '@type': app.deliveryModel === 'macOS' ? 'SoftwareApplication' : 'MobileApplication',
    '@id': id,
    name: app.i18n[lang].displayName,
    description: app.i18n[lang].summary,
    operatingSystem: os,
    applicationCategory: getClosedAppCategory(app.slug),
    softwareVersion: app.version,
    image: new URL(app.iconPath, origin).toString(),
    installUrl: app.appStoreUrl[lang],
    url: landingUrl,
    sameAs: app.appStoreUrl[lang],
    author: { '@id': personId },
  };
}

export function buildHomeJsonLd(
  origin: string,
  lang: Lang,
  title: string,
  description: string,
  canonicalUrl: string
): JsonLdNode {
  const { personId, websiteId } = getIds(origin);
  const profilePage: JsonLdNode = {
    '@type': 'ProfilePage',
    '@id': `${canonicalUrl}#webpage`,
    url: canonicalUrl,
    name: title,
    description,
    inLanguage: lang === 'zh' ? 'zh-CN' : 'en',
    isPartOf: { '@id': websiteId },
    mainEntity: { '@id': personId },
  };

  return {
    '@context': 'https://schema.org',
    '@graph': [...buildBaseEntities(origin), profilePage],
  };
}

export function buildOpenSourceProjectsJsonLd(
  origin: string,
  lang: Lang,
  title: string,
  description: string,
  canonicalUrl: string,
  projects: EspressoProject[]
): JsonLdNode {
  const t = useTranslations(lang);
  const { websiteId } = getIds(origin);
  const breadcrumb = buildBreadcrumbList(
    origin,
    [
      { name: t('nav.overview'), path: localizePath('/', lang) },
      { name: t('nav.projects'), path: localizePath('/projects/', lang) },
    ],
    canonicalUrl
  );

  const collectionPage: JsonLdNode = {
    '@type': 'CollectionPage',
    '@id': `${canonicalUrl}#webpage`,
    url: canonicalUrl,
    name: title,
    description,
    inLanguage: lang === 'zh' ? 'zh-CN' : 'en',
    isPartOf: { '@id': websiteId },
    breadcrumb: { '@id': `${canonicalUrl}#breadcrumb` },
    mainEntity: {
      '@type': 'ItemList',
      itemListElement: projects.map((proj, idx) => ({
        '@type': 'ListItem',
        position: idx + 1,
        item: buildSoftwareSourceCode(origin, lang, proj),
      })),
    },
  };

  return {
    '@context': 'https://schema.org',
    '@graph': [...buildBaseEntities(origin), breadcrumb, collectionPage],
  };
}

export function buildClosedSourceProjectsJsonLd(
  origin: string,
  lang: Lang,
  title: string,
  description: string,
  canonicalUrl: string,
  apps: EspressoClosedProject[]
): JsonLdNode {
  const t = useTranslations(lang);
  const { websiteId } = getIds(origin);
  const breadcrumb = buildBreadcrumbList(
    origin,
    [
      { name: t('nav.overview'), path: localizePath('/', lang) },
      { name: t('nav.closed_projects'), path: localizePath('/closed-source/', lang) },
    ],
    canonicalUrl
  );

  const collectionPage: JsonLdNode = {
    '@type': 'CollectionPage',
    '@id': `${canonicalUrl}#webpage`,
    url: canonicalUrl,
    name: title,
    description,
    inLanguage: lang === 'zh' ? 'zh-CN' : 'en',
    isPartOf: { '@id': websiteId },
    breadcrumb: { '@id': `${canonicalUrl}#breadcrumb` },
    mainEntity: {
      '@type': 'ItemList',
      itemListElement: apps.map((app, idx) => ({
        '@type': 'ListItem',
        position: idx + 1,
        item: buildClosedAppEntity(origin, lang, app),
      })),
    },
  };

  return {
    '@context': 'https://schema.org',
    '@graph': [...buildBaseEntities(origin), breadcrumb, collectionPage],
  };
}

export function buildBlogListJsonLd(
  origin: string,
  lang: Lang,
  title: string,
  description: string,
  canonicalUrl: string,
  posts: CollectionEntry<'blog'>[]
): JsonLdNode {
  const t = useTranslations(lang);
  const { personId, websiteId } = getIds(origin);
  const breadcrumb = buildBreadcrumbList(
    origin,
    [
      { name: t('nav.overview'), path: localizePath('/', lang) },
      { name: t('nav.blog'), path: localizePath('/blog/', lang) },
    ],
    canonicalUrl
  );

  const blogEntity: JsonLdNode = {
    '@type': 'Blog',
    '@id': `${canonicalUrl}#webpage`,
    url: canonicalUrl,
    name: title,
    description,
    inLanguage: lang === 'zh' ? 'zh-CN' : 'en',
    isPartOf: { '@id': websiteId },
    breadcrumb: { '@id': `${canonicalUrl}#breadcrumb` },
    publisher: { '@id': personId },
    blogPost: posts.map((p) => {
      const postUrl = new URL(
        localizePath(`/blog/${p.data.translationSlug}/`, lang),
        origin
      ).toString();
      return {
        '@type': 'TechArticle',
        '@id': `${postUrl}#article`,
        headline: p.data.title,
        description: p.data.description,
        url: postUrl,
        datePublished: p.data.pubDate.toISOString(),
        dateModified: (p.data.updatedDate || p.data.pubDate).toISOString(),
        image: new URL(p.data.coverImage || '/og-default.png', origin).toString(),
        author: { '@id': personId },
      };
    }),
  };

  return {
    '@context': 'https://schema.org',
    '@graph': [...buildBaseEntities(origin), breadcrumb, blogEntity],
  };
}

function countContentWords(body?: string): number | undefined {
  if (!body) return undefined;
  const plain = body
    .replace(/```[\s\S]*?```/g, ' ')
    .replace(/`[^`]*`/g, ' ')
    .replace(/!\[[^\]]*\]\([^)]*\)/g, ' ')
    .replace(/\[([^\]]+)\]\([^)]*\)/g, '$1')
    .replace(/[#>*_~|-]+/g, ' ');
  const cjk = (plain.match(/[\u4e00-\u9fff]/g) || []).length;
  const latin = (plain.replace(/[\u4e00-\u9fff]/g, ' ').match(/[A-Za-z0-9]+/g) || []).length;
  const total = cjk + latin;
  return total > 0 ? total : undefined;
}

export function buildBlogPostJsonLd(
  origin: string,
  lang: Lang,
  post: CollectionEntry<'blog'>,
  canonicalUrl: string
): JsonLdNode {
  const t = useTranslations(lang);
  const { personId, websiteId } = getIds(origin);
  const breadcrumb = buildBreadcrumbList(
    origin,
    [
      { name: t('nav.overview'), path: localizePath('/', lang) },
      { name: t('nav.blog'), path: localizePath('/blog/', lang) },
      { name: post.data.title, path: localizePath(`/blog/${post.data.translationSlug}/`, lang) },
    ],
    canonicalUrl
  );

  const openProj = post.data.project ? getProjectBySlug(post.data.project) : undefined;
  const closedProj = post.data.project ? getClosedProjectBySlug(post.data.project) : undefined;
  const aboutEntity = openProj
    ? buildSoftwareSourceCode(origin, lang, openProj)
    : closedProj
      ? buildClosedAppEntity(origin, lang, closedProj)
      : undefined;

  const webPage: JsonLdNode = {
    '@type': 'WebPage',
    '@id': `${canonicalUrl}#webpage`,
    url: canonicalUrl,
    name: post.data.title,
    description: post.data.description,
    inLanguage: lang === 'zh' ? 'zh-CN' : 'en',
    isPartOf: { '@id': websiteId },
    breadcrumb: { '@id': `${canonicalUrl}#breadcrumb` },
    mainEntity: { '@id': `${canonicalUrl}#article` },
  };

  const wordCount = countContentWords(post.body);
  const articleSection = post.data.project || post.data.tags[0];
  const techArticle: JsonLdNode = {
    '@type': 'TechArticle',
    '@id': `${canonicalUrl}#article`,
    isPartOf: { '@id': `${canonicalUrl}#webpage` },
    mainEntityOfPage: { '@id': `${canonicalUrl}#webpage` },
    headline: post.data.title,
    description: post.data.description,
    image: new URL(post.data.coverImage || '/og-default.png', origin).toString(),
    datePublished: post.data.pubDate.toISOString(),
    dateModified: (post.data.updatedDate || post.data.pubDate).toISOString(),
    inLanguage: lang === 'zh' ? 'zh-CN' : 'en',
    ...(articleSection ? { articleSection } : {}),
    keywords: post.data.tags.join(', '),
    ...(wordCount ? { wordCount } : {}),
    timeRequired: `PT${post.data.readingTime}M`,
    url: canonicalUrl,
    author: { '@id': personId },
    publisher: { '@id': personId },
    ...(aboutEntity ? { about: aboutEntity } : {}),
  };

  const faqPage: JsonLdNode | undefined =
    post.data.faqs && post.data.faqs.length > 0
      ? {
          '@type': 'FAQPage',
          '@id': `${canonicalUrl}#faq`,
          mainEntity: post.data.faqs.map((item) => ({
            '@type': 'Question',
            name: item.q,
            acceptedAnswer: {
              '@type': 'Answer',
              text: item.a,
            },
          })),
        }
      : undefined;

  return {
    '@context': 'https://schema.org',
    '@graph': [
      ...buildBaseEntities(origin),
      breadcrumb,
      webPage,
      techArticle,
      ...(faqPage ? [faqPage] : []),
    ],
  };
}

export function buildAppLandingJsonLd(
  origin: string,
  lang: Lang,
  app: EspressoClosedProject,
  canonicalUrl: string
): JsonLdNode {
  const t = useTranslations(lang);
  const { websiteId } = getIds(origin);
  const info = app.i18n[lang];

  const breadcrumb = buildBreadcrumbList(
    origin,
    [
      { name: t('nav.overview'), path: localizePath('/', lang) },
      { name: t('nav.closed_projects'), path: localizePath('/closed-source/', lang) },
      { name: app.name, path: localizePath(`/apps/${app.slug}/`, lang) },
    ],
    canonicalUrl
  );

  const appEntity = buildClosedAppEntity(origin, lang, app, true);

  const webPage: JsonLdNode = {
    '@type': 'WebPage',
    '@id': `${canonicalUrl}#webpage`,
    url: canonicalUrl,
    name: info.displayName,
    description: info.tagline,
    inLanguage: lang === 'zh' ? 'zh-CN' : 'en',
    isPartOf: { '@id': websiteId },
    breadcrumb: { '@id': `${canonicalUrl}#breadcrumb` },
    mainEntity: { '@id': `${canonicalUrl}#app` },
  };

  const faqPage: JsonLdNode | undefined =
    info.faqs.length > 0
      ? {
          '@type': 'FAQPage',
          '@id': `${canonicalUrl}#faq`,
          mainEntity: info.faqs.map((item) => ({
            '@type': 'Question',
            name: item.q,
            acceptedAnswer: {
              '@type': 'Answer',
              text: item.a,
            },
          })),
        }
      : undefined;

  return {
    '@context': 'https://schema.org',
    '@graph': [
      ...buildBaseEntities(origin),
      breadcrumb,
      webPage,
      appEntity,
      ...(faqPage ? [faqPage] : []),
    ],
  };
}

export function buildAppLegalJsonLd(
  origin: string,
  lang: Lang,
  app: EspressoClosedProject,
  docType: 'privacy' | 'terms',
  title: string,
  description: string,
  canonicalUrl: string
): JsonLdNode {
  const t = useTranslations(lang);
  const { websiteId } = getIds(origin);
  const docLabel = docType === 'privacy' ? t('apps.privacy_short') : t('apps.terms_short');
  const docPath = localizePath(`/apps/${app.slug}/${docType}/`, lang);

  const breadcrumb = buildBreadcrumbList(
    origin,
    [
      { name: t('nav.overview'), path: localizePath('/', lang) },
      { name: t('nav.closed_projects'), path: localizePath('/closed-source/', lang) },
      { name: app.name, path: localizePath(`/apps/${app.slug}/`, lang) },
      { name: docLabel, path: docPath },
    ],
    canonicalUrl
  );

  const webPage: JsonLdNode = {
    '@type': 'WebPage',
    '@id': `${canonicalUrl}#webpage`,
    url: canonicalUrl,
    name: title,
    description,
    inLanguage: lang === 'zh' ? 'zh-CN' : 'en',
    isPartOf: { '@id': websiteId },
    breadcrumb: { '@id': `${canonicalUrl}#breadcrumb` },
  };

  return {
    '@context': 'https://schema.org',
    '@graph': [...buildBaseEntities(origin), breadcrumb, webPage],
  };
}

export function buildProjectDetailJsonLd(
  origin: string,
  lang: Lang,
  proj: EspressoProject,
  canonicalUrl: string,
  faqs: AppFaqItem[] = []
): JsonLdNode {
  const t = useTranslations(lang);
  const { websiteId } = getIds(origin);
  const info = proj.i18n[lang];

  const breadcrumb = buildBreadcrumbList(
    origin,
    [
      { name: t('nav.overview'), path: localizePath('/', lang) },
      { name: t('nav.projects'), path: localizePath('/projects/', lang) },
      { name: proj.name, path: localizePath(`/projects/${proj.slug}/`, lang) },
    ],
    canonicalUrl
  );

  const codeEntity = buildSoftwareSourceCode(origin, lang, proj, true);

  const webPage: JsonLdNode = {
    '@type': 'WebPage',
    '@id': `${canonicalUrl}#webpage`,
    url: canonicalUrl,
    name: `${proj.name} — ${info.tagline}`,
    description: info.summary,
    inLanguage: lang === 'zh' ? 'zh-CN' : 'en',
    isPartOf: { '@id': websiteId },
    breadcrumb: { '@id': `${canonicalUrl}#breadcrumb` },
    mainEntity: { '@id': `${canonicalUrl}#code` },
  };

  const faqPage: JsonLdNode | undefined =
    faqs.length > 0
      ? {
          '@type': 'FAQPage',
          '@id': `${canonicalUrl}#faq`,
          mainEntity: faqs.map((item) => ({
            '@type': 'Question',
            name: item.q,
            acceptedAnswer: {
              '@type': 'Answer',
              text: item.a,
            },
          })),
        }
      : undefined;

  return {
    '@context': 'https://schema.org',
    '@graph': [
      ...buildBaseEntities(origin),
      breadcrumb,
      webPage,
      codeEntity,
      ...(faqPage ? [faqPage] : []),
    ],
  };
}
