// Run with: node --test tools/test_web_startup.js
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const source = fs.readFileSync(path.join(__dirname, '../SurgeRelay/WebResources/app.js'), 'utf8');

function snapshot(status) {
  const platforms = ['iOS', 'macOS'].map(id => ({ id, displayName: id, isEnabled: true, enabledModules: [] }));
  return { modules: [], platforms, activity: { status }, combined: {} };
}

// Execute the whole deferred script in order, including its first loadState call.
async function start(fetchState) {
  const elements = new Map();
  const field = { addEventListener() {} };
  function element(id) {
    if (!elements.has(id)) elements.set(id, {
      addEventListener() {}, replaceChildren() {}, appendChild() {},
      querySelector: () => null, querySelectorAll: () => [],
      classList: { add() {}, remove() {}, toggle() {} },
      elements: { name: field, sourceURL: field, sourceFormat: field },
      value: '', textContent: '', style: {}
    });
    return elements.get(id);
  }
  const requests = [];
  const handlers = new Map();
  let onState;
  class EventSource {
    constructor(url) { requests.push(url); }
    addEventListener(type, callback) { if (type === 'state') onState = callback; }
  }
  const context = vm.createContext({
    document: {
      body: element('body'), querySelector: element, getElementById: element, querySelectorAll: () => [],
      createElement: () => ({ content: { cloneNode() {} } })
    },
    window: {
      addEventListener(type, fn) {
        if (!handlers.has(type)) handlers.set(type, []);
        handlers.get(type).push(fn);
      },
      matchMedia: () => ({ matches: false }), EventSource
    },
    history: { replaceState() {}, pushState() {} }, location: { href: 'http://localhost/?module=combined-macOS' },
    requestAnimationFrame: callback => callback(), setTimeout() {}, clearTimeout() {},
    EventSource, Headers, URL,
    fetch: async url => { requests.push(url); return Response.json(await fetchState()); }
  });
  vm.runInContext(source, context, { filename: 'app.js' });
  await new Promise(resolve => setImmediate(resolve));
  return {
    element, requests, context, reload: context.loadState,
    push: data => onState({ data: JSON.stringify(data) }),
    hide: () => handlers.get('pagehide').forEach(fn => fn({ persisted: false }))
  };
}

test('Web startup loads the requested detail before subscribing and ignores stale responses', async () => {
  let next = snapshot('initial');
  const page = await start(() => next);
  assert.equal(page.element('#toast').textContent, '');
  assert.deepEqual(page.requests, ['/api/state', '/api/events']);
  assert.equal(page.element('#desktop-title').textContent, 'Surge Relay 汇总 (macOS)');
  assert.equal(page.element('#activity-status').textContent, 'initial');

  let finish;
  next = new Promise(resolve => { finish = resolve; });
  const pending = page.reload();
  page.push(snapshot('live'));
  finish(snapshot('stale'));
  assert.equal(await pending, true);
  assert.equal(page.element('#activity-status').textContent, 'live');
});

test('the first live snapshot initializes the requested detail if the initial fetch failed', async () => {
  const page = await start(() => { throw new Error('offline'); });
  assert.equal(page.element('#toast').textContent, 'offline');
  page.push(snapshot('recovered'));
  assert.equal(page.element('#desktop-title').textContent, 'Surge Relay 汇总 (macOS)');
  assert.equal(page.element('#activity-status').textContent, 'recovered');
});

test('live changes keep platform switches and the bulk action in sync', async () => {
  const state = snapshot('ready');
  state.modules = [{ id: 'one', name: 'Example' }];
  const page = await start(() => state);
  const toggle = { dataset: { platformModuleToggle: 'one' }, checked: false };
  const bulk = page.element('[data-action="toggle-all-modules"]');
  const detail = page.element('#detail-content');
  detail.querySelectorAll = selector => selector === '[data-platform-module-toggle]' ? [toggle] : [];
  detail.querySelector = selector => selector === '[data-action="toggle-all-modules"]' ? bulk : null;
  state.platforms[1].enabledModules = ['one'];
  page.push(state);
  assert.equal(toggle.checked, true);
  assert.equal(bulk.textContent, '全部停用');
  state.platforms[1].enabledModules = [];
  page.push(state);
  assert.equal(toggle.checked, false);
  assert.equal(bulk.textContent, '全部启用');
});

test('pagehide cannot overwrite another module’s draft when its preview failed to load', async () => {
  const page = await start(() => snapshot('initial'));
  const writes = [];
  page.context.localStorage = {
    setItem: key => writes.push(key), removeItem: key => writes.push(key)
  };
  const editor = page.element('#code-editor');
  editor.isConnected = true;
  page.context.fetch = async () => { throw new Error('offline'); };
  await page.context.loadPreview('/api/modules/second/preview', true);
  page.hide();
  assert.equal(editor.disabled, true);
  assert.deepEqual(writes, []);
});
