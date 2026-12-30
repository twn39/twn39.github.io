import type { APIRoute, GetStaticPaths } from 'astro';
import { getCollection, type CollectionEntry } from 'astro:content';
import { ESPRESSO_PROJECTS, type EspressoProject } from '../../../data/projects';
import { formatProjectDetailMarkdown } from '../../../lib/markdown';

export const getStaticPaths: GetStaticPaths = async () => {
  const docs = await getCollection('projects', (entry) => entry.data.lang === 'en');
  return ESPRESSO_PROJECTS.map((project) => ({
    params: { slug: project.slug },
    props: {
      project,
      docEntry: docs.find((d) => d.data.projectSlug === project.slug),
    },
  }));
};

export const GET: APIRoute = async ({ props, site }) => {
  const { project, docEntry } = props as {
    project: EspressoProject;
    docEntry?: CollectionEntry<'projects'>;
  };
  const origin = site?.origin || 'https://bitsbyteslab.com';
  const posts = await getCollection('blog', (entry) => entry.data.lang === 'en');

  return new Response(formatProjectDetailMarkdown(origin, 'en', project, docEntry, posts), {
    headers: { 'Content-Type': 'text/markdown; charset=utf-8' },
  });
};
