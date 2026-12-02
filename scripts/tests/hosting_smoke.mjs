import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import path from 'node:path';
import { environmentConfig, publicArticleFile } from '../web_release.mjs';

const { environment } = environmentConfig(process.argv[2]);
const hub = process.env.FIREBASE_EMULATOR_HUB;
assert.ok(hub, 'Run this script through Firebase emulators:exec.');
const services = await (await fetch(`http://${hub}/emulators`)).json();
assert.ok(services.hosting?.port, 'The Hosting emulator must be running.');
const origin = `http://127.0.0.1:${services.hosting.port}`;
for (const route of ['/', '/projects/example/deep-link']) {
  const response = await fetch(`${origin}${route}`);
  assert.equal(response.status, 200);
  assert.match(response.headers.get('content-type'), /text\/html/);
  assert.equal(response.headers.get('x-robots-tag'), environment === 'dev' ? 'noindex, nofollow, noarchive' : null);
  assert.equal(response.headers.get('cache-control'), environment === 'dev' ? 'no-store' : 'public, max-age=0, must-revalidate');
  assert.ok((await response.text()).includes(`name="app-environment" content="${environment}"`));
}
const robots = await (await fetch(`${origin}/robots.txt`)).text();
assert.ok(robots.includes(environment === 'dev' ? 'Disallow: /' : 'Allow: /'));
const release = await (await fetch(`${origin}/release.json`)).json();
assert.equal(release.environment, environment);
const script = await fetch(`${origin}/main.dart.js`);
assert.match(script.headers.get('content-type'), /javascript/);
assert.equal(script.headers.get('x-content-type-options'), 'nosniff');
const article = await fetch(`${origin}/article`);
assert.equal(article.status, 200);
assert.match(article.headers.get('content-type'), /^application\/pdf(?:;|$)/);
assert.equal(article.headers.get('content-disposition'), `inline; filename="${path.basename(publicArticleFile)}"`);
assert.equal(article.headers.get('x-content-type-options'), 'nosniff');
const articleBytes = Buffer.from(await article.arrayBuffer());
assert.match(articleBytes.subarray(0, 8).toString('ascii'), /^%PDF-/);
assert.equal(createHash('sha256').update(articleBytes).digest('hex'), release.files[publicArticleFile]);
console.log(`${environment}: Hosting SPA routes, article, metadata, and headers passed.`);
