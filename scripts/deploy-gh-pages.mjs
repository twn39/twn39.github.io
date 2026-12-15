#!/usr/bin/env node
import { execFileSync } from 'node:child_process';
import { cpSync, existsSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const rootDir = resolve(__dirname, '..');
const distDir = resolve(rootDir, 'dist');
const TARGET_BRANCH = process.env.DEPLOY_BRANCH || 'gh-pages';

function run(cmd, args, cwd = rootDir) {
  execFileSync(cmd, args, { cwd, stdio: 'inherit' });
}

function capture(cmd, args, cwd = rootDir) {
  return execFileSync(cmd, args, { cwd, encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] }).trim();
}

function main() {
  console.log('[deploy:local] Building site and running typecheck...');
  run('pnpm', ['build']);
  run('pnpm', ['exec', 'tsc', '--noEmit']);

  if (!existsSync(distDir)) {
    throw new Error(`Build output directory not found: ${distDir}`);
  }

  writeFileSync(resolve(distDir, '.nojekyll'), '', 'utf8');

  const remoteUrl = capture('git', ['remote', 'get-url', 'origin']);
  const headSha = capture('git', ['rev-parse', '--short', 'HEAD']);
  const tmpDir = mkdtempSync(join(tmpdir(), 'espresso-gh-pages-'));

  try {
    cpSync(distDir, tmpDir, { recursive: true });
    run('git', ['init', '-b', TARGET_BRANCH], tmpDir);
    run('git', ['add', '-A'], tmpDir);
    run('git', ['commit', '-m', `deploy: local build from ${headSha}`], tmpDir);
    console.log(`[deploy:local] Pushing dist/ to ${remoteUrl} (${TARGET_BRANCH})...`);
    run('git', ['push', '--force', remoteUrl, `${TARGET_BRANCH}:${TARGET_BRANCH}`], tmpDir);
    console.log(`[deploy:local] Successfully pushed build from ${headSha} to ${TARGET_BRANCH}.`);
  } finally {
    rmSync(tmpDir, { recursive: true, force: true });
  }
}

main();
