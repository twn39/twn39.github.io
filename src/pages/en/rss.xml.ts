import type { APIRoute } from 'astro';
import { buildRssFeed } from '../../lib/rss';

export const GET: APIRoute = async ({ site }) => {
  const origin = site?.origin || 'https://bitsbyteslab.com';
  return buildRssFeed(origin, 'en');
};
