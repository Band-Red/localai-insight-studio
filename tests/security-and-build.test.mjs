import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';

const rootDir = process.cwd();

test('Security: .gitignore excludes sensitive files and keeps .env.example', () => {
  const gitignore = fs.readFileSync(path.join(rootDir, '.gitignore'), 'utf8');
  assert.match(gitignore, /^\.env$/m);
  assert.match(gitignore, /^!\.env\.example$/m);
  assert.match(gitignore, /^\*\.pem$/m);
  assert.match(gitignore, /^\*\.key$/m);
});

test('Security: .dockerignore exists and excludes secrets and build artifacts', () => {
  const dockerignore = fs.readFileSync(path.join(rootDir, '.dockerignore'), 'utf8');
  assert.match(dockerignore, /^\.env$/m);
  assert.match(dockerignore, /^\.git\/$/m);
  assert.match(dockerignore, /^node_modules\/$/m);
});

test('Security: .env.example contains only placeholder values', () => {
  const envExample = fs.readFileSync(path.join(rootDir, '.env.example'), 'utf8');
  assert.doesNotMatch(envExample, /sk-[a-zA-Z0-9]{20,}/);
  assert.doesNotMatch(envExample, /AKIA[0-9A-Z]{16}/);
  assert.match(envExample, /PORT=your_port/);
});

test('Build: webpack output exists in dist/', () => {
  assert.equal(fs.existsSync(path.join(rootDir, 'dist', 'main.js')), true);
  assert.equal(fs.existsSync(path.join(rootDir, 'dist', 'preload.js')), true);
  assert.equal(fs.existsSync(path.join(rootDir, 'dist', 'renderer.js')), true);
});
