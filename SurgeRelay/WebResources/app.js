const ui = {
  body: document.body,
  list: document.querySelector('#module-list'),
  summaryList: document.querySelector('#summary-list'),
  airportSummaryList: document.querySelector('#airport-summary-list'),
  navigation: document.querySelector('.module-navigation'),
  detailRoot: document.querySelector('#detail'),
  detail: document.querySelector('#detail-content'),
  search: document.querySelector('#search-input'),
  add: document.querySelector('#add-button'),
  refresh: document.querySelector('#refresh-button'),
  settings: document.querySelector('#settings-button'),
  settingsMenuToggle: document.querySelector('#settings-menu-toggle'),
  back: document.querySelector('#mobile-back'),
  desktopBack: document.querySelector('#desktop-back'),
  desktopForward: document.querySelector('#desktop-forward'),
  mobileTitle: document.querySelector('#mobile-title'),
  mobileTitleIcon: document.querySelector('#mobile-title-icon'),
  mobileActions: document.querySelector('#mobile-detail-actions'),
  desktopTitle: document.querySelector('#desktop-title'),
  desktopActions: document.querySelector('#desktop-detail-actions'),
  status: document.querySelector('#activity-status'),
  percent: document.querySelector('#activity-percent'),
  progressTrack: document.querySelector('#progress-track'),
  progressFill: document.querySelector('#progress-fill'),
  latestUpdate: document.querySelector('#latest-update'),
  moduleDialog: document.querySelector('#module-dialog'),
  moduleDialogMessage: document.querySelector('#module-dialog-message'),
  settingsDialog: document.querySelector('#settings-dialog'),
  settingsContent: document.querySelector('#settings-content'),
  moduleForm: document.querySelector('#module-form'),
  dialogTitle: document.querySelector('#dialog-title'),
  saveModule: document.querySelector('#save-module-button'),
  advancedMaster: document.querySelector('#advanced-master'),
  advancedContent: document.querySelector('#advanced-master-content'),
  advancedOptions: document.querySelector('#advanced-options'),
  nativeNote: document.querySelector('#native-module-note'),
  confirmDialog: document.querySelector('#confirm-dialog'),
  confirmTitle: document.querySelector('#confirm-title'),
  confirmMessage: document.querySelector('#confirm-message'),
  confirmCancel: document.querySelector('#confirm-cancel'),
  confirmAccept: document.querySelector('#confirm-accept'),
  toast: document.querySelector('#toast'),
  iconDialog: document.querySelector('#icon-dialog')
  ,airportDialog: document.querySelector('#airport-dialog')
  ,airportForm: document.querySelector('#airport-form')
  ,airportDialogTitle: document.querySelector('#airport-dialog-title')
  ,airportDialogMessage: document.querySelector('#airport-dialog-message')
  ,saveAirport: document.querySelector('#save-airport-button')
  ,configurationDialog: document.querySelector('#configuration-dialog')
  ,configurationForm: document.querySelector('#configuration-form')
  ,configurationDialogTitle: document.querySelector('#configuration-dialog-title')
  ,configurationDialogMessage: document.querySelector('#configuration-dialog-message')
  ,saveConfiguration: document.querySelector('#save-configuration-button')
  ,airportPreviewDialog: document.querySelector('#airport-preview-dialog')
  ,airportPreviewTitle: document.querySelector('#airport-preview-title')
  ,airportPreviewContent: document.querySelector('#airport-preview-content')
  ,airportPreviewChanges: document.querySelector('#airport-preview-changes')
  ,airportPreviewRefresh: document.querySelector('#airport-preview-refresh')
  ,airportPreviewSummary: document.querySelector('#airport-preview-summary')
  ,airportPreviewRows: document.querySelector('#airport-preview-rows')
};

function brandIconMarkup(imageClass = '') {
  const classAttribute = imageClass ? ` class="${escapeAttribute(imageClass)}"` : '';
  return `<picture class="adaptive-brand-icon"><source media="(prefers-color-scheme: dark)" srcset="/brand-icon-dark.png?v=8"><img${classAttribute} src="/brand-icon.png?v=8" alt=""></picture>`;
}

const scriptHubDefaults = {
  scriptConversionKeywords: '', convertAllScripts: false,
  responseScriptConversionKeywords: '', convertAllResponseScripts: false,
  compatibilityOnly: false, prependScript: '', scriptEvalOriginal: '',
  scriptEvalConverted: '', scriptEvalOriginalURL: '', scriptEvalConvertedURL: '',
  includeKeywords: '', excludeKeywords: '', syncMITMToForceHTTP: false,
  removeCommentedRewrites: true, keepMapLocalHeaders: false, useJSDelivr: false,
  policy: '', mitmAdd: '', mitmRemove: '', mitmRemoveRegex: '',
  scriptNameTargets: '', scriptNames: '', timeoutTargets: '', timeoutValues: '',
  engineTargets: '', engineValues: '', cronTargets: '', cronExpressions: '',
  argumentTargets: '', argumentValues: '', noResolve: false, sniKeywords: '',
  preMatchingKeywords: '', enableJQ: true, requestHeaders: '', evalOriginal: '',
  evalConverted: '', evalOriginalURL: '', evalConvertedURL: ''
};

const advancedGroups = [
  {
    id: 'script-conversion', title: '启用脚本转换',
    description: '仅在脚本使用了来源 App 独有 API 时启用。启用后，App 会预先转换脚本并将辅助资源发布到 GitHub。',
    fields: [
      textField('scriptConversionKeywords', '脚本转换 1 关键词', '例如：response-body.js+request.js', '输入关键词后点按 + 添加。'),
      toggleField('convertAllScripts', '脚本转换 1：全部转换'),
      textField('responseScriptConversionKeywords', '脚本转换 2 关键词', '例如：response.js+parser.js', '转换 2 会为 $done(body) 包装 response。'),
      toggleField('convertAllResponseScripts', '脚本转换 2：全部转换并包装 response'),
      toggleField('compatibilityOnly', '仅进行兼容性转换'),
      textField('prependScript', '在脚本开头添加代码', "例如：console.log(new Date().toLocaleString('zh'))", '代码会添加到被转换脚本的开头。', true),
      headingField('脚本转换高级处理'),
      textField('scriptEvalOriginal', '处理脚本原始内容（代码）', "例如：body = body.replace(/old/g, 'new')", '', true),
      textField('scriptEvalConverted', '处理脚本转换后内容（代码）', "例如：body = body.replace(/old/g, 'new')", '', true),
      textField('scriptEvalOriginalURL', '处理脚本原始内容（代码 URL）', 'https://example.com/process-original.js'),
      textField('scriptEvalConvertedURL', '处理脚本转换后内容（代码 URL）', 'https://example.com/process-converted.js')
    ]
  },
  {
    id: 'rewrites', title: '重写相关', fields: [
      textField('includeKeywords', '保留重写关键词', '例如：login+account', '匹配的已注释重写会被启用。'),
      textField('excludeKeywords', '排除重写关键词', '例如：tracking+analytics', '匹配的重写会被注释。'),
      toggleField('syncMITMToForceHTTP', '将 MitM 主机名同步到 force-http-engine-hosts'),
      toggleField('removeCommentedRewrites', '剔除被注释的重写'),
      toggleField('keepMapLocalHeaders', '保留 Map Local / echo-response 的 Header'),
      toggleField('useJSDelivr', '将 GitHub 脚本地址转换为 jsDelivr')
    ]
  },
  { id: 'policy', title: '指定策略', description: '为未指定策略或使用非 Surge 内置策略的规则指定一个替代策略。', fields: [textField('policy', '策略', '例如：DIRECT、REJECT 或你的策略组名称')] },
  {
    id: 'mitm', title: '修改 MitM 主机名', fields: [
      textField('mitmAdd', '添加主机名', '例如：api.example.com, *.example.com', '每次添加一个主机名。'),
      textField('mitmRemove', '删除主机名', '例如：ads.example.com, track.example.com'),
      textField('mitmRemoveRegex', '按正则删除主机名', '例如：(^|\\.)ads\\.example\\.com$')
    ]
  },
  pairedGroup('script-name', '修改脚本名', 'scriptNameTargets', '关键词锁定脚本 (njsnametarget)', '例如：checkin', 'scriptNames', '新的脚本名 (njsname)', '例如：签到任务'),
  pairedGroup('timeout', '修改脚本超时', 'timeoutTargets', '关键词锁定脚本 (timeoutt)', '例如：checkin', 'timeoutValues', '超时值 (timeoutv)', '例如：10'),
  pairedGroup('engine', '修改脚本引擎（Surge）', 'engineTargets', '关键词锁定脚本 (enginet)', '例如：legacy-script', 'engineValues', '引擎 (enginev)', '例如：webview'),
  pairedGroup('cron', '修改定时任务', 'cronTargets', '关键词锁定任务 (cron)', '例如：daily-checkin', 'cronExpressions', 'Cron 表达式 (cronexp)', '例如：0.0.8.*.*.*'),
  pairedGroup('arguments', '修改参数', 'argumentTargets', '关键词锁定脚本 (arg)', '例如：account-script', 'argumentValues', 'Argument 新值 (argv)', '例如：key=value'),
  {
    id: 'rules', title: '规则与请求', fields: [
      toggleField('noResolve', 'IP 规则开启 no-resolve'),
      textField('sniKeywords', 'SNI 扩展匹配关键词', '例如：DOMAIN-SUFFIX+RULE-SET'),
      textField('preMatchingKeywords', 'pre-matching 关键词', '例如：REJECT+tracking'),
      toggleField('enableJQ', '开启 JQ'),
      textField('requestHeaders', '自定义请求 Header', 'User-Agent:script-hub/1.0.0\nAuthorization:token xxx', '每行一个 Header，使用英文冒号分隔名称和值。', true)
    ]
  },
  {
    id: 'content-processing', title: '高级内容处理', fields: [
      textField('evalOriginal', '处理原始内容（代码）', "例如：body = body.replace(/old/g, 'new')", '', true),
      textField('evalConverted', '处理转换后内容（代码）', "例如：body = body.replace(/old/g, 'new')", '', true),
      textField('evalOriginalURL', '处理原始内容（代码 URL）', 'https://example.com/process-original.js'),
      textField('evalConvertedURL', '处理转换后内容（代码 URL）', 'https://example.com/process-converted.js')
    ]
  }
];

let state = null;
let selectedID = 'combined';
let selectedPlatform = 'iOS';
let detailTab = 'info';
let editingID = null;
let editingAirportID = null;
let editingConfigurationID = null;
let previewingAirportID = null;
let airportPreviewMode = 'changes';
/** @type {{ moduleID: string, arguments: Array<{key: string, defaultValue: string, value: string}>, help: string|null } | null} */
let moduleArgumentsState = null;
let moduleArgumentsLoadToken = 0;
const pendingArgumentWrites = new Set();
let previewText = '';
let previewSavedText = '';
let previewPath = '';
let previewETag = null;
let previewLoadGeneration = 0;
const pendingPreviewWrites = new Map();
function previewDraftKey(path) { return `surge-relay:preview-draft:${path}`; }
function persistPreviewDraft() {
  const editor = document.querySelector('#code-editor');
  if (!previewPath || !editor || editor.disabled) return;
  try {
    if (previewText === previewSavedText) localStorage.removeItem(previewDraftKey(previewPath));
    else localStorage.setItem(previewDraftKey(previewPath), JSON.stringify({ text: previewText, base: previewSavedText, etag: previewETag }));
  } catch (_) { showToast('浏览器无法保存草稿，请先拷贝内容备份。', true); }
}
window.addEventListener('pagehide', persistPreviewDraft);

let previewSearchQuery = '';
let previewSearchMatches = [];
let previewSearchIndex = -1;
let previewEditorMirrorDirty = false;
let previewSearchDebounceTimer = null;
let settingsPane = 'general';
let settingsDraftStorageMode = null;
let settingsDraftDirty = false;
let settingsMenuOpen = false;
let dialogScrollY = 0;
const SETTINGS_PANES = [
  ['general', '通用', 'gearshape'],
  ['scriptHub', 'Script Hub', 'arrow.trianglehead.branch'],
  ['sync', '同步', 'arrow.trianglehead.2.clockwise.rotate.90'],
  ['diagnostics', '诊断', 'stethoscope'],
  ['about', '关于', 'info.circle']
];
let toastTimer = null;
let confirmResolver = null;
let nameLookupTimer = null;
let nameLookupSequence = 0;
let autoFilledName = '';
let manualNameEdited = false;
let listScrollY = 0;
let lastHistoryIndex = Number(history.state?.relayMaxIndex ?? 0);
let stateRecoveryTimer = null;
let stateRecoveryAttempt = 0;
let stateEvents = null;
let statePollTimer = null;
const mobileLayout = window.matchMedia('(max-width: 700px)');

function mobilePageScrollTop() {
  return window.scrollY
    || document.documentElement.scrollTop
    || document.body.scrollTop
    || ui.navigation?.scrollTop
    || 0;
}

function resetMobileDetailScroll() {
  // Mobile uses document scrolling for both list and detail. Resetting only
  // #detail-content leaves the page stuck at the previous list offset.
  ui.detail.scrollTop = 0;
  ui.detailRoot.scrollTop = 0;
  window.scrollTo({ top: 0, left: 0, behavior: 'auto' });
  document.documentElement.scrollTop = 0;
  document.body.scrollTop = 0;
  requestAnimationFrame(() => {
    window.scrollTo({ top: 0, left: 0, behavior: 'auto' });
    document.documentElement.scrollTop = 0;
    document.body.scrollTop = 0;
  });
}

function restoreMobileListScroll(offset) {
  if (ui.navigation) ui.navigation.scrollTop = offset;
  window.scrollTo({ top: offset, left: 0, behavior: 'auto' });
  document.documentElement.scrollTop = offset;
  document.body.scrollTop = offset;
}

// Dynamic values embedded in templates must still be escaped before use.
function setTemplateHTML(element, html) {
  if (!element) return;
  const template = document.createElement('template');
  template.innerHTML = html;
  element.replaceChildren(template.content.cloneNode(true));
}

initializeHistoryState();

setTemplateHTML(ui.advancedOptions, `<p class="advanced-intro">这些选项由 App 内置的 Script‑Hub 引擎执行，并随当前模块保存。留空即采用上游默认行为。</p>${advancedGroups.map(advancedGroupMarkup).join('')}`);

ui.search.addEventListener('input', renderSidebar);
ui.add.addEventListener('click', () => openEditor());
ui.refresh.addEventListener('click', updateAll);
ui.settings?.addEventListener('click', openWebSettings);
ui.settingsMenuToggle?.addEventListener('click', () => {
  settingsMenuOpen = !settingsMenuOpen;
  ui.settingsContent?.querySelector('.settings-layout')?.classList.toggle('menu-open', settingsMenuOpen);
});
ui.summaryList.addEventListener('click', event => {
  const btn = event.target.closest('.summary-row');
  if (btn) {
    selectedPlatform = btn.dataset.platformId;
    selectItem(`combined-${selectedPlatform}`);
  }
});
ui.airportSummaryList?.addEventListener('click', event => {
  if (event.target.closest('.summary-row')) selectItem('airports');
});
  ui.back.addEventListener('click', navigateBackToList);
ui.desktopBack?.addEventListener('click', () => history.back());
ui.desktopForward?.addEventListener('click', () => history.forward());
ui.advancedMaster.addEventListener('click', () => animateAdvancedResize(ui.advancedMaster.getAttribute('aria-expanded') !== 'true'));
ui.advancedOptions.addEventListener('click', event => {
  const summary = event.target.closest('.option-group > summary');
  if (!summary) return;
  event.preventDefault();
  animateOptionGroup(summary.parentElement);
});
ui.moduleForm.elements.sourceURL.addEventListener('input', () => {
  updateNativeModuleState();
  scheduleNameLookup();
});
ui.moduleForm.elements.sourceFormat.addEventListener('change', updateNativeModuleState);
ui.moduleForm.elements.name.addEventListener('input', event => {
  manualNameEdited = event.target.value !== autoFilledName;
  if (!event.target.value) manualNameEdited = false;
});
document.querySelectorAll('.close-module-dialog').forEach(button => button.addEventListener('click', () => closeDialog(ui.moduleDialog)));
document.querySelectorAll('.close-settings-dialog').forEach(button => button.addEventListener('click', () => closeDialog(ui.settingsDialog)));
document.querySelectorAll('.close-icon-dialog').forEach(button => button.addEventListener('click', () => closeDialog(ui.iconDialog)));
document.querySelectorAll('.close-airport-dialog').forEach(button => button.addEventListener('click', () => closeDialog(ui.airportDialog)));
document.querySelectorAll('.close-configuration-dialog').forEach(button => button.addEventListener('click', () => closeDialog(ui.configurationDialog)));
document.querySelectorAll('.close-airport-preview-dialog').forEach(button => button.addEventListener('click', () => closeDialog(ui.airportPreviewDialog)));
document.getElementById('cancel-icon-dialog').addEventListener('click', () => closeDialog(ui.iconDialog));
document.getElementById('done-icon-dialog').addEventListener('click', commitIconDraft);
ui.moduleDialog.addEventListener('click', event => { if (event.target === ui.moduleDialog) closeDialog(ui.moduleDialog); });
ui.iconDialog.addEventListener('click', event => { if (event.target === ui.iconDialog) closeDialog(ui.iconDialog); });
ui.airportDialog?.addEventListener('click', event => { if (event.target === ui.airportDialog) closeDialog(ui.airportDialog); });
ui.configurationDialog?.addEventListener('click', event => { if (event.target === ui.configurationDialog) closeDialog(ui.configurationDialog); });
ui.airportPreviewDialog?.addEventListener('click', event => {
  if (event.target === ui.airportPreviewDialog) {
    closeDialog(ui.airportPreviewDialog);
    return;
  }
  const modeButton = event.target.closest('[data-airport-preview-mode]');
  if (modeButton) {
    setAirportPreviewMode(modeButton.dataset.airportPreviewMode);
    return;
  }
  if (event.target.closest('#airport-preview-refresh')) refreshAirportPreview();
});
[ui.moduleDialog, ui.settingsDialog, ui.confirmDialog, ui.iconDialog, ui.airportDialog, ui.configurationDialog, ui.airportPreviewDialog].forEach(dialog => dialog?.addEventListener('close', unlockDialogScrollIfIdle));
ui.moduleForm.addEventListener('submit', saveModule);
ui.airportForm?.addEventListener('submit', saveAirport);
ui.airportForm?.elements.optimizeNodeNames?.addEventListener('change', syncAirportNameOptimizationControls);
ui.airportForm?.elements.nodeSortOrder?.addEventListener('change', syncAirportProcessingControls);
ui.airportForm?.elements.removeNodeNameEmoji?.addEventListener('change', updateAirportNameExample);
ui.airportForm?.elements.smartNodeNameCleanup?.addEventListener('change', updateAirportNameExample);
ui.airportForm?.elements.nodeNameRemovalTerms?.addEventListener('input', updateAirportNameExample);
ui.airportForm?.addEventListener('input', handleAirportKeywordInput);
ui.airportForm?.addEventListener('click', handleAirportKeywordClick);
ui.airportForm?.addEventListener('keydown', handleAirportKeywordKeyDown);
ui.configurationForm?.addEventListener('submit', saveConfiguration);
ui.confirmCancel.addEventListener('click', () => resolveConfirmation(false));
ui.confirmAccept.addEventListener('click', () => resolveConfirmation(true));
ui.confirmDialog.addEventListener('click', event => { if (event.target === ui.confirmDialog) resolveConfirmation(false); });
ui.list.addEventListener('click', handleListClick);
ui.list.addEventListener('change', handleListChange);
ui.list.addEventListener('keydown', event => {
  const row = event.target.closest('.module-row');
  if (row && (event.key === 'Enter' || event.key === ' ')) { event.preventDefault(); selectItem(row.dataset.id); }
});
ui.detailRoot.addEventListener('click', handleDetailClick);
ui.detailRoot.addEventListener('input', handleDetailInput);
ui.detailRoot.addEventListener('change', handleDetailChange);
ui.settingsContent?.addEventListener('click', handleSettingsClick);
ui.settingsContent?.addEventListener('input', handleSettingsInput);
ui.settingsContent?.addEventListener('change', handleSettingsChange);
ui.mobileActions.addEventListener('click', handleDetailClick);
window.addEventListener('popstate', handleHistoryNavigation);
window.addEventListener('pageshow', handlePageShow);
window.addEventListener('pagehide', handlePageHide);

// Custom Icon event bindings
document.getElementById('save-custom-icon-button').addEventListener('click', () => {
  const url = document.getElementById('custom-icon-url-input').value.trim();
  if (!url) return;
  pendingIconURL = url;
  hasPendingIconSelection = true;
  updateIconEditorPreview(url);
});
document.getElementById('reset-icon-button').addEventListener('click', resetCustomIcon);
document.getElementById('search-icon-button').addEventListener('click', performIconSearch);
document.getElementById('icon-search-input').addEventListener('keydown', event => {
  if (event.key === 'Enter') {
    event.preventDefault();
    performIconSearch();
  }
});
document.getElementById('icon-search-region-select').addEventListener('change', async event => {
  const newRegion = event.target.value;
  try {
    await api('/api/settings/general', { method: 'PUT', json: { iconSearchRegion: newRegion } });
    if (state && state.settings) {
      state.settings.iconSearchRegion = newRegion;
    }
  } catch (e) {
    console.error('Failed to save search region preference:', e);
  }
  performIconSearch();
});

function textField(key, label, prompt = '', help = '', multiline = false) { return { type: multiline ? 'textarea' : 'text', key, label, prompt, help }; }
function toggleField(key, label) { return { type: 'toggle', key, label }; }
function headingField(label) { return { type: 'heading', label }; }
function pairedGroup(id, title, firstKey, firstLabel, firstPrompt, secondKey, secondLabel, secondPrompt) {
  return { id, title, paired: true, fields: [textField(firstKey, firstLabel, firstPrompt), textField(secondKey, secondLabel, secondPrompt)] };
}

async function api(path, options = {}) {
  const headers = new Headers(options.headers || {});
  let body = options.body;
  if (options.json !== undefined) { headers.set('Content-Type', 'application/json'); body = JSON.stringify(options.json); }
  let response;
  try {
    response = await fetch(path, { method: options.method || 'GET', headers, body, cache: options.cache });
  } catch (error) {
    if (error instanceof TypeError && (error.message.toLowerCase().includes('failed to fetch') || error.message.toLowerCase().includes('load failed') || error.message.toLowerCase().includes('network error'))) {
      throw new Error('应用未连接或网络错误');
    }
    throw error;
  }
  if (!response.ok) {
    let message = `请求失败（${response.status}）`;
    try { message = (await response.json()).message || message; } catch (_) {}
    throw new Error(message);
  }
  const contentType = response.headers.get('content-type') || '';
  const data = await (contentType.includes('application/json') ? response.json() : response.text());
  return options.metadata ? { data, etag: response.headers.get('etag') } : data;
}

let snapshotRevision = 0;
async function loadState(initial = false, renderCurrentDetail = false) {
  const revision = ++snapshotRevision;
  try {
    const next = await api('/api/state', { cache: 'no-store' });
    if (revision !== snapshotRevision && state) return true;
    applyState(next, initial, renderCurrentDetail);
    return true;
  } catch (error) {
    if (revision !== snapshotRevision && state) return true;
    showToast(error.message, true);
    return false;
  }
}

function applyState(next, initializeView = false, renderCurrentDetail = false) {
    if (!Array.isArray(next?.modules) || !Array.isArray(next.platforms) || !next.combined || !next.activity) {
      throw new Error('未能载入完整的页面数据，请重新连接。');
    }
    const previous = state;
    // A live event or retry may deliver the first snapshot after a failed request.
    const initial = initializeView || !previous;
    const previousID = selectedID;
    state = next;
    if (initial) {
      let requested = new URL(location.href).searchParams.get('module');
      if (requested === 'combined') requested = 'combined-' + selectedPlatform;
      if (requested && (requested === 'airports' || requested.startsWith('combined-') || next.modules.some(module => module.id === requested))) {
        selectedID = requested;
        if (requested.startsWith('combined-')) {
          selectedPlatform = requested.substring(9);
        }
        ui.body.classList.add('has-selection');
      } else if (mobileLayout.matches) {
        selectedID = null;
        ui.body.classList.remove('has-selection', 'preview-mode');
      } else {
        selectedID = defaultDetailSelection();
      }
    }
    if (next.platforms && !next.platforms.find(p => p.id === selectedPlatform && p.isEnabled)) {
      const activePlatform = next.platforms.find(p => p.isEnabled);
      if (activePlatform) selectedPlatform = activePlatform.id;
    }
    if (selectedID === 'airports') {
      // Airport aggregation is a stable top-level destination.
    } else if (selectedID && selectedID.startsWith('combined-')) {
      selectedID = 'combined-' + selectedPlatform;
    } else if (selectedID && !next.modules.some(module => module.id === selectedID)) {
      selectedID = 'combined-' + selectedPlatform;
    }
    if (!selectedID && !mobileLayout.matches) selectedID = defaultDetailSelection();
    const changedSelection = !initial && previousID !== selectedID;
    if (changedSelection) {
      detailTab = 'info';
      moduleArgumentsState = null;
      ++moduleArgumentsLoadToken;
      const url = new URL(location.href);
      if (url.searchParams.has('module')) {
        url.searchParams.set('module', selectedID);
        history.replaceState({ ...history.state, module: selectedID }, '', url);
      }
    }
    if (initial || renderCurrentDetail || changedSelection) {
      renderSidebar();
      renderActivity();
      renderDetail(false);
      if (initial && mobileLayout.matches && selectedID) resetMobileDetailScroll();
    } else {
      patchLiveState(previous, next);
      renderActivity();
    }
    if (initial) requestAnimationFrame(() => ui.body.classList.remove('initializing'));
    updateDesktopNavigationButtons();
    ++snapshotRevision;
}

function defaultDetailSelection() {
  const platform = state?.platforms?.find(item => item.isEnabled) || state?.platforms?.[0];
  if (platform) {
    selectedPlatform = platform.id;
    return `combined-${platform.id}`;
  }
  return state?.modules?.[0]?.id || null;
}

function updateDesktopNavigationButtons() {
  if (!ui.desktopBack || !ui.desktopForward) return;
  const currentIndex = Number(history.state?.relayIndex ?? 0);
  lastHistoryIndex = Math.max(lastHistoryIndex, currentIndex);
  ui.desktopBack.disabled = currentIndex <= 0;
  ui.desktopForward.disabled = currentIndex >= lastHistoryIndex;
}

function startStateEvents() {
  if (!('EventSource' in window)) {
    if (!statePollTimer) {
      statePollTimer = setInterval(() => { if (!document.hidden) loadState(false, false); }, 5000);
    }
    return;
  }
  stateEvents?.close();
  stateEvents = new EventSource('/api/events');
  stateEvents.addEventListener('state', event => {
    try {
      applyState(JSON.parse(event.data));
      clearTimeout(stateRecoveryTimer);
      stateRecoveryTimer = null;
      stateRecoveryAttempt = 0;
    } catch (_) {
      startStateRecovery();
    }
  });
  stateEvents.onerror = () => {
    if (document.hidden || stateRecoveryTimer) return;
    startStateRecovery();
  };
}

function startStateRecovery() {
  if (document.hidden || stateRecoveryTimer) return;
  const delay = Math.min(30_000, 1_000 * (2 ** stateRecoveryAttempt));
  stateRecoveryAttempt = Math.min(stateRecoveryAttempt + 1, 5);
  stateRecoveryTimer = setTimeout(async () => {
    stateRecoveryTimer = null;
    if (!await loadState(false, false)) startStateRecovery();
  }, delay);
}

function rowsChanged(before = [], after = [], keys) {
  return before.length !== after.length || after.some((row, i) => keys.some(key => row[key] !== before[i][key]));
}

function patchLiveState(previous, next) {
  const listChanged = rowsChanged(previous.modules, next.modules, ['id', 'name', 'sourceFormatTitle', 'sourceURL', 'outputFileName']);
  const iconsChanged = rowsChanged(previous.modules, next.modules, ['iconURL']);
  if (listChanged || iconsChanged) renderSidebar(); else patchSidebarLive();

  // Update images in place so live events cannot discard edited arguments or drafts.
  if (selectedID === 'airports') {
    const before = previous.airports, after = next.airports;
    if (before?.configurationPreview !== after?.configurationPreview ||
        rowsChanged(before?.subscriptions, after?.subscriptions, ['id', 'name', 'sourceURL', 'isEnabled', 'hasCache', 'lastUpdatedAt', 'lastError']) ||
        rowsChanged(before?.configurations, after?.configurations, ['id', 'path', 'isEnabled', 'lastWrittenAt'])) {
      renderAirportDetail(false);
      return;
    }
    if (!rowsChanged(before?.subscriptions, after?.subscriptions, ['iconURL'])) return;
    const icons = new Map((next.airports?.subscriptions || []).map(a => [a.id, a.iconURL]));
    for (const row of ui.detail.querySelectorAll('.airport-row')) {
      const id = row.querySelector('[data-airport-toggle]')?.dataset.airportToggle;
      if (icons.has(id)) patchIcon(row.querySelector('.module-icon'), icons.get(id), 'airplane.circle.fill');
    }
    return;
  }
  if (detailTab !== 'info') return;
  if (iconsChanged) {
    const icons = new Map(next.modules.map(m => [m.id, m.iconURL]));
    for (const input of ui.detail.querySelectorAll('[data-platform-module-toggle]')) {
      patchIcon(input.closest('.detail-row').querySelector('.module-icon'), icons.get(input.dataset.platformModuleToggle));
    }
    if (icons.has(selectedID)) patchIcon(ui.detail.querySelector('.module-detail-icon-clickable'), icons.get(selectedID));
  }
  if (selectedID && selectedID.startsWith('combined-')) {
    const currentPlatform = next.platforms.find(p => p.id === selectedPlatform) || next.platforms[0];
    const previousPlatform = previous.platforms.find(p => p.id === selectedPlatform);
    if (!currentPlatform || listChanged || previous.storageMode !== next.storageMode ||
        previousPlatform?.subscriptionURL !== currentPlatform.subscriptionURL || previousPlatform?.fileName !== currentPlatform.fileName) {
      renderCombinedDetail(false);
      return;
    }
    const enabled = new Set(currentPlatform.enabledModules);
    for (const input of ui.detail.querySelectorAll('[data-platform-module-toggle]')) {
      if (!input.disabled) input.checked = enabled.has(input.dataset.platformModuleToggle);
    }
    const bulk = ui.detail.querySelector('[data-action="toggle-all-modules"]');
    if (bulk) bulk.textContent = next.modules.length && next.modules.every(m => enabled.has(m.id)) ? '全部停用' : '全部启用';
    patchIcon(ui.detail.querySelector('.summary-module-icon'), currentPlatform.iconURL || '/summary-icon.png?v=2');
    patchDetailValue('包含来源', `${currentPlatform.enabledModules.length} / ${next.modules.length}`);
    patchDetailValue('最新更新', formatDate(next.combined.lastUpdatedAt, '尚未更新'));
    return;
  }

  const module = next.modules.find(item => item.id === selectedID);
  if (!module) return;
  if (ui.desktopTitle.textContent !== module.name) {
    ui.desktopTitle.textContent = ui.mobileTitle.textContent = module.name;
    const title = ui.detail.querySelector('.module-detail-copy h2');
    if (title) title.textContent = module.name;
  }
  const individual = ui.detail.querySelector('[data-individual-icloud-export]');
  if (individual && !individual.disabled) individual.checked = Boolean(module.exportsIndividualModuleToICloud);
  patchDetailValue('来源格式', module.sourceFormatTitle);
  patchDetailValue('汇总订阅', next.combined.subscriptionURL || '等待发布配置');
  patchDetailValue('上次更新', formatDate(module.lastUpdatedAt, '从未更新'));
}

function moduleHeaderIcon(url) {
  return url
    ? `<img src="${escapeAttribute(url)}" alt="" style="width: 100%; height: 100%; object-fit: cover;">`
    : `<span class="symbol" data-symbol="shippingbox" style="width: 24px; height: 24px; color: var(--secondary-label);"></span>`;
}

function patchIcon(container, url, symbol = 'shippingbox') {
  if (!container || (container.querySelector('img')?.getAttribute('src') || '') === (url || '')) return;
  if (container.matches('[data-action="edit-icon"]')) return setTemplateHTML(container, moduleHeaderIcon(url));
  if (container.classList.contains('module-icon')) {
    container.classList.toggle(symbol === 'shippingbox' ? 'placeholder' : 'airport-default-icon', !url);
  }
  setTemplateHTML(container, url ? '<img alt="" src="' + escapeAttribute(url) + '">' : '<span class="symbol" data-symbol="' + symbol + '"></span>');
}

function patchDetailValue(label, value) {
  const row = [...ui.detail.querySelectorAll('.detail-row')]
    .find(item => item.querySelector('.detail-label span:last-child')?.textContent === label);
  const target = row?.querySelector('.detail-value');
  if (target && target.textContent !== value) target.textContent = value;
}

function renderSummaryList() {
  if (!state || !state.platforms) return;
  const activePlatforms = state.platforms.filter(p => p.isEnabled);
  setTemplateHTML(ui.summaryList, activePlatforms.map(platform => {
    const isSelected = selectedID === `combined-${platform.id}`;
    return `<button class="summary-row ${isSelected ? 'selected' : ''}" data-platform-id="${platform.id}" type="button">
      <span class="module-icon summary-icon"><img src="${escapeAttribute(platform.iconURL || '/summary-icon.png?v=2')}" alt=""></span>
      <span class="module-copy"><strong>Surge Relay 汇总 (${platform.displayName})</strong><small>${platform.enabledModules.length} 个来源</small></span>
      <span class="symbol disclosure" data-symbol="chevron.right"></span>
    </button>`;
  }).join(''));
}

function renderAirportSummary() {
  const count = state?.airports?.subscriptions?.length || 0;
  setTemplateHTML(ui.airportSummaryList, `<button class="summary-row ${selectedID === 'airports' ? 'selected' : ''}" type="button">
    <span class="module-icon summary-icon airport-summary-icon"><img src="/airport-subscription-icon.png?v=3" alt=""></span>
    <span class="module-copy"><strong>订阅汇总</strong><small>${count} 个机场</small></span>
    <span class="symbol disclosure" data-symbol="chevron.right"></span>
  </button>`);
}

function patchSidebarLive() {
  renderAirportSummary();
  renderSummaryList();
}

function renderSidebar() {
  if (!state) return;
  const query = ui.search.value.trim().toLocaleLowerCase();
  const modules = state.modules.filter(module => [module.name, module.sourceURL, module.sourceFormatTitle, module.outputFileName].join('\n').toLocaleLowerCase().includes(query));
  renderAirportSummary();
  renderSummaryList();
  setTemplateHTML(ui.list, modules.length ? modules.map(moduleRow).join('') : `<div class="empty-state"><div><span class="symbol" data-symbol="magnifyingglass"></span><div>${query ? '没有搜索结果' : '还没有模块'}</div></div></div>`);
}

function moduleRow(module) {
  const icon = module.iconURL ? `<img src="${escapeAttribute(module.iconURL)}" alt="" loading="lazy">` : `<span class="symbol" data-symbol="shippingbox"></span>`;
  return `<div class="module-row ${selectedID === module.id ? 'selected' : ''}" data-id="${module.id}" role="button" tabindex="0">
    <span class="module-icon ${module.iconURL ? '' : 'placeholder'}">${icon}</span>
    <span class="module-copy"><strong>${escapeHTML(module.name)}</strong><small>${escapeHTML(module.sourceFormatTitle)}</small></span>
  </div>`;
}

function renderActivity() {
  if (!state) return;
  const activity = state.activity;
  ui.status.textContent = activity.status || '准备就绪';
  ui.refresh.disabled = activity.isWorking;
  if (activity.isWorking && activity.progress !== null) {
    const percent = Math.round(activity.progress * 100);
    ui.percent.textContent = `${percent}%`;
    ui.progressTrack.hidden = false;
    ui.progressFill.style.width = `${percent}%`;
  } else {
    ui.percent.textContent = '';
    ui.progressTrack.hidden = true;
    ui.progressFill.style.width = '0%';
  }
  ui.latestUpdate.textContent = formatDate(state.combined.lastUpdatedAt, '尚未更新');
}

function renderDetail(animate = true) {
  ui.body.classList.toggle('preview-mode', detailTab === 'preview' && Boolean(selectedID));
  ui.body.classList.toggle('airport-page', selectedID === 'airports');
  if (state && !selectedID && !mobileLayout.matches) selectedID = defaultDetailSelection();
  if (!state || !selectedID) {
    if (ui.mobileTitleIcon) ui.mobileTitleIcon.style.display = 'none';
    setTemplateHTML(ui.desktopActions, '');
    setTemplateHTML(ui.mobileActions, '');
    setDetailHTML('', false);
    return;
  }
  if (selectedID === 'airports') {
    ui.mobileTitle.textContent = '订阅汇总';
    if (ui.mobileTitleIcon) {
      setTemplateHTML(ui.mobileTitleIcon, brandIconMarkup());
      ui.mobileTitleIcon.style.display = 'block';
    }
    ui.desktopTitle.textContent = '订阅汇总';
    renderAirportDetail(animate);
  }
  else if (selectedID && selectedID.startsWith('combined-')) {
    const currentPlatform = state.platforms?.find(p => p.id === selectedPlatform) || state.platforms?.[0] || { displayName: 'iOS' };
    const name = `Surge Relay 汇总 (${currentPlatform.displayName})`;
    ui.mobileTitle.textContent = name;
    if (ui.mobileTitleIcon) {
      setTemplateHTML(ui.mobileTitleIcon, brandIconMarkup());
      ui.mobileTitleIcon.style.display = 'block';
    }
    ui.desktopTitle.textContent = name;
    renderCombinedDetail(animate);
  }
  else {
    const module = state.modules.find(item => item.id === selectedID);
    if (module) {
      ui.mobileTitle.textContent = module.name;
      if (ui.mobileTitleIcon) {
        setTemplateHTML(ui.mobileTitleIcon, brandIconMarkup());
        ui.mobileTitleIcon.style.display = 'block';
      }
      ui.desktopTitle.textContent = module.name;
      renderModuleDetail(module, animate);
    }
  }
}

function setDetailHTML(content, animate = true) {
  setTemplateHTML(ui.detail, `<div class="detail-stage ${animate ? 'page-enter' : ''}">${content}</div>`);
}

function detailToolbar(module = null) {
  const controls = `
    <div class="segmented-control" aria-label="显示方式">
      <button data-action="tab-info" class="${detailTab === 'info' ? 'selected' : ''}"><span class="symbol" data-symbol="info.circle"></span><span>详情</span></button>
      <button data-action="tab-preview" class="${detailTab === 'preview' ? 'selected' : ''}"><span class="symbol" data-symbol="curlybraces"></span><span>预览</span></button>
    </div>
    ${module ? `<button class="button destructive" data-action="delete"><span class="symbol" data-symbol="trash"></span>删除</button>` : ''}`;
  setTemplateHTML(ui.desktopActions, controls);
  setTemplateHTML(ui.mobileActions, controls);
  return '';
}

function renderCombinedDetail(animate = true) {
  const currentPlatform = state.platforms?.find(p => p.id === selectedPlatform) || state.platforms?.[0] || { id: 'iOS', displayName: 'iOS', fileName: 'Surge-Relay.sgmodule', subscriptionURL: null, enabledModules: [] };
  if (detailTab === 'preview') {
    setDetailHTML(detailToolbar() + previewShell(currentPlatform.fileName, false), animate);
    loadPreview(`/api/combined/preview?platform=${selectedPlatform}`, false);
    return;
  }

  const subscription = state.storageMode === 'local'
    ? `<section class="form-section-view"><h3 class="section-heading">iCloud 云盘</h3><div class="group-box"><div class="icloud-sync-card"><img src="/icloud-icon.png?v=1" alt=""><div class="icloud-sync-copy"><strong>通过 iCloud 保持 Surge Relay 同步</strong><span>iCloud/Surge/${escapeHTML(currentPlatform.fileName)}</span></div></div></div></section>`
    : (currentPlatform.subscriptionURL ? `<section class="form-section-view"><h3 class="section-heading">GitHub 私有仓库</h3><div class="group-box"><div class="icloud-sync-card"><img src="/github-icon.png?v=1" alt=""><div class="icloud-sync-copy"><strong>通过 GitHub 保持 Surge Relay 同步</strong><span>经 Cloudflare Worker 分发稳定订阅</span></div></div><div class="detail-row action-row"><div class="detail-value monospaced">${escapeHTML(currentPlatform.subscriptionURL)}</div><div><button class="button" data-action="copy" data-value="${escapeAttribute(currentPlatform.subscriptionURL)}"><span class="symbol" data-symbol="copy"></span>拷贝地址</button></div></div></div></section>` : '');

  const sourceModulesList = state.modules.map(module => {
    const isModuleEnabled = currentPlatform.enabledModules.includes(module.id);
    const icon = module.iconURL
      ? `<img src="${escapeAttribute(module.iconURL)}" alt="" loading="lazy">`
      : `<span class="symbol" data-symbol="shippingbox"></span>`;
    return `
      <div class="detail-row individual-output-row" style="min-height: 48px; padding: 10px 14px;">
        <div class="detail-label" style="min-width: 0; display: flex; align-items: center; gap: 10px;">
          <span class="module-icon ${module.iconURL ? '' : 'placeholder'}" style="width: 28px; height: 28px; border-radius: 7px; overflow: hidden; flex-shrink: 0; display: inline-flex; align-items: center; justify-content: center;">
            ${icon}
          </span>
          <span style="font-size: 14px; font-weight: 500; color: var(--label); overflow: hidden; text-overflow: ellipsis; white-space: nowrap;">
            ${escapeHTML(module.name)}
          </span>
        </div>
        <label class="module-toggle">
          <input type="checkbox" data-platform-module-toggle="${module.id}" data-platform-id="${currentPlatform.id}" ${isModuleEnabled ? 'checked' : ''}>
          <span class="toggle-track" aria-hidden="true"></span>
        </label>
      </div>
    `;
  }).join('');

  const allEnabled = state.modules.length > 0 && state.modules.every(m => currentPlatform.enabledModules.includes(m.id));
  const modulesSection = `
    <section class="form-section-view">
      <div class="section-heading-row"><h3 class="section-heading">来源模块选择</h3><button class="section-action" data-action="toggle-all-modules" data-platform-id="${currentPlatform.id}" type="button">${allEnabled ? '全部停用' : '全部启用'}</button></div>
      <div class="group-box" style="padding:0;overflow:hidden;">
        ${sourceModulesList}
      </div>
    </section>
  `;

  const combinedHeader = `
    <section class="form-section-view module-detail-header-section">
      <div class="group-box module-detail-header-card">
        <div class="module-detail-icon-clickable summary-module-icon">
          <img src="${escapeAttribute(currentPlatform.iconURL || '/summary-icon.png?v=2')}" alt="">
        </div>
        <div class="module-detail-copy">
          <h2>Surge Relay 汇总 (${escapeHTML(currentPlatform.displayName)})</h2>
        </div>
      </div>
    </section>
  `;
  setDetailHTML(`${detailToolbar()}
    ${combinedHeader}
    <section class="form-section-view"><h3 class="section-heading">汇总模块</h3><div class="group-box">
      ${detailRow('square.stack.3d.up.fill', '名称', `Surge Relay 汇总 (${currentPlatform.displayName})`)}
      ${detailRow('shippingbox', '包含来源', `${currentPlatform.enabledModules.length} / ${state.modules.length}`)}
      ${detailRow('clock', '最新更新', formatDate(state.combined.lastUpdatedAt, '尚未更新'))}
    </div></section>${subscription}${modulesSection}`, animate);
}

function renderAirportDetail(animate = true) {
  const overview = state.airports || { subscriptions: [], configurations: [], configurationPreview: '' };
  const subscriptions = overview.subscriptions || [];
  const configurations = overview.configurations || [];
  const canWrite = subscriptions.some(item => item.isEnabled && item.hasCache)
    && configurations.some(item => item.isEnabled);
  const toolbar = `<button class="icon-button airport-add-button" data-action="add-airport" type="button" aria-label="添加机场" title="添加机场"><span class="symbol" data-symbol="plus"></span></button>`;
  setTemplateHTML(ui.desktopActions, toolbar);
  setTemplateHTML(ui.mobileActions, toolbar);

  const airportRows = subscriptions.length ? subscriptions.map(airport => {
    let host = airport.sourceURL;
    try { host = new URL(airport.sourceURL).host || airport.sourceURL; } catch (_) {}
    const icon = airport.iconURL
      ? `<img src="${escapeAttribute(airport.iconURL)}" alt="" loading="lazy">`
      : `<span class="symbol" data-symbol="airplane.circle.fill" aria-hidden="true"></span>`;
    const status = airport.lastError
      ? `<small class="airport-error">${escapeHTML(airport.lastError)}</small>`
      : `<small>${escapeHTML(host)}${airport.lastUpdatedAt ? ` · ${escapeHTML(formatDate(airport.lastUpdatedAt))}` : ''}</small>`;
    return `<div class="airport-row">
      <span class="module-icon ${airport.iconURL ? '' : 'airport-default-icon'}">${icon}</span>
      <span class="airport-copy"><strong>${escapeHTML(airport.name)}</strong>${status}</span>
      <div class="airport-actions">
        <label class="module-toggle" title="写入 Surge 配置"><input type="checkbox" data-airport-toggle="${airport.id}" ${airport.isEnabled ? 'checked' : ''}><span class="toggle-track" aria-hidden="true"></span></label>
        <button class="icon-button" data-action="refresh-airport" data-airport-id="${airport.id}" type="button" title="刷新" aria-label="刷新"><span class="symbol" data-symbol="refresh"></span></button>
        <button class="icon-button" data-action="preview-airport" data-airport-id="${airport.id}" type="button" title="预览缓存" aria-label="预览缓存" ${airport.hasCache ? '' : 'disabled'}><span class="symbol" data-symbol="doc.text"></span></button>
        <button class="button" data-action="edit-airport" data-airport-id="${airport.id}" type="button">编辑</button>
        <button class="icon-button destructive-icon" data-action="delete-airport" data-airport-id="${airport.id}" type="button" title="删除" aria-label="删除"><span class="symbol" data-symbol="trash"></span></button>
      </div>
    </div>`;
  }).join('') : `<div class="airport-empty"><img src="/airport-subscription-icon.png?v=3" alt=""><strong>还没有机场</strong><button class="button" data-action="add-airport" type="button">添加机场</button></div>`;

  const configurationRows = configurations.map(configuration => {
    const fileName = configuration.path.split('/').filter(Boolean).pop() || configuration.path;
    const directory = configuration.path.slice(0, Math.max(0, configuration.path.lastIndexOf('/'))) || '/';
    return `<div class="configuration-row">
      <span class="symbol configuration-file-icon" data-symbol="doc.text"></span>
      <span class="airport-copy"><strong>${escapeHTML(fileName)}</strong><small>${escapeHTML(directory)}${configuration.lastWrittenAt ? ` · 写入于 ${escapeHTML(formatDate(configuration.lastWrittenAt))}` : ''}</small></span>
      <div class="airport-actions">
        <label class="module-toggle" aria-disabled="true"><input type="checkbox" data-configuration-toggle="${configuration.id}" ${configuration.isEnabled ? 'checked' : ''} disabled><span class="toggle-track" aria-hidden="true"></span></label>
        <button class="button" data-action="edit-configuration" data-configuration-id="${configuration.id}" type="button" disabled>编辑</button>
        <button class="icon-button destructive-icon" data-action="delete-configuration" data-configuration-id="${configuration.id}" type="button" title="请前往服务器端进行设置" aria-label="移除" disabled><span class="symbol" data-symbol="trash"></span></button>
      </div>
    </div>`;
  }).join('');

  const configurationSections = `<section class="form-section-view"><div class="section-heading-row"><h3 class="section-heading">Surge 配置</h3></div><div class="group-box configuration-list">
      ${configurationRows}
      <div class="airport-section-actions"><div class="airport-action-leading"><button class="button" data-action="add-configuration" type="button" disabled>添加配置文件</button><span class="client-mode-inline-note">请前往服务器端进行设置</span></div><button class="button primary" data-action="write-airports" type="button" ${canWrite ? '' : 'disabled'}>写入配置</button></div>
    </div></section>`;
  const configurationPreview = `<section class="form-section-view airport-configuration-preview"><div class="section-heading-row"><h3 class="section-heading">配置预览</h3></div><div class="group-box"><pre>${escapeHTML(overview.configurationPreview || '')}</pre></div></section>`;

  setDetailHTML(`
    <section class="form-section-view"><div class="section-heading-row"><h3 class="section-heading">机场</h3></div><div class="group-box airport-list">${airportRows}</div></section>
    ${configurationSections}
    ${configurationPreview}
  `, animate);
}

function renderModuleDetail(module, animate = true) {
  if (detailTab === 'preview') {
    setDetailHTML(detailToolbar(module) + previewShell(module.outputFileName, true), animate);
    loadPreview(`/api/modules/${module.id}/preview`, true);
    return;
  }
  const iconHtml = moduleHeaderIcon(module.iconURL);
  const headerSection = `
    <section class="form-section-view module-detail-header-section">
      <div class="group-box module-detail-header-card">
        <div class="module-detail-icon-clickable" data-action="edit-icon" title="点按修改图标">
          ${iconHtml}
        </div>
        <div class="module-detail-copy">
          <h2>${escapeHTML(module.name)}</h2>
          <div class="module-detail-actions">
            <button class="link-button" data-action="edit-icon" type="button">修改图标</button>
            <button class="link-button" data-action="edit" type="button">编辑模块</button>
          </div>
        </div>
      </div>
    </section>
  `;
  const advanced = module.advancedSummary ? `<section class="form-section-view"><h3 class="section-heading">高级设置</h3><div class="group-box"><div class="detail-row"><div class="detail-label"><span class="symbol" data-symbol="slider.horizontal.3"></span><span>已应用</span></div><div class="detail-value advanced-summary">${escapeHTML(module.advancedSummary)}</div></div></div></section>` : '';
  const published = state.storageMode === 'gitHub' ? `<section class="form-section-view"><h3 class="section-heading">GitHub 私有仓库</h3><div class="group-box">
    <div class="icloud-sync-card"><img src="/github-icon.png?v=2" alt=""><div class="icloud-sync-copy"><strong>通过 GitHub 同步独立模块</strong><span>经 Cloudflare Worker 分发稳定订阅</span></div></div>
    ${module.publishedURL ? `<div class="detail-row action-row"><div class="detail-value monospaced">${escapeHTML(module.publishedURL)}</div><div><button class="button" data-action="copy" data-value="${escapeAttribute(module.publishedURL)}"><span class="symbol" data-symbol="copy"></span>拷贝地址</button></div></div>` : '<div class="detail-row action-row"><div class="detail-value">完成发布配置后，这里会出现该模块自己的稳定地址。</div></div>'}
    <div class="detail-note">
      <span class="symbol" data-symbol="info.circle"></span>
      <span>提示：若要自行修改模块内容，请通过上方“预览”标签页进行编辑。直接修改 GitHub 里的生成模块将在下次发布时被覆盖。</span>
    </div>
  </div></section>` : '';
  const error = module.lastError ? `<section class="form-section-view"><h3 class="section-heading">最近一次更新失败</h3><div class="group-box"><div class="detail-row action-row error-box"><strong>更新失败</strong><div>${escapeHTML(module.lastError)}</div><small>如果该来源有缓存，总模块会继续沿用它上一次成功版本。</small></div></div></section>` : '';
  const conflict = module.hasOverrideConflict ? `<section class="form-section-view"><h3 class="section-heading">本地编辑冲突</h3><div class="group-box"><div class="detail-row action-row error-box"><strong>上游内容已经变化</strong><div>当前仍在使用本地编辑。可在预览中比较内容后保留或恢复。</div><div><button class="button" data-action="accept-override">保留本地编辑</button><button class="button" data-action="tab-preview">前往预览</button></div></div></div></section>` : '';
  const individualOutput = state.storageMode === 'local' ? `<section class="form-section-view"><h3 class="section-heading">iCloud 云盘</h3><div class="group-box">
    <div class="icloud-sync-card individual-sync-card"><img src="/icloud-icon.png?v=2" alt=""><div class="icloud-sync-copy"><strong>输出独立模块至 iCloud 云盘</strong><span>iCloud/Surge/${escapeHTML(individualRelayFileName(module.outputFileName))}</span></div><label class="module-toggle" aria-label="输出独立模块至 iCloud 云盘"><input type="checkbox" data-individual-icloud-export ${module.exportsIndividualModuleToICloud ? 'checked' : ''}><span class="toggle-track" aria-hidden="true"></span></label></div>
    <div class="arguments-footer"><small>开启后在 Surge 文件夹生成该模块的独立文件；关闭后自动删除。汇总模块不受影响。</small></div>
    <div class="detail-note">
      <span class="symbol" data-symbol="info.circle"></span>
      <span>提示：若要自行修改模块内容，请通过上方“预览”标签页进行编辑。直接修改 iCloud 生成的同步文件将在下一次同步时被覆盖。</span>
    </div>
  </div></section>` : '';
  const argumentsSlot = moduleArgumentsState?.moduleID === module.id
    ? argumentsSectionHTML(moduleArgumentsState)
    : '<div id="module-arguments-slot"></div>';
  setDetailHTML(`${detailToolbar(module)}
    ${headerSection}
    <section class="form-section-view"><h3 class="section-heading">模块信息</h3><div class="group-box">
      ${detailRow('link', '原始地址', `<a href="${escapeAttribute(module.sourceURL)}" target="_blank" rel="noreferrer">${escapeHTML(module.sourceURL)}</a>`, true)}
      ${detailRow('doc.text', '来源格式', module.sourceFormatTitle)}
      ${detailRow('clock', '上次更新', formatDate(module.lastUpdatedAt, '从未更新'))}
    </div></section>
    ${argumentsSlot}${individualOutput}${advanced}${conflict}${published}${error}`, animate);
  if (moduleArgumentsState?.moduleID === module.id) {
    refreshArgumentActions();
  } else {
    loadModuleArguments(module.id);
  }
}

function argumentsSectionHTML(payload) {
  if (!payload?.arguments?.length) return '';
  const rows = payload.arguments.map(argument => {
    const key = argument.key;
    const defaultValue = String(argument.defaultValue ?? '');
    const value = String(argument.value ?? defaultValue);
    const isBool = ['true', 'false'].includes(defaultValue.toLowerCase());
    const control = isBool
      ? `<label class="module-toggle" aria-label="${escapeAttribute(key)}"><input type="checkbox" data-argument-key="${escapeAttribute(key)}" data-default-value="${escapeAttribute(defaultValue)}" ${value.toLowerCase() === 'true' ? 'checked' : ''}><span class="toggle-track" aria-hidden="true"></span></label>`
      : `<input type="text" data-argument-key="${escapeAttribute(key)}" data-default-value="${escapeAttribute(defaultValue)}" value="${escapeAttribute(value)}" placeholder="${escapeAttribute(defaultValue)}" autocomplete="off" spellcheck="false">`;
    return `<div class="detail-row argument-row"><div class="argument-name" title="默认值：${escapeAttribute(defaultValue)}">${escapeHTML(key)}</div><div class="argument-control">${control}</div></div>`;
  }).join('');
  const help = payload.help
    ? `<details class="parameter-help"><summary><span class="symbol" data-symbol="chevron.right"></span><span>参数说明</span></summary><p>${escapeHTML(payload.help)}</p></details>`
    : '';
  return `<section class="form-section-view" id="module-arguments-section"><h3 class="section-heading">模块参数</h3><div class="group-box">
    ${rows}
    <div class="arguments-footer argument-buttons-footer">
      <div class="arguments-actions">
        <button class="button" data-action="reset-arguments" type="button" disabled>恢复默认值</button>
        <button class="button primary" data-action="apply-arguments" type="button" disabled>确认</button>
      </div>
    </div>
    ${help}
  </div></section>`;
}

async function loadModuleArguments(moduleID) {
  const token = ++moduleArgumentsLoadToken;
  try {
    const payload = await api(`/api/modules/${moduleID}/arguments`);
    if (token !== moduleArgumentsLoadToken || selectedID !== moduleID || detailTab !== 'info') return;
    moduleArgumentsState = {
      moduleID,
      arguments: Array.isArray(payload.arguments) ? payload.arguments : [],
      help: payload.help || null
    };
    const slot = document.querySelector('#module-arguments-slot');
    const html = argumentsSectionHTML(moduleArgumentsState);
    if (slot) {
      if (!html) {
        slot.remove();
      } else {
        const template = document.createElement('template');
        template.innerHTML = html;
        slot.replaceWith(template.content);
        refreshArgumentActions();
      }
    } else if (html && selectedID === moduleID) {
      renderDetail(false);
    }
  } catch (error) {
    if (token !== moduleArgumentsLoadToken || selectedID !== moduleID) return;
    const slot = document.querySelector('#module-arguments-slot');
    if (slot) slot.remove();
  }
}

function readArgumentValuesFromDOM() {
  const values = {};
  document.querySelectorAll('#module-arguments-section [data-argument-key]').forEach(input => {
    const key = input.dataset.argumentKey;
    if (!key) return;
    if (input.type === 'checkbox') {
      values[key] = input.checked ? 'true' : 'false';
    } else {
      values[key] = input.value.trim();
    }
  });
  return values;
}

function normalizedArgumentValue(value) {
  return String(value ?? '').trim();
}

function refreshArgumentActions() {
  const section = document.querySelector('#module-arguments-section');
  if (!section || !moduleArgumentsState?.arguments?.length) return;
  const values = readArgumentValuesFromDOM();
  let hasPendingChanges = false;
  let hasNonDefault = false;
  for (const argument of moduleArgumentsState.arguments) {
    const current = normalizedArgumentValue(values[argument.key] ?? argument.defaultValue);
    const saved = normalizedArgumentValue(argument.value ?? argument.defaultValue);
    const defaults = normalizedArgumentValue(argument.defaultValue);
    if (current !== saved) hasPendingChanges = true;
    if (current !== defaults) hasNonDefault = true;
  }
  const resetButton = section.querySelector('[data-action="reset-arguments"]');
  const applyButton = section.querySelector('[data-action="apply-arguments"]');
  if (resetButton) resetButton.disabled = !hasNonDefault;
  if (applyButton) applyButton.disabled = !hasPendingChanges || pendingArgumentWrites.has(moduleArgumentsState.moduleID);
}

async function applyModuleArguments() {
  const current = moduleArgumentsState;
  if (!current || selectedID !== current.moduleID || pendingArgumentWrites.has(current.moduleID)) return;
  const values = readArgumentValuesFromDOM();
  pendingArgumentWrites.add(current.moduleID);
  refreshArgumentActions();
  try {
    const result = await api(`/api/modules/${current.moduleID}/arguments`, {
      method: 'PUT',
      json: { values }
    });
    if (current !== moduleArgumentsState) return;
    showToast(result.message || '模块参数已保存');
    moduleArgumentsState = {
      ...current,
      arguments: current.arguments.map(argument => ({
        ...argument,
        value: values[argument.key] ?? argument.defaultValue
      }))
    };
    await loadState(false, false);
  } catch (error) {
    showToast(error.message, true);
  } finally {
    pendingArgumentWrites.delete(current.moduleID);
    if (moduleArgumentsState?.moduleID === current.moduleID) refreshArgumentActions();
  }
}

async function resetModuleArguments() {
  if (!moduleArgumentsState?.moduleID || selectedID !== moduleArgumentsState.moduleID) return;
  const section = document.querySelector('#module-arguments-section');
  if (!section) return;
  section.querySelectorAll('[data-argument-key]').forEach(input => {
    const defaultValue = input.dataset.defaultValue ?? '';
    if (input.type === 'checkbox') {
      input.checked = defaultValue.toLowerCase() === 'true';
    } else {
      input.value = defaultValue;
    }
  });
  refreshArgumentActions();
}

function detailRow(icon, label, value, raw = false) {
  return `<div class="detail-row"><div class="detail-label"><span class="symbol" data-symbol="${icon}"></span><span>${escapeHTML(label)}</span></div><div class="detail-value">${raw ? value : escapeHTML(String(value ?? '—'))}</div></div>`;
}

function individualRelayFileName(value) {
  const trimmed = String(value || '').trim();
  const withoutExtension = trimmed.toLowerCase().endsWith('.sgmodule') ? trimmed.slice(0, -'.sgmodule'.length) : trimmed;
  const base = withoutExtension
    .replace(/[\/\\:*?"<>|]/g, '-')
    .replace(/\s+/g, '-')
    .replace(/^[.\-\s]+|[.\-\s]+$/g, '');
  const normalized = base || 'Untitled';
  return normalized.toLowerCase().endsWith('-surgerelay')
    ? `${normalized}.sgmodule`
    : `${normalized}-SurgeRelay.sgmodule`;
}

function previewShell(label, editable) {
  clearTimeout(previewSearchDebounceTimer);
  previewSearchDebounceTimer = null;
  previewSearchQuery = '';
  previewSearchMatches = [];
  previewSearchIndex = -1;
  previewEditorMirrorDirty = false;
  return `<section class="preview-shell">
    <div class="preview-toolbar"><span class="preview-label">${escapeHTML(label)}</span><button class="button copy-button" data-action="copy-preview" disabled><span class="symbol" data-symbol="copy"></span>拷贝全部</button>${editable ? `<button class="button" data-action="restore-preview" disabled><span class="symbol" data-symbol="arrow.uturn.backward"></span>恢复</button><button class="button primary" data-action="save-preview" disabled>写入</button>` : ''}</div>
    <div class="preview-code-stage">
      <div class="preview-search-wrap">
        <div class="preview-search-field">
          <span class="symbol" data-symbol="magnifyingglass"></span>
          <input id="preview-search-input" type="search" placeholder="搜索" autocomplete="off" aria-label="搜索预览内容">
          <span class="preview-search-count" id="preview-search-count" aria-live="polite"></span>
        </div>
        <div class="preview-search-navigation" aria-label="搜索结果导航">
          <button class="preview-search-button previous" data-action="preview-search-previous" type="button" aria-label="上一个结果" disabled><span class="symbol" data-symbol="chevron.left"></span></button>
          <button class="preview-search-button next" data-action="preview-search-next" type="button" aria-label="下一个结果" disabled><span class="symbol" data-symbol="chevron.right"></span></button>
        </div>
      </div>
      ${editable ? '<div class="code-editor-stack"><pre class="code-editor-highlight-layer" id="code-editor-highlight-layer" aria-hidden="true">正在载入…</pre><textarea class="code-editor" id="code-editor" spellcheck="false" aria-label="模块内容">正在载入…</textarea></div>' : '<pre class="code-view" id="code-view">正在载入…</pre>'}
    </div>
  </section>`;
}

async function loadPreview(path, editable) {
  const generation = ++previewLoadGeneration;
  previewPath = path;
  previewText = previewSavedText = '';
  previewETag = null;
  const target = document.querySelector(editable ? '#code-editor' : '#code-view');
  if (editable && target) target.disabled = true;
  try {
    // A quick round trip to the same editor must read back the completed write.
    const pending = pendingPreviewWrites.get(path);
    if (pending) {
      await pending.catch(() => {});
      if (generation !== previewLoadGeneration || !target?.isConnected) return;
    }
    const { data: text, etag } = await api(path, { metadata: true });
    if (generation !== previewLoadGeneration || !target?.isConnected) return;
    previewText = text; previewSavedText = text; previewETag = etag;
    document.querySelector('[data-action="copy-preview"]').disabled = false;
    if (editable) {
      try {
        const draft = JSON.parse(localStorage.getItem(previewDraftKey(path)) || 'null');
        if (draft && typeof draft.text === 'string' && typeof draft.base === 'string' && draft.text !== text) {
          previewText = draft.text; previewSavedText = draft.base;
          if (draft.base !== text) previewETag = draft.etag;
          showToast(draft.base === text ? '已恢复未保存草稿' : '草稿已恢复；服务器内容已变化，保存前请拷贝草稿并重新载入比较。', draft.base !== text);
        }
      } catch (_) {}
      target.value = previewText; target.disabled = false;
      document.querySelector('[data-action="restore-preview"]').disabled = !previewETag;
      previewEditorMirrorDirty = true; rebuildPreviewEditorMirror();
      const save = document.querySelector('[data-action="save-preview"]');
      if (save) save.disabled = previewText === previewSavedText;
      target.addEventListener('input', () => {
        previewText = target.value; previewEditorMirrorDirty = true; persistPreviewDraft();
        if (save) save.disabled = previewText === previewSavedText || pendingPreviewWrites.has(path);
        refreshPreviewSearch(false);
      });
      target.addEventListener('scroll', syncPreviewEditorHighlightScroll, { passive: true });
    } else { setTemplateHTML(target, highlightCode(text)); }
    refreshPreviewSearch(false);
  } catch (error) {
    if (generation !== previewLoadGeneration || !target?.isConnected) return;
    const message = '预览加载失败，请点按“预览”重试。';
    if (editable) {
      target.value = message;
      document.querySelector('#code-editor-highlight-layer').textContent = message;
    } else target.textContent = message;
    showToast(error.message, true);
  }
}


function advancedGroupMarkup(group) {
  return `<details class="option-group" data-option-group="${group.id}"><summary><span class="symbol" data-symbol="chevron.right"></span>${escapeHTML(group.title)}</summary><div class="option-content">${group.description ? `<p class="option-description">${escapeHTML(group.description)}</p>` : ''}${group.paired ? pairedOptionsMarkup(group) : group.fields.map(optionFieldMarkup).join('')}</div></details>`;
}

function optionFieldMarkup(field) {
  if (field.type === 'heading') return `<div class="option-row"><strong>${escapeHTML(field.label)}</strong></div>`;
  if (field.type === 'toggle') return `<label class="option-row option-toggle"><span>${escapeHTML(field.label)}</span><input name="option_${field.key}" type="checkbox" role="switch"><span class="toggle-track" aria-hidden="true"></span></label>`;
  const separators = { scriptConversionKeywords: '+', responseScriptConversionKeywords: '+', includeKeywords: '+', excludeKeywords: '+', mitmAdd: ',', mitmRemove: ',', sniKeywords: '+', preMatchingKeywords: '+' };
  if (separators[field.key]) {
    const name = `option_${field.key}`;
    return `<div class="option-row keyword-editor" data-keyword-editor="${name}" data-separator="${separators[field.key]}">
      <label>${escapeHTML(field.label)}</label><div class="keyword-entry"><input data-keyword-input type="text" placeholder="输入一项"><button type="button" class="keyword-add-button" data-keyword-add disabled aria-label="添加${escapeAttribute(field.label)}">＋</button></div>
      <input type="hidden" name="${name}"><div class="keyword-chips" data-keyword-chips hidden></div>
      ${field.help && !field.help.includes('分隔') ? `<p class="option-help">${escapeHTML(field.help)}</p>` : ''}</div>`;
  }
  const input = field.type === 'textarea'
    ? `<textarea name="option_${field.key}" rows="2" placeholder="${escapeAttribute(field.prompt)}"></textarea>`
    : `<input name="option_${field.key}" type="text" placeholder="${escapeAttribute(field.prompt)}">`;
  return `<div class="option-row"><label for="option_${field.key}">${escapeHTML(field.label)}</label>${input}${field.help ? `<p class="option-help">${escapeHTML(field.help)}</p>` : ''}</div>`;
}

function setAdvancedExpanded(expanded) {
  ui.advancedMaster.setAttribute('aria-expanded', String(expanded));
  ui.advancedContent.setAttribute('aria-hidden', String(!expanded));
  ui.advancedContent.classList.toggle('expanded', expanded);
}

async function animateAdvancedResize(expanded) {
  const dialog = ui.moduleDialog;
  if (!dialog.open || window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
    setAdvancedExpanded(expanded);
    return;
  }

  const beforeHeight = dialog.getBoundingClientRect().height;
  const previousTransition = ui.advancedContent.style.transition;
  ui.advancedContent.style.transition = 'none';
  setAdvancedExpanded(expanded);
  void ui.advancedContent.offsetHeight;
  const afterHeight = dialog.getBoundingClientRect().height;
  ui.advancedContent.style.transition = previousTransition;

  if (Math.abs(afterHeight - beforeHeight) < 1) return;
  dialog.style.height = `${beforeHeight}px`;
  const animation = dialog.animate(
    [{ height: `${beforeHeight}px` }, { height: `${afterHeight}px` }],
    { duration: 280, easing: 'cubic-bezier(.2,.8,.2,1)' }
  );
  try { await animation.finished; } catch (_) {}
  dialog.style.height = '';
}

async function animateOptionGroup(group) {
  if (!group || group.dataset.animating === 'true') return;
  const content = group.querySelector('.option-content');
  if (!content) return;
  group.dataset.animating = 'true';
  const opening = !group.open;
  if (opening) {
    content.style.height = '0px';
    content.style.opacity = '0';
    group.open = true;
  }
  const fullHeight = content.scrollHeight;
  const animation = content.animate(
    opening
      ? [{ height: '0px', opacity: 0 }, { height: `${fullHeight}px`, opacity: 1 }]
      : [{ height: `${fullHeight}px`, opacity: 1 }, { height: '0px', opacity: 0 }],
    { duration: 220, easing: 'cubic-bezier(.2,.8,.2,1)' }
  );
  try { await animation.finished; } catch (_) {}
  if (!opening) group.open = false;
  content.style.height = '';
  content.style.opacity = '';
  delete group.dataset.animating;
}

function updateNativeModuleState() {
  const form = ui.moduleForm.elements;
  const url = form.sourceURL.value.trim().toLowerCase();
  const native = form.sourceFormat.value === 'surge' || (form.sourceFormat.value === 'automatic' && (url.endsWith('.sgmodule') || url.includes('/surge/')));
  ui.nativeNote.hidden = !native;
  ui.advancedOptions.hidden = native;
}

function scheduleNameLookup() {
  clearTimeout(nameLookupTimer);
  const form = ui.moduleForm.elements;
  const sourceURL = form.sourceURL.value.trim();
  if (!/^https?:\/\//i.test(sourceURL) || manualNameEdited) return;
  const sequence = ++nameLookupSequence;
  nameLookupTimer = setTimeout(async () => {
    try {
      const payload = await api('/api/source/name', { method: 'POST', json: { url: sourceURL } });
      if (sequence !== nameLookupSequence || form.sourceURL.value.trim() !== sourceURL || manualNameEdited) return;
      autoFilledName = payload.name || '';
      form.name.value = autoFilledName;
    } catch (_) {}
  }, 500);
}

function collectScriptHubOptions() {
  const options = { ...scriptHubDefaults };
  Object.keys(options).forEach(key => {
    const field = ui.moduleForm.elements[`option_${key}`];
    if (!field) return;
    options[key] = typeof options[key] === 'boolean' ? field.checked : field.value;
  });
  return options;
}

function populateScriptHubOptions(values = scriptHubDefaults) {
  const options = { ...scriptHubDefaults, ...(values || {}) };
  Object.keys(options).forEach(key => {
    const field = ui.moduleForm.elements[`option_${key}`];
    if (!field) return;
    if (typeof options[key] === 'boolean') field.checked = options[key]; else field.value = options[key] || '';
  });
  ui.advancedOptions.querySelectorAll('[data-keyword-editor]').forEach(editor => { editor.querySelector('[data-keyword-input]').value = ''; renderAirportKeywordEditor(editor); });
  ui.advancedOptions.querySelectorAll('[data-paired-editor]').forEach(populatePairedOptions);
  advancedGroups.forEach(group => {
    const configured = group.fields.some(field => field.key && options[field.key] !== scriptHubDefaults[field.key]);
    const element = ui.advancedOptions.querySelector(`[data-option-group="${group.id}"]`);
    if (element) element.open = configured;
  });
}

function hasAdvancedValues(values) { return Object.keys(scriptHubDefaults).some(key => (values?.[key] ?? scriptHubDefaults[key]) !== scriptHubDefaults[key]); }

function handleListClick(event) {
  if (event.target.closest('.module-toggle')) return;
  const row = event.target.closest('.module-row');
  if (row) selectItem(row.dataset.id);
}

async function handleListChange(event) {
  const input = event.target.closest('[data-module-toggle]');
  if (!input) return;
  try { await api(`/api/modules/${input.dataset.moduleToggle}/enabled`, { method: 'POST', json: { enabled: input.checked } }); await loadState(false, true); }
  catch (error) { input.checked = !input.checked; showToast(error.message, true); }
}

async function handleDetailClick(event) {
  const platformBtn = event.target.closest('#platform-segmented-control button');
  if (platformBtn) {
    selectedPlatform = platformBtn.dataset.platform;
    renderDetail(false);
    return;
  }
  const source = event.target.closest('[data-action]');
  const action = source?.dataset.action;
  if (!action) return;
  if (source.disabled) return;
  if (['add-configuration', 'edit-configuration', 'delete-configuration'].includes(action)) {
    showToast('请前往服务器端进行设置', true);
    return;
  }
  const module = state.modules.find(item => item.id === selectedID);
  switch (action) {
  case 'add-airport': openAirportEditor(); break;
  case 'edit-airport': {
    const airport = state.airports?.subscriptions?.find(item => item.id === source.dataset.airportId);
    if (airport) openAirportEditor(airport);
    break;
  }
  case 'refresh-airport': await refreshAirport(source.dataset.airportId, source); break;
  case 'preview-airport': await previewAirport(source.dataset.airportId); break;
  case 'delete-airport': await deleteAirport(source.dataset.airportId); break;
  case 'add-configuration': openConfigurationEditor(); break;
  case 'edit-configuration': {
    const configuration = state.airports?.configurations?.find(item => item.id === source.dataset.configurationId);
    if (configuration) openConfigurationEditor(configuration);
    break;
  }
  case 'delete-configuration': await deleteConfiguration(source.dataset.configurationId); break;
  case 'write-airports': await writeAirportConfigurations(source); break;
  case 'toggle-all-modules':
    if (source) {
      const platformId = source.dataset.platformId;
      const platform = state.platforms.find(item => item.id === platformId);
      if (!platform) return;
      const allEnabled = state.modules.length > 0 && state.modules.every(m => platform.enabledModules.includes(m.id));
      source.disabled = true;
      try {
        const result = await api(`/api/combined/platforms/${platformId}/modules/enabled`, {
          method: 'POST', json: { enabled: !allEnabled }
        });
        showToast(result.message);
        await loadState(false, true);
      } catch (error) {
        showToast(error.message, true);
      } finally { source.disabled = false; }
    }
    break;
  case 'tab-info': detailTab = 'info'; renderDetail(false); break;
  case 'tab-preview': detailTab = 'preview'; renderDetail(false); break;
  case 'edit-icon': if (module) openIconEditor(module); break;
  case 'edit-combined-icon': {
    const platform = state.platforms?.find(item => item.id === source.dataset.platformId);
    if (platform) openIconEditor({
      id: platform.id,
      name: `Surge Relay 汇总 (${platform.displayName})`,
      iconURL: platform.iconURL,
      customIconURL: platform.customIconURL,
      defaultIconURL: '/summary-icon.png?v=2',
      iconTarget: 'platform'
    });
    break;
  }
  case 'edit': if (module) openEditor(module); break;
  case 'delete': if (module) await deleteModule(module); break;
  case 'copy': await copyText(source.dataset.value, source); break;
  case 'copy-preview': await copyText(previewText, source); break;
  case 'save-preview': if (module) await writePreview(module, false); break;
  case 'restore-preview': if (module) await writePreview(module, true); break;
  case 'preview-search-previous': movePreviewSearch(-1); break;
  case 'preview-search-next': movePreviewSearch(1); break;

  case 'accept-override': if (module) await acceptOverride(module); break;
  case 'apply-arguments': await applyModuleArguments(); break;
  case 'reset-arguments': await resetModuleArguments(); break;
  }
}

async function acceptOverride(module) {
  try {
    const result = await api(`/api/modules/${module.id}/override-conflict`, { method: 'POST' });
    showToast(result.message);
    await loadState(false, true);
  } catch (error) { showToast(error.message, true); }
}

async function handleDetailChange(event) {
  const airportToggle = event.target.closest('[data-airport-toggle]');
  if (airportToggle) {
    try {
      const result = await api(`/api/airports/${airportToggle.dataset.airportToggle}/enabled`, { method: 'POST', json: { enabled: airportToggle.checked } });
      showToast(result.message);
      await loadState(false, true);
    } catch (error) {
      airportToggle.checked = !airportToggle.checked;
      showToast(error.message, true);
    }
    return;
  }
  const configurationToggle = event.target.closest('[data-configuration-toggle]');
  if (configurationToggle) {
    const configuration = state.airports?.configurations?.find(item => item.id === configurationToggle.dataset.configurationToggle);
    if (configuration) configurationToggle.checked = configuration.isEnabled;
    return;
  }
  const platformToggle = event.target.closest('[data-platform-module-toggle]');
  if (platformToggle) {
    const platformId = platformToggle.dataset.platformId;
    const moduleId = platformToggle.dataset.platformModuleToggle;
    platformToggle.disabled = true;
    try {
      const result = await api(`/api/combined/platforms/${platformId}/modules/${moduleId}/enabled`, {
        method: 'POST', json: { enabled: platformToggle.checked }
      });
      showToast(result.message);
      await loadState(false, true);
    } catch (error) {
      platformToggle.checked = state.platforms.find(p => p.id === platformId)?.enabledModules.includes(moduleId) ?? !platformToggle.checked;
      showToast(error.message, true);
    } finally { platformToggle.disabled = false; }
    return;
  }
  const individualExport = event.target.closest('[data-individual-icloud-export]');
  if (individualExport && selectedID !== 'combined') {
    try {
      const result = await api(`/api/modules/${selectedID}/individual-icloud-export`, {
        method: 'POST', json: { enabled: individualExport.checked }
      });
      showToast(result.message);
      await loadState(false, true);
    } catch (error) {
      individualExport.checked = !individualExport.checked;
      showToast(error.message, true);
    }
    return;
  }
  const input = event.target.closest('[data-argument-key]');
  if (!input || selectedID === 'combined') return;
  refreshArgumentActions();
}

function handleDetailInput(event) {
  if (event.target.matches('#preview-search-input')) {
    previewSearchQuery = event.target.value;
    clearTimeout(previewSearchDebounceTimer);
    if (event.isComposing) {
      previewSearchDebounceTimer = null;
      return;
    }
    previewSearchDebounceTimer = setTimeout(() => {
      previewSearchDebounceTimer = null;
      refreshPreviewSearch(true);
    }, 150);
    return;
  }
  if (!event.target.closest('[data-argument-key]')) return;
  refreshArgumentActions();
}

function refreshPreviewSearch(resetSelection = false) {
  const preserveSearchFocus = document.activeElement?.matches?.('#preview-search-input') ?? false;
  const needle = previewSearchQuery.trim();
  previewSearchMatches = [];
  if (needle.length >= 2) {
    const haystack = previewText.toLocaleLowerCase();
    const normalizedNeedle = needle.toLocaleLowerCase();
    let offset = 0;
    while ((offset = haystack.indexOf(normalizedNeedle, offset)) !== -1) {
      previewSearchMatches.push({ start: offset, end: offset + normalizedNeedle.length });
      offset += Math.max(normalizedNeedle.length, 1);
    }
  }
  if (!previewSearchMatches.length) previewSearchIndex = -1;
  else if (resetSelection || previewSearchIndex < 0 || previewSearchIndex >= previewSearchMatches.length) previewSearchIndex = 0;
  updatePreviewSearchUI();
  paintPreviewSearchMatches();
  if (previewSearchIndex >= 0) revealPreviewSearchMatch(preserveSearchFocus);
}

function movePreviewSearch(direction) {
  if (!previewSearchMatches.length) return;
  previewSearchIndex = (previewSearchIndex + direction + previewSearchMatches.length) % previewSearchMatches.length;
  updatePreviewSearchUI();
  paintPreviewSearchMatches();
  revealPreviewSearchMatch();
}

function updatePreviewSearchUI() {
  const count = document.querySelector('#preview-search-count');
  if (count) {
    const query = previewSearchQuery.trim();
    count.textContent = query.length < 2 ? '' : (previewSearchMatches.length ? `${previewSearchIndex + 1} / ${previewSearchMatches.length}` : '无结果');
  }
  document.querySelectorAll('[data-action="preview-search-previous"], [data-action="preview-search-next"]').forEach(button => { button.disabled = !previewSearchMatches.length; });
}

function paintPreviewSearchMatches() {
  const view = document.querySelector('#code-view');
  if (view) {
    // Keep the syntax DOM created at preview load. Replacing the whole tree on
    // every keystroke is visibly slow for large modules.
    unwrapPreviewSearchMatches(view);
    wrapPreviewSearchMatches(view);
  }

  const editor = document.querySelector('#code-editor');
  const layer = document.querySelector('#code-editor-highlight-layer');
  if (!editor || !layer) return;
  if (previewEditorMirrorDirty) rebuildPreviewEditorMirror();
  else unwrapPreviewSearchMatches(layer);
  layer.hidden = false;
  wrapPreviewSearchMatches(layer);
  syncPreviewEditorHighlightScroll();
}

function rebuildPreviewEditorMirror() {
  const layer = document.querySelector('#code-editor-highlight-layer');
  if (!layer) return;
  setTemplateHTML(layer, highlightCode(previewText));
  previewEditorMirrorDirty = false;
}

function unwrapPreviewSearchMatches(root) {
  const parents = new Set();
  root.querySelectorAll('.preview-search-match').forEach(mark => {
    if (mark.parentNode) parents.add(mark.parentNode);
    mark.replaceWith(...mark.childNodes);
  });
  // Rejoin adjacent text nodes so subsequent offset lookups remain cheap even
  // after many searches.
  parents.forEach(parent => parent.normalize());
}

function wrapPreviewSearchMatches(root) {
  if (!previewSearchMatches.length || previewSearchIndex < 0) return;
  const lines = [...root.querySelectorAll('.code-line')];
  const match = previewSearchMatches[previewSearchIndex];
  const line = lines.find(candidate => {
    const start = Number(candidate.dataset.sourceStart);
    const length = Number(candidate.dataset.sourceLength);
    return Number.isFinite(start) && Number.isFinite(length) && match.start >= start && match.end <= start + length;
  });
  if (!line) return;
  const lineStart = Number(line.dataset.sourceStart);
  const startBoundary = textBoundaryAtOffset(line, match.start - lineStart);
  const endBoundary = textBoundaryAtOffset(line, match.end - lineStart);
  if (!startBoundary || !endBoundary) return;
  const range = document.createRange();
  range.setStart(startBoundary.node, startBoundary.offset);
  range.setEnd(endBoundary.node, endBoundary.offset);
  if (range.collapsed) return;
  const mark = document.createElement('mark');
  mark.className = 'preview-search-match current';
  mark.dataset.searchIndex = String(previewSearchIndex);
  mark.append(range.extractContents());
  range.insertNode(mark);
}

function syncPreviewEditorHighlightScroll() {
  const editor = document.querySelector('#code-editor');
  const layer = document.querySelector('#code-editor-highlight-layer');
  if (!editor || !layer) return;
  layer.scrollTop = editor.scrollTop;
  layer.scrollLeft = editor.scrollLeft;
}

function textRangeForOffsets(root, start, end) {
  if (root.matches?.('#code-view, #code-editor-highlight-layer')) {
    const lines = [...root.querySelectorAll('.code-line')];
    for (const line of lines) {
      const lineStart = Number(line.dataset.sourceStart);
      const lineLength = Number(line.dataset.sourceLength);
      if (!Number.isFinite(lineStart) || !Number.isFinite(lineLength)) continue;
      const lineEnd = lineStart + lineLength;
      if (start < lineStart || end > lineEnd) continue;
      const startBoundary = textBoundaryAtOffset(line, start - lineStart);
      const endBoundary = textBoundaryAtOffset(line, end - lineStart);
      if (!startBoundary || !endBoundary) return null;
      const range = document.createRange();
      range.setStart(startBoundary.node, startBoundary.offset);
      range.setEnd(endBoundary.node, endBoundary.offset);
      return range;
    }
    return null;
  }
  const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
  let node;
  let offset = 0;
  let startNode = null;
  let startOffset = 0;
  while ((node = walker.nextNode())) {
    const nextOffset = offset + node.data.length;
    if (!startNode && start >= offset && start <= nextOffset) {
      startNode = node;
      startOffset = start - offset;
    }
    if (startNode && end >= offset && end <= nextOffset) {
      const range = document.createRange();
      range.setStart(startNode, startOffset);
      range.setEnd(node, end - offset);
      return range;
    }
    offset = nextOffset;
  }
  return null;
}

function textBoundaryAtOffset(root, targetOffset) {
  const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
  let node;
  let offset = 0;
  let lastNode = null;
  while ((node = walker.nextNode())) {
    lastNode = node;
    if (targetOffset <= offset + node.data.length) return { node, offset: targetOffset - offset };
    offset += node.data.length;
  }
  return lastNode ? { node: lastNode, offset: lastNode.data.length } : null;
}

function revealPreviewSearchMatch(preserveSearchFocus = false) {
  const match = previewSearchMatches[previewSearchIndex];
  if (!match) return;
  const editor = document.querySelector('#code-editor');
  if (editor) {
    const searchInput = preserveSearchFocus ? document.querySelector('#preview-search-input') : null;
    editor.focus({ preventScroll: true });
    editor.setSelectionRange(match.start, match.end);
    const before = editor.value.slice(0, match.start);
    const line = before.split('\n').length - 1;
    const lineHeight = parseFloat(getComputedStyle(editor).lineHeight) || 19;
    editor.scrollTop = Math.max(0, line * lineHeight - editor.clientHeight * .42);
    if (searchInput) searchInput.focus({ preventScroll: true });
    return;
  }
  const view = document.querySelector('#code-view');
  if (!view) return;
  const currentMark = view.querySelector(`.preview-search-match[data-search-index="${previewSearchIndex}"]`);
  const range = currentMark ? null : textRangeForOffsets(view, match.start, match.end);
  const rect = currentMark?.getBoundingClientRect() ?? range?.getBoundingClientRect();
  const viewRect = view.getBoundingClientRect();
  if (rect) view.scrollTop += rect.top - viewRect.top - view.clientHeight * .42;
}

function selectItem(id, pushHistory = true) {
  if (!state) return;
  if (id === 'airports') {
    // Top-level airport aggregation page.
  } else if (id.startsWith('combined-')) {
    selectedPlatform = id.substring(9);
  } else if (!state.modules.some(module => module.id === id)) {
    id = 'combined-' + selectedPlatform;
  }
  const cameFromList = mobileLayout.matches && !ui.body.classList.contains('has-selection');
  if (cameFromList) listScrollY = mobilePageScrollTop();
  if (moduleArgumentsState?.moduleID !== id) {
    moduleArgumentsState = null;
    moduleArgumentsLoadToken += 1;
  }
  selectedID = id; detailTab = 'info'; ui.body.classList.add('has-selection');
  if (pushHistory) {
    const url = new URL(location.href);
    url.searchParams.set('module', id);
    const relayIndex = Number(history.state?.relayIndex ?? 0) + 1;
    lastHistoryIndex = relayIndex;
    history.pushState({ surgeRelay: true, view: 'detail', module: id, cameFromList, relayIndex, relayMaxIndex: relayIndex }, '', url);
  }
  renderSidebar(); renderDetail(false);
  updateDesktopNavigationButtons();
  if (mobileLayout.matches) resetMobileDetailScroll();
}

function initializeHistoryState() {
  const module = new URL(location.href).searchParams.get('module');
  if (history.state?.surgeRelay) return;
  if (module) {
    const detailURL = new URL(location.href);
    const listURL = new URL(location.href);
    listURL.searchParams.delete('module');
    history.replaceState({ surgeRelay: true, view: 'list', module: null, relayIndex: 0, relayMaxIndex: 1 }, '', listURL);
    history.pushState({ surgeRelay: true, view: 'detail', module, cameFromList: true, relayIndex: 1, relayMaxIndex: 1 }, '', detailURL);
  } else {
    history.replaceState({ surgeRelay: true, view: 'list', module: null, relayIndex: 0, relayMaxIndex: 0 }, '', location.href);
  }
  updateDesktopNavigationButtons();
}

function showModuleList(replaceHistory = false) {
  selectedID = null;
  detailTab = 'info';
  ui.body.classList.remove('has-selection', 'preview-mode');
  const url = new URL(location.href);
  url.searchParams.delete('module');
  if (replaceHistory) history.replaceState({ surgeRelay: true, view: 'list', module: null, relayIndex: 0, relayMaxIndex: 0 }, '', url);
  renderSidebar();
  renderDetail(false);
  updateDesktopNavigationButtons();
  if (mobileLayout.matches) requestAnimationFrame(() => restoreMobileListScroll(listScrollY));
}

function navigateBackToList() {
  if (!mobileLayout.matches) return;
  if (history.state?.surgeRelay && history.state?.cameFromList) history.back();
  else showModuleList(true);
}

function handleHistoryNavigation() {
  withoutHistoryTransition(applyHistoryLocation);
}

function applyHistoryLocation() {
  const module = new URL(location.href).searchParams.get('module');
  if (!module) {
    showModuleList(false);
    updateDesktopNavigationButtons();
    return;
  }
  selectItem(module || 'combined', false);
  updateDesktopNavigationButtons();
}

function withoutHistoryTransition(update) {
  ui.body.classList.add('history-navigation');
  update();
  // Force Safari to commit the final list/detail visibility before it captures
  // the browser-level back animation. Otherwise both panes can be caught in
  // the middle of their opacity/transform transitions.
  void ui.body.offsetHeight;
  requestAnimationFrame(() => requestAnimationFrame(() => {
    ui.body.classList.remove('history-navigation');
  }));
  setTimeout(() => ui.body.classList.remove('history-navigation'), 180);
}

function handlePageShow(event) {
  if (!event.persisted) return;
  withoutHistoryTransition(applyHistoryLocation);
  // Safari's back-forward cache restores the DOM and JavaScript heap but the
  // event stream may have closed while the page was away. Reconcile a complete
  // snapshot and render the current URL instead of leaving cached empty panes.
  loadState(!state, true).then(loaded => {
    if (loaded) withoutHistoryTransition(applyHistoryLocation);
  });
  startStateEvents();
}

function handlePageHide(event) {
  if (!event.persisted) return;
  stateEvents?.close();
  stateEvents = null;
  if (statePollTimer) {
    clearInterval(statePollTimer);
    statePollTimer = null;
  }
  clearTimeout(stateRecoveryTimer);
  stateRecoveryTimer = null;
}

function cleanSearchQuery(query) {
  if (!query) return '';
  let cleaned = query;
  // Remove parentheses and content: (...) and （...）
  cleaned = cleaned.replace(/\([^)]*\)/g, '');
  cleaned = cleaned.replace(/（[^）]*）/g, '');
  cleaned = cleaned.replace(/去广告/g, '');
  cleaned = cleaned.replace(/净化/g, '');
  return cleaned.trim();
}

let currentIconEditingModule = null;
let iconSearchSequence = 0;
let pendingIconURL = null;
let hasPendingIconSelection = false;

function updateIconEditorPreview(url) {
  const preview = document.getElementById('icon-editor-preview');
  if (!preview) return;
  setTemplateHTML(preview, url ? `<img src="${escapeAttribute(url)}" alt="">` : '');
}

function openIconEditor(module) {
  currentIconEditingModule = module;
  ++iconSearchSequence;
  
  const customInput = document.getElementById('custom-icon-url-input');
  const searchInput = document.getElementById('icon-search-input');
  const resultsContainer = document.getElementById('icon-search-results');
  const resetContainer = document.getElementById('reset-icon-container');
  const regionSelect = document.getElementById('icon-search-region-select');
  
  pendingIconURL = module.customIconURL || null;
  hasPendingIconSelection = false;
  customInput.value = module.customIconURL || '';
  resetContainer.hidden = !module.customIconURL;
  searchInput.value = cleanSearchQuery(module.name);
  if (regionSelect) {
    regionSelect.value = state.settings?.iconSearchRegion || 'cn';
  }
  updateIconEditorPreview(module.iconURL || module.customIconURL || '');
  setTemplateHTML(resultsContainer, '<div class="icon-search-empty">请输入关键字进行搜索</div>');
  
  openDialog(ui.iconDialog);
  requestAnimationFrame(() => performIconSearch());
}

async function performIconSearch() {
  const sequence = ++iconSearchSequence;
  const searchInput = document.getElementById('icon-search-input');
  const resultsContainer = document.getElementById('icon-search-results');
  const regionSelect = document.getElementById('icon-search-region-select');
  
  const rawQuery = searchInput.value;
  const query = cleanSearchQuery(rawQuery);
  searchInput.value = query;
  
  const region = regionSelect ? regionSelect.value : 'cn';
  
  if (!query) {
    setTemplateHTML(resultsContainer, '<div class="icon-search-empty">请输入关键字进行搜索</div>');
    return;
  }
  
  setTemplateHTML(resultsContainer, '<div class="icon-search-empty icon-search-loading"><span class="loading-spinner"></span><span>正在搜索…</span></div>');
  
  try {
    const results = await api(`/api/appstore/search?q=${encodeURIComponent(query)}&region=${encodeURIComponent(region)}`);
    if (sequence !== iconSearchSequence || !ui.iconDialog.open) return;
    if (!results || results.length === 0) {
      setTemplateHTML(resultsContainer, '<div class="icon-search-empty">未找到相关图标</div>');
      return;
    }
    
    setTemplateHTML(resultsContainer, results.map(result => `
      <button class="icon-search-item${result.url === pendingIconURL ? ' selected' : ''}" data-url="${escapeAttribute(result.url)}" type="button" title="${escapeAttribute(result.name || '')}" aria-label="${escapeAttribute(result.name || '选择图标')}" aria-pressed="${result.url === pendingIconURL ? 'true' : 'false'}">
        <img src="${escapeAttribute(result.url)}" alt="" loading="lazy">
      </button>
    `).join(''));
    
    resultsContainer.querySelectorAll('.icon-search-item').forEach(item => {
      item.addEventListener('click', () => {
        pendingIconURL = item.dataset.url;
        hasPendingIconSelection = true;
        document.getElementById('custom-icon-url-input').value = '';
        document.getElementById('reset-icon-container').hidden = false;
        resultsContainer.querySelectorAll('.icon-search-item').forEach(candidate => {
          const selected = candidate === item;
          candidate.classList.toggle('selected', selected);
          candidate.setAttribute('aria-pressed', selected ? 'true' : 'false');
        });
        updateIconEditorPreview(pendingIconURL);
      });
    });
  } catch (error) {
    if (sequence !== iconSearchSequence || !ui.iconDialog.open) return;
    setTemplateHTML(resultsContainer, `<div class="icon-search-empty icon-search-error">搜索失败：${escapeHTML(error.message)}</div>`);
  }
}

async function applyCustomIcon(url) {
  if (!currentIconEditingModule) return;
  const targetPath = currentIconEditingModule.iconTarget === 'platform'
    ? `/api/combined/platforms/${currentIconEditingModule.id}/custom-icon`
    : `/api/modules/${currentIconEditingModule.id}/custom-icon`;
  try {
    const result = await api(targetPath, {
      method: 'PUT',
      json: { url }
    });
    showToast(result.message);
    closeDialog(ui.iconDialog);
    await loadState(false, false);
  } catch (error) {
    showToast(error.message, true);
  }
}

async function commitIconDraft() {
  if (!currentIconEditingModule) return;
  if (!hasPendingIconSelection) {
    closeDialog(ui.iconDialog);
    return;
  }
  try {
    const targetPath = currentIconEditingModule.iconTarget === 'platform'
      ? `/api/combined/platforms/${currentIconEditingModule.id}/custom-icon`
      : `/api/modules/${currentIconEditingModule.id}/custom-icon`;
    const result = pendingIconURL
      ? await api(targetPath, { method: 'PUT', json: { url: pendingIconURL } })
      : await api(targetPath, { method: 'DELETE' });
    showToast(result.message);
    closeDialog(ui.iconDialog);
    await loadState(false, false);
  } catch (error) {
    showToast(error.message, true);
  }
}

async function resetCustomIcon() {
  if (!currentIconEditingModule) return;
  pendingIconURL = null;
  hasPendingIconSelection = true;
  document.getElementById('custom-icon-url-input').value = '';
  document.getElementById('reset-icon-container').hidden = true;
  const resultsContainer = document.getElementById('icon-search-results');
  resultsContainer.querySelectorAll('.icon-search-item').forEach(item => item.classList.remove('selected'));
  updateIconEditorPreview(currentIconEditingModule.defaultIconURL || '');
}

function openEditor(module = null) {
  clearTimeout(nameLookupTimer);
  nameLookupSequence += 1;
  editingID = module?.id || null;
  ui.moduleDialogMessage.hidden = true;
  ui.moduleDialogMessage.textContent = '';
  ui.dialogTitle.textContent = module ? '编辑模块' : '添加模块';
  ui.saveModule.textContent = module ? '保存' : '添加';
  const form = ui.moduleForm.elements;
  form.name.value = module?.name || '';
  autoFilledName = module?.name || '';
  manualNameEdited = Boolean(module);
  form.sourceURL.value = module?.sourceURL || '';
  form.sourceFormat.value = module?.sourceFormat || 'automatic';
  form.refreshIntervalMinutes.value = module?.refreshIntervalMinutes ?? -1;
  form.isEnabled.checked = module?.isEnabled ?? true;
  populateScriptHubOptions(module?.scriptHubOptions || scriptHubDefaults);
  setAdvancedExpanded(Boolean(module?.advancedSummary || hasAdvancedValues(module?.scriptHubOptions)));
  updateNativeModuleState();
  openDialog(ui.moduleDialog);
  const formContent = ui.moduleDialog.querySelector('.form-content');
  if (formContent) formContent.scrollTop = 0;
  setTimeout(() => (module ? form.name : form.sourceURL).focus(), 180);
}

async function saveModule(event) {
  event.preventDefault();
  const form = ui.moduleForm.elements;
  const payload = { name: form.name.value.trim(), sourceURL: form.sourceURL.value.trim(), sourceFormat: form.sourceFormat.value, refreshIntervalMinutes: Number(form.refreshIntervalMinutes.value), isEnabled: form.isEnabled.checked, scriptHubOptions: collectScriptHubOptions() };
  ui.saveModule.disabled = true;
  try {
    const path = editingID ? `/api/modules/${editingID}` : '/api/modules';
    const result = await api(path, { method: editingID ? 'PUT' : 'POST', json: payload });
    await closeDialog(ui.moduleDialog);
    showToast(result.message);
    await loadState(false, true);
  } catch (error) {
    ui.moduleDialogMessage.textContent = error.message;
    ui.moduleDialogMessage.hidden = false;
  }
  finally { ui.saveModule.disabled = false; }
}

function openAirportEditor(airport = null) {
  editingAirportID = airport?.id || null;
  ui.airportDialogTitle.textContent = airport ? '编辑机场' : '添加机场';
  ui.saveAirport.textContent = airport ? '保存' : '添加';
  ui.airportDialogMessage.hidden = true;
  const form = ui.airportForm.elements;
  form.name.value = airport?.name || '';
  form.sourceURL.value = airport?.sourceURL || '';
  form.policyRegexFilter.value = airport?.policyRegexFilter || '';
  form.nodeNameTemplate.value = airport?.nodeNameTemplate || '';
  const processing = airport?.nodeProcessing || {};
  form.filtersMetadataNodes.checked = processing.filtersMetadataNodes ?? true;
  setAirportKeywords('includeKeywords', processing.includeKeywords || []);
  setAirportKeywords('excludeKeywords', processing.excludeKeywords || []);
  form.nodeSortOrder.value = processing.sortOrder || 'original';
  setAirportKeywords('sortPriorityKeywords', processing.sortPriorityKeywords || []);
  form.udpRelay.value = processing.udpRelay || 'inherit';
  form.tcpFastOpen.value = processing.tcpFastOpen || 'inherit';
  form.skipCertificateVerification.value = processing.skipCertificateVerification || 'inherit';
  form.optimizeNodeNames.checked = airport?.nodeNameOptimization?.isEnabled ?? true;
  form.removeNodeNameEmoji.checked = airport?.nodeNameOptimization?.removesEmoji ?? true;
  form.smartNodeNameCleanup.checked = airport?.nodeNameOptimization?.smartCleanup ?? false;
  setAirportKeywords('nodeNameRemovalTerms', airport?.nodeNameOptimization?.removalTerms ?? 'IEPL, IPEL, 专线');
  form.iconURL.value = airport?.iconURL || '';
  form.isEnabled.checked = airport?.isEnabled ?? true;
  syncAirportNameOptimizationControls();
  syncAirportProcessingControls();
  openDialog(ui.airportDialog);
  setTimeout(() => (airport ? form.name : form.sourceURL).focus(), 180);
}

function syncAirportNameOptimizationControls() {
  const form = ui.airportForm?.elements;
  if (!form) return;
  const disabled = !form.optimizeNodeNames.checked;
  form.removeNodeNameEmoji.disabled = disabled;
  form.smartNodeNameCleanup.disabled = disabled;
  form.nodeNameRemovalTerms.disabled = disabled;
  ui.airportForm.querySelectorAll('[data-airport-optimization-dependent]').forEach(element => {
    element.hidden = disabled;
  });
  const footer = form.optimizeNodeNames.closest('.editor-section')?.querySelector('.section-footer');
  if (footer) footer.hidden = disabled;
  updateAirportNameExample();
}

function syncAirportProcessingControls() {
  const form = ui.airportForm?.elements;
  if (!form) return;
  const editor = ui.airportForm.querySelector('[data-keyword-editor="sortPriorityKeywords"]');
  if (editor) editor.hidden = form.nodeSortOrder.value !== 'keywordPriority';
}

function splitAirportKeywords(value) {
  const seen = new Set();
  return String(value || '').split(/[,，\n]/).map(item => item.trim()).filter(item => {
    const key = item.toLocaleLowerCase();
    if (!key || seen.has(key)) return false;
    seen.add(key);
    return true;
  });
}

function setAirportKeywords(name, keywords) {
  const editor = ui.airportForm?.querySelector(`[data-keyword-editor="${name}"]`);
  if (!editor) return;
  const values = splitAirportKeywords(Array.isArray(keywords) ? keywords.join(',') : keywords);
  editor.querySelector(`input[name="${name}"]`).value = values.join(', ');
  const input = editor.querySelector('[data-keyword-input]');
  if (input) input.value = '';
  renderAirportKeywordEditor(editor);
}

function renderAirportKeywordEditor(editor) {
  const name = editor.dataset.keywordEditor;
  const values = editorKeywords(editor);
  const chips = editor.querySelector('[data-keyword-chips]');
  chips.hidden = values.length === 0;
  chips.innerHTML = values.map((value, index) => `
    <span class="keyword-chip"><span>${escapeHTML(value)}</span><button type="button" data-keyword-remove="${index}" aria-label="移除关键词 ${escapeHTML(value)}">×</button></span>
  `).join('');
  const input = editor.querySelector('[data-keyword-input]');
  editor.querySelector('[data-keyword-add]').disabled = !input.value.trim();
}

function addAirportKeyword(editor) {
  const name = editor.dataset.keywordEditor;
  const hiddenInput = editor.querySelector(`input[name="${name}"]`);
  const input = editor.querySelector('[data-keyword-input]');
  const value = input.value.trim();
  if (!value) return;
  const values = editorKeywords(editor);
  const additions = editor.dataset.separator ? value.split(editor.dataset.separator).map(item => item.trim()).filter(Boolean) : splitAirportKeywords(value);
  for (const item of additions) if (!values.some(existing => editor.dataset.separator === '+' ? existing === item : existing.toLocaleLowerCase() === item.toLocaleLowerCase())) values.push(item);
  hiddenInput.value = values.join(editor.dataset.separator || ', ');
  hiddenInput.dispatchEvent(new Event('input', { bubbles: true }));
  input.value = '';
  renderAirportKeywordEditor(editor);
  input.focus();
}

function handleAirportKeywordInput(event) {
  const editor = event.target.closest('[data-keyword-editor]');
  if (editor && event.target.matches('[data-keyword-input]')) renderAirportKeywordEditor(editor);
}

function handleAirportKeywordClick(event) {
  const editor = event.target.closest('[data-keyword-editor]');
  if (!editor) return;
  if (event.target.closest('[data-keyword-add]')) {
    addAirportKeyword(editor);
    return;
  }
  const removeButton = event.target.closest('[data-keyword-remove]');
  if (!removeButton) return;
  const name = editor.dataset.keywordEditor;
  const hiddenInput = editor.querySelector(`input[name="${name}"]`);
  const values = editorKeywords(editor);
  values.splice(Number(removeButton.dataset.keywordRemove), 1);
  hiddenInput.value = values.join(editor.dataset.separator || ', ');
  hiddenInput.dispatchEvent(new Event('input', { bubbles: true }));
  renderAirportKeywordEditor(editor);
}

function handleAirportKeywordKeyDown(event) {
  if (event.key !== 'Enter' || !event.target.matches('[data-keyword-input]')) return;
  event.preventDefault();
  addAirportKeyword(event.target.closest('[data-keyword-editor]'));
}

// Keep aliases and trailing metadata rules aligned with AirportSubscriptionParser.
const nodeRegionAliases = {
  "AC": ["阿森松岛", "阿森松島", "Ascension Island", "AC"],
  "AD": ["安道尔", "安道爾", "Andorra", "AD"],
  "AE": ["阿拉伯联合酋长国", "阿拉伯聯合大公國", "阿拉伯聯合酋長國", "United Arab Emirates", "AE", "阿联酋", "阿聯酋"],
  "AF": ["阿富汗", "Afghanistan", "AF"],
  "AG": ["安提瓜和巴布达", "安地卡及巴布達", "安提瓜和巴布達", "Antigua & Barbuda", "AG"],
  "AI": ["安圭拉", "安奎拉", "Anguilla", "AI"],
  "AL": ["阿尔巴尼亚", "阿爾巴尼亞", "Albania", "AL"],
  "AM": ["亚美尼亚", "亞美尼亞", "Armenia", "AM"],
  "AO": ["安哥拉", "Angola", "AO"],
  "AQ": ["南极洲", "南極洲", "Antarctica", "AQ"],
  "AR": ["阿根廷", "Argentina", "AR"],
  "AS": ["美属萨摩亚", "美屬薩摩亞", "American Samoa", "AS"],
  "AT": ["奥地利", "奧地利", "Austria", "AT"],
  "AU": ["澳大利亚", "澳大利亞", "澳洲", "Australia", "AU"],
  "AW": ["阿鲁巴", "荷屬阿魯巴", "阿魯巴", "Aruba", "AW"],
  "AX": ["奥兰群岛", "奧蘭群島", "Åland Islands", "AX"],
  "AZ": ["阿塞拜疆", "亞塞拜然", "亞塞拜疆", "Azerbaijan", "AZ"],
  "BA": ["波斯尼亚和黑塞哥维那", "波士尼亞與赫塞哥維納", "波斯尼亞和黑塞哥維那", "Bosnia & Herzegovina", "BA", "波黑", "波黑共和国", "波黑共和國"],
  "BB": ["巴巴多斯", "巴貝多", "Barbados", "BB"],
  "BD": ["孟加拉国", "孟加拉", "Bangladesh", "BD", "孟加拉國"],
  "BE": ["比利时", "比利時", "Belgium", "BE"],
  "BF": ["布基纳法索", "布吉納法索", "布基納法索", "Burkina Faso", "BF"],
  "BG": ["保加利亚", "保加利亞", "Bulgaria", "BG"],
  "BH": ["巴林", "Bahrain", "BH"],
  "BI": ["布隆迪", "蒲隆地", "Burundi", "BI"],
  "BJ": ["贝宁", "貝南", "貝寧", "Benin", "BJ"],
  "BL": ["圣巴泰勒米", "聖巴瑟米", "聖巴泰勒米", "St. Barthélemy", "BL"],
  "BM": ["百慕大", "百慕達", "Bermuda", "BM"],
  "BN": ["文莱", "汶萊", "Brunei", "BN"],
  "BO": ["玻利维亚", "玻利維亞", "Bolivia", "BO"],
  "BQ": ["荷属加勒比区", "荷蘭加勒比區", "Caribbean Netherlands", "BQ"],
  "BR": ["巴西", "Brazil", "BR"],
  "BS": ["巴哈马", "巴哈馬", "Bahamas", "BS"],
  "BT": ["不丹", "Bhutan", "BT"],
  "BV": ["布韦岛", "布威島", "鮑威特島", "Bouvet Island", "BV"],
  "BW": ["博茨瓦纳", "波札那", "博茨瓦納", "Botswana", "BW"],
  "BY": ["白俄罗斯", "白俄羅斯", "Belarus", "BY"],
  "BZ": ["伯利兹", "貝里斯", "伯利茲", "Belize", "BZ"],
  "CA": ["加拿大", "Canada", "CA"],
  "CC": ["科科斯（基林）群岛", "科克斯（基靈）群島", "科科斯（基林）群島", "Cocos (Keeling) Islands", "CC"],
  "CD": ["刚果（金）", "剛果（金夏沙）", "Congo - Kinshasa", "CD"],
  "CF": ["中非共和国", "中非共和國", "Central African Republic", "CF"],
  "CG": ["刚果（布）", "剛果（布拉薩）", "Congo - Brazzaville", "CG"],
  "CH": ["瑞士", "Switzerland", "CH"],
  "CI": ["科特迪瓦", "象牙海岸", "Côte d’Ivoire", "CI"],
  "CK": ["库克群岛", "庫克群島", "Cook Islands", "CK"],
  "CL": ["智利", "Chile", "CL"],
  "CM": ["喀麦隆", "喀麥隆", "Cameroon", "CM"],
  "CN": ["中国大陆", "中國大陸", "China mainland", "CN"],
  "CO": ["哥伦比亚", "哥倫比亞", "Colombia", "CO"],
  "CP": ["克利珀顿岛", "克里派頓島", "克里珀頓島", "Clipperton Island", "CP"],
  "CQ": ["萨克岛", "薩克島", "Sark", "CQ"],
  "CR": ["哥斯达黎加", "哥斯大黎加", "哥斯達黎加", "Costa Rica", "CR"],
  "CU": ["古巴", "Cuba", "CU"],
  "CV": ["佛得角", "維德角", "Cape Verde", "CV"],
  "CW": ["库拉索", "庫拉索", "Curaçao", "CW"],
  "CX": ["圣诞岛", "聖誕島", "Christmas Island", "CX"],
  "CY": ["塞浦路斯", "Cyprus", "CY", "賽普勒斯"],
  "CZ": ["捷克", "Czechia", "Czech Republic", "CZ"],
  "DE": ["德国", "德國", "Germany", "DE"],
  "DG": ["迪戈加西亚岛", "迪亞哥加西亞島", "Diego Garcia", "DG"],
  "DJ": ["吉布提", "吉布地", "Djibouti", "DJ"],
  "DK": ["丹麦", "丹麥", "Denmark", "DK"],
  "DM": ["多米尼克", "Dominica", "DM"],
  "DO": ["多米尼加共和国", "多明尼加共和國", "多米尼加共和國", "Dominican Republic", "DO", "多米尼加"],
  "DZ": ["阿尔及利亚", "阿爾及利亞", "Algeria", "DZ"],
  "EA": ["休达及梅利利亚", "休達與梅利利亞", "Ceuta & Melilla", "EA"],
  "EC": ["厄瓜多尔", "厄瓜多", "厄瓜多爾", "Ecuador", "EC"],
  "EE": ["爱沙尼亚", "愛沙尼亞", "Estonia", "EE"],
  "EG": ["埃及", "Egypt", "EG"],
  "EH": ["西撒哈拉", "Western Sahara", "EH"],
  "ER": ["厄立特里亚", "厄利垂亞", "厄立特里亞", "Eritrea", "ER"],
  "ES": ["西班牙", "Spain", "ES"],
  "ET": ["埃塞俄比亚", "衣索比亞", "埃塞俄比亞", "Ethiopia", "ET"],
  "EU": ["欧盟", "歐盟", "European Union", "EU"],
  "EZ": ["欧元区", "歐元區", "Eurozone", "EZ"],
  "FI": ["芬兰", "芬蘭", "Finland", "FI"],
  "FJ": ["斐济", "斐濟", "Fiji", "FJ"],
  "FK": ["福克兰群岛", "福克蘭群島", "Falkland Islands", "FK"],
  "FM": ["密克罗尼西亚", "密克羅尼西亞", "Micronesia", "FM"],
  "FO": ["法罗群岛", "法羅群島", "Faroe Islands", "FO"],
  "FR": ["法国", "法國", "France", "FR"],
  "GA": ["加蓬", "加彭", "Gabon", "GA"],
  "GB": ["英国", "英國", "United Kingdom", "UK", "GB"],
  "GD": ["格林纳达", "格瑞那達", "格林納達", "Grenada", "GD"],
  "GE": ["格鲁吉亚", "格魯吉亞", "Georgia", "GE", "喬治亞"],
  "GF": ["法属圭亚那", "法屬圭亞那", "French Guiana", "GF"],
  "GG": ["根西岛", "根息", "Guernsey", "GG"],
  "GH": ["加纳", "迦納", "加納", "Ghana", "GH"],
  "GI": ["直布罗陀", "直布羅陀", "Gibraltar", "GI"],
  "GL": ["格陵兰", "格陵蘭", "Greenland", "GL"],
  "GM": ["冈比亚", "甘比亞", "岡比亞", "Gambia", "GM"],
  "GN": ["几内亚", "幾內亞", "Guinea", "GN"],
  "GP": ["瓜德罗普", "瓜地洛普", "Guadeloupe", "GP"],
  "GQ": ["赤道几内亚", "赤道幾內亞", "Equatorial Guinea", "GQ"],
  "GR": ["希腊", "希臘", "Greece", "GR"],
  "GS": ["南乔治亚和南桑威奇群岛", "南喬治亞與南三明治群島", "南佐治亞島與南桑威奇群島", "So. Georgia & So. Sandwich Isl.", "GS"],
  "GT": ["危地马拉", "瓜地馬拉", "危地馬拉", "Guatemala", "GT"],
  "GU": ["关岛", "關島", "Guam", "GU"],
  "GW": ["几内亚比绍", "幾內亞比索", "幾內亞比紹", "Guinea-Bissau", "GW"],
  "GY": ["圭亚那", "蓋亞那", "圭亞那", "Guyana", "GY"],
  "HK": ["香港", "Hong Kong", "HK"],
  "HM": ["赫德岛和麦克唐纳群岛", "赫德島及麥唐納群島", "Heard & McDonald Islands", "HM"],
  "HN": ["洪都拉斯", "宏都拉斯", "Honduras", "HN"],
  "HR": ["克罗地亚", "克羅埃西亞", "克羅地亞", "Croatia", "HR"],
  "HT": ["海地", "Haiti", "HT"],
  "HU": ["匈牙利", "Hungary", "HU"],
  "IC": ["加纳利群岛", "加那利群島", "Canary Islands", "IC"],
  "ID": ["印尼", "印度尼西亚", "印度尼西亞", "Indonesia", "ID"],
  "IE": ["爱尔兰", "愛爾蘭", "Ireland", "IE"],
  "IL": ["以色列", "Israel", "IL"],
  "IM": ["马恩岛", "曼島", "馬恩島", "Isle of Man", "IM"],
  "IN": ["印度", "India", "IN"],
  "IO": ["查戈斯群岛", "查戈斯群島", "Chagos Archipelago", "IO"],
  "IQ": ["伊拉克", "Iraq", "IQ"],
  "IR": ["伊朗", "Iran", "IR"],
  "IS": ["冰岛", "冰島", "Iceland", "IS"],
  "IT": ["意大利", "義大利", "Italy", "IT"],
  "JE": ["泽西岛", "澤西島", "Jersey", "JE"],
  "JM": ["牙买加", "牙買加", "Jamaica", "JM"],
  "JO": ["约旦", "約旦", "Jordan", "JO"],
  "JP": ["日本", "Japan", "JP"],
  "KE": ["肯尼亚", "肯亞", "肯尼亞", "Kenya", "KE"],
  "KG": ["吉尔吉斯斯坦", "吉爾吉斯", "Kyrgyzstan", "KG"],
  "KH": ["柬埔寨", "Cambodia", "KH"],
  "KI": ["基里巴斯", "吉里巴斯", "Kiribati", "KI"],
  "KM": ["科摩罗", "葛摩", "科摩羅", "Comoros", "KM"],
  "KN": ["圣基茨和尼维斯", "聖克里斯多福及尼維斯", "聖基茨和尼維斯", "St. Kitts & Nevis", "KN"],
  "KP": ["朝鲜", "北韓", "North Korea", "KP"],
  "KR": ["韩国", "韓國", "Korea", "KR", "南韓", "South Korea"],
  "KW": ["科威特", "Kuwait", "KW"],
  "KY": ["开曼群岛", "開曼群島", "Cayman Islands", "KY"],
  "KZ": ["哈萨克斯坦", "哈薩克", "Kazakhstan", "KZ"],
  "LA": ["老挝", "寮國", "老撾", "Laos", "LA"],
  "LB": ["黎巴嫩", "Lebanon", "LB"],
  "LC": ["圣卢西亚", "聖露西亞", "聖盧西亞", "St. Lucia", "LC"],
  "LI": ["列支敦士登", "列支敦斯登", "Liechtenstein", "LI"],
  "LK": ["斯里兰卡", "斯里蘭卡", "Sri Lanka", "LK"],
  "LR": ["利比里亚", "賴比瑞亞", "利比里亞", "Liberia", "LR"],
  "LS": ["莱索托", "賴索托", "萊索托", "Lesotho", "LS"],
  "LT": ["立陶宛", "Lithuania", "LT"],
  "LU": ["卢森堡", "盧森堡", "Luxembourg", "LU"],
  "LV": ["拉脱维亚", "拉脫維亞", "Latvia", "LV"],
  "LY": ["利比亚", "利比亞", "Libya", "LY"],
  "MA": ["摩洛哥", "Morocco", "MA"],
  "MC": ["摩纳哥", "摩納哥", "Monaco", "MC"],
  "MD": ["摩尔多瓦", "摩爾多瓦", "Moldova", "MD"],
  "ME": ["黑山", "蒙特內哥羅", "Montenegro", "ME"],
  "MF": ["法属圣马丁", "法屬聖馬丁", "St. Martin", "MF"],
  "MG": ["马达加斯加", "馬達加斯加", "Madagascar", "MG"],
  "MH": ["马绍尔群岛", "馬紹爾群島", "Marshall Islands", "MH"],
  "MK": ["北马其顿", "北馬其頓", "North Macedonia", "MK"],
  "ML": ["马里", "馬利", "馬里", "Mali", "ML"],
  "MM": ["缅甸", "緬甸", "Myanmar (Burma)", "MM"],
  "MN": ["蒙古", "Mongolia", "MN"],
  "MO": ["澳门", "澳門", "Macau", "Macao", "MO"],
  "MP": ["北马里亚纳群岛", "北馬利安納群島", "Northern Mariana Islands", "MP"],
  "MQ": ["马提尼克", "馬丁尼克", "Martinique", "MQ"],
  "MR": ["毛里塔尼亚", "茅利塔尼亞", "毛里塔尼亞", "Mauritania", "MR"],
  "MS": ["蒙特塞拉特", "蒙哲臘", "Montserrat", "MS"],
  "MT": ["马耳他", "馬爾他", "馬耳他", "Malta", "MT"],
  "MU": ["毛里求斯", "模里西斯", "毛里裘斯", "Mauritius", "MU"],
  "MV": ["马尔代夫", "馬爾地夫", "馬爾代夫", "Maldives", "MV"],
  "MW": ["马拉维", "馬拉威", "馬拉維", "Malawi", "MW"],
  "MX": ["墨西哥", "Mexico", "MX"],
  "MY": ["马来西亚", "馬來西亞", "Malaysia", "MY"],
  "MZ": ["莫桑比克", "莫三比克", "Mozambique", "MZ"],
  "NA": ["纳米比亚", "納米比亞", "Namibia", "NA"],
  "NC": ["新喀里多尼亚", "新喀里多尼亞", "New Caledonia", "NC"],
  "NE": ["尼日尔", "尼日", "尼日爾", "Niger", "NE"],
  "NF": ["诺福克岛", "諾福克島", "Norfolk Island", "NF"],
  "NG": ["尼日利亚", "奈及利亞", "尼日利亞", "Nigeria", "NG"],
  "NI": ["尼加拉瓜", "Nicaragua", "NI"],
  "NL": ["荷兰", "荷蘭", "Netherlands", "NL"],
  "NO": ["挪威", "Norway", "NO"],
  "NP": ["尼泊尔", "尼泊爾", "Nepal", "NP"],
  "NR": ["瑙鲁", "諾魯", "瑙魯", "Nauru", "NR"],
  "NU": ["纽埃", "紐埃島", "Niue", "NU"],
  "NZ": ["新西兰", "紐西蘭", "New Zealand", "NZ"],
  "OM": ["阿曼", "Oman", "OM"],
  "PA": ["巴拿马", "巴拿馬", "Panama", "PA"],
  "PE": ["秘鲁", "秘魯", "Peru", "PE"],
  "PF": ["法属波利尼西亚", "法屬玻里尼西亞", "法屬波利尼西亞", "French Polynesia", "PF"],
  "PG": ["巴布亚新几内亚", "巴布亞紐幾內亞", "巴布亞新畿內亞", "Papua New Guinea", "PG"],
  "PH": ["菲律宾", "菲律賓", "Philippines", "PH"],
  "PK": ["巴基斯坦", "Pakistan", "PK"],
  "PL": ["波兰", "波蘭", "Poland", "PL"],
  "PM": ["圣皮埃尔和密克隆群岛", "聖皮埃與密克隆群島", "St. Pierre & Miquelon", "PM"],
  "PN": ["皮特凯恩群岛", "皮特肯群島", "皮特凱恩島", "Pitcairn Islands", "PN"],
  "PR": ["波多黎各", "Puerto Rico", "PR"],
  "PS": ["巴勒斯坦领土", "巴勒斯坦自治區", "巴勒斯坦領土", "Palestinian Territories", "PS", "巴勒斯坦"],
  "PT": ["葡萄牙", "Portugal", "PT"],
  "PW": ["帕劳", "帛琉", "Palau", "PW"],
  "PY": ["巴拉圭", "Paraguay", "PY"],
  "QA": ["卡塔尔", "卡達", "卡塔爾", "Qatar", "QA"],
  "QO": ["大洋洲边远群岛", "大洋洲邊疆群島", "Outlying Oceania", "QO"],
  "RE": ["留尼汪", "留尼旺", "Réunion", "RE"],
  "RO": ["罗马尼亚", "羅馬尼亞", "Romania", "RO"],
  "RS": ["塞尔维亚", "塞爾維亞", "Serbia", "RS"],
  "RU": ["俄罗斯", "俄羅斯", "Russia", "RU"],
  "RW": ["卢旺达", "盧安達", "盧旺達", "Rwanda", "RW"],
  "SA": ["沙特阿拉伯", "沙烏地阿拉伯", "沙地阿拉伯", "Saudi Arabia", "SA"],
  "SB": ["所罗门群岛", "索羅門群島", "所羅門群島", "Solomon Islands", "SB"],
  "SC": ["塞舌尔", "塞席爾", "塞舌爾", "Seychelles", "SC"],
  "SD": ["苏丹", "蘇丹", "Sudan", "SD"],
  "SE": ["瑞典", "Sweden", "SE"],
  "SG": ["新加坡", "狮城", "獅城", "Singapore", "SG"],
  "SH": ["圣赫勒拿", "聖赫勒拿島", "St. Helena", "SH"],
  "SI": ["斯洛文尼亚", "斯洛維尼亞", "斯洛文尼亞", "Slovenia", "SI"],
  "SJ": ["斯瓦尔巴和扬马延", "挪威屬斯瓦巴及尖棉", "斯瓦爾巴特群島及揚馬延島", "Svalbard & Jan Mayen", "SJ"],
  "SK": ["斯洛伐克", "Slovakia", "SK"],
  "SL": ["塞拉利昂", "獅子山共和國", "Sierra Leone", "SL"],
  "SM": ["圣马力诺", "聖馬利諾", "聖馬力諾", "San Marino", "SM"],
  "SN": ["塞内加尔", "塞內加爾", "Senegal", "SN"],
  "SO": ["索马里", "索馬利亞", "索馬里", "Somalia", "SO"],
  "SR": ["苏里南", "蘇利南", "蘇里南", "Suriname", "SR"],
  "SS": ["南苏丹", "南蘇丹", "South Sudan", "SS"],
  "ST": ["圣多美和普林西比", "聖多美普林西比", "聖多美和普林西比", "São Tomé & Príncipe", "ST"],
  "SV": ["萨尔瓦多", "薩爾瓦多", "El Salvador", "SV"],
  "SX": ["荷属圣马丁", "荷屬聖馬丁", "Sint Maarten", "SX"],
  "SY": ["叙利亚", "敘利亞", "Syria", "SY"],
  "SZ": ["斯威士兰", "史瓦帝尼", "斯威士蘭", "Eswatini", "SZ"],
  "TA": ["特里斯坦-达库尼亚群岛", "特里斯坦達庫尼亞群島", "Tristan da Cunha", "TA"],
  "TC": ["特克斯和凯科斯群岛", "土克斯及開科斯群島", "特克斯和凱科斯群島", "Turks & Caicos Islands", "TC"],
  "TD": ["乍得", "查德", "Chad", "TD"],
  "TF": ["法属南部领地", "法屬南部屬地", "法屬南部領地", "French Southern Territories", "TF"],
  "TG": ["多哥", "Togo", "TG"],
  "TH": ["泰国", "泰國", "Thailand", "TH"],
  "TJ": ["塔吉克斯坦", "塔吉克", "Tajikistan", "TJ"],
  "TK": ["托克劳", "托克勞群島", "Tokelau", "TK"],
  "TL": ["东帝汶", "東帝汶", "Timor-Leste", "TL"],
  "TM": ["土库曼斯坦", "土庫曼", "Turkmenistan", "TM"],
  "TN": ["突尼斯", "突尼西亞", "Tunisia", "TN"],
  "TO": ["汤加", "東加", "湯加", "Tonga", "TO"],
  "TR": ["土耳其", "Turkey", "Türkiye", "TR"],
  "TT": ["特立尼达和多巴哥", "千里達及托巴哥", "千里達和多巴哥", "Trinidad & Tobago", "TT"],
  "TV": ["图瓦卢", "吐瓦魯", "圖瓦盧", "Tuvalu", "TV"],
  "TW": ["台湾", "台灣", "Taiwan", "TW"],
  "TZ": ["坦桑尼亚", "坦尚尼亞", "坦桑尼亞", "Tanzania", "TZ"],
  "UA": ["乌克兰", "烏克蘭", "Ukraine", "UA"],
  "UG": ["乌干达", "烏干達", "Uganda", "UG"],
  "UM": ["美国本土外小岛屿", "美國本土外小島嶼", "U.S. Outlying Islands", "UM"],
  "UN": ["联合国", "聯合國", "United Nations", "UN"],
  "US": ["美国", "美國", "United States", "USA", "US"],
  "UY": ["乌拉圭", "烏拉圭", "Uruguay", "UY"],
  "UZ": ["乌兹别克斯坦", "烏茲別克斯坦", "Uzbekistan", "UZ", "烏茲別克"],
  "VA": ["梵蒂冈", "梵蒂岡", "Vatican City", "VA"],
  "VC": ["圣文森特和格林纳丁斯", "聖文森及格瑞那丁", "聖文森特和格林納丁斯", "St. Vincent & Grenadines", "VC"],
  "VE": ["委内瑞拉", "委內瑞拉", "Venezuela", "VE"],
  "VG": ["英属维尔京群岛", "英屬維京群島", "英屬維爾京群島", "British Virgin Islands", "VG"],
  "VI": ["美属维尔京群岛", "美屬維京群島", "美屬維爾京群島", "U.S. Virgin Islands", "VI"],
  "VN": ["越南", "Vietnam", "VN"],
  "VU": ["瓦努阿图", "萬那杜", "瓦努阿圖", "Vanuatu", "VU"],
  "WF": ["瓦利斯和富图纳", "瓦利斯群島和富圖那群島", "Wallis & Futuna", "WF"],
  "WS": ["萨摩亚", "薩摩亞", "Samoa", "WS"],
  "XK": ["科索沃", "Kosovo", "XK"],
  "YE": ["也门", "葉門", "也門", "Yemen", "YE"],
  "YT": ["马约特", "馬約特島", "馬約特", "Mayotte", "YT"],
  "ZA": ["南非", "South Africa", "ZA"],
  "ZM": ["赞比亚", "尚比亞", "贊比亞", "Zambia", "ZM"],
  "ZW": ["津巴布韦", "辛巴威", "津巴布韋", "Zimbabwe", "ZW"]
};

const nodeRegionPatterns = Object.entries(nodeRegionAliases).flatMap(([code, aliases]) => aliases.map(alias => {
  const escaped = alias.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  const pattern = /^[\x00-\x7F]+$/.test(alias) ? `(?<![a-z])${escaped}(?![a-z])` : escaped;
  return { code, length: alias.length, expression: new RegExp(pattern, 'i') };
})).sort((left, right) => right.length - left.length);

function intelligentlyCleanedNodeName(originalName) {
  let name = originalName.trim();
  const trimSeparators = value => value.replace(/^[\s|｜/·•_\-–—]+|[\s|｜/·•_\-–—]+$/g, '');
  while (true) {
    const candidate = trimSeparators(name);
    const region = candidate.match(/[\s|｜/·•_\-–—]+([a-z]{2})$/i);
    if (region) {
      const prefix = trimSeparators(candidate.slice(0, region.index));
      if (isRedundantRegionCode(region[1].toUpperCase(), prefix)) {
        name = prefix;
        continue;
      }
    }
    break;
  }
  return name;
}

function isRedundantRegionCode(code, name) {
  if (!nodeRegionAliases[code]) return false;
  let strongestMatch = 0;
  let matchingCodes = new Set();
  for (const entry of nodeRegionPatterns) {
    if (entry.length < strongestMatch) break;
    if (!entry.expression.test(name)) continue;
    if (entry.length > strongestMatch) {
      strongestMatch = entry.length;
      matchingCodes = new Set([entry.code]);
    } else matchingCodes.add(entry.code);
  }
  return matchingCodes.size === 1 && matchingCodes.has(code);
}

function updateAirportNameExample() {
  const form = ui.airportForm?.elements;
  const output = ui.airportForm?.querySelector('[data-airport-example-optimized]');
  if (!form || !output) return;
  let name = '🇭🇰 香港 IEPL 01 | 2x HK';
  if (!form.optimizeNodeNames.checked) { output.textContent = name; return; }
  if (form.smartNodeNameCleanup.checked) name = intelligentlyCleanedNodeName(name);
  if (form.removeNodeNameEmoji.checked) name = name.replace(/[\p{Extended_Pictographic}\p{Regional_Indicator}\uFE0F\u200D]/gu, '');
  const terms = splitAirportKeywords(form.nodeNameRemovalTerms.value).sort((left, right) => right.length - left.length);
  terms.forEach(term => {
    name = name.replace(new RegExp(term.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), 'gi'), '');
  });
  name = name.replace(/\[\s*\]|\(\s*\)|【\s*】|（\s*）/g, ' ').replace(/\s+/g, ' ').replace(/^[\s\-–—_|/·•]+|[\s\-–—_|/·•]+$/g, '');
  output.textContent = name || '节点';
}

async function saveAirport(event) {
  event.preventDefault();
  const form = ui.airportForm.elements;
  const payload = {
    name: form.name.value.trim(), sourceURL: form.sourceURL.value.trim(),
    policyRegexFilter: form.policyRegexFilter.value.trim(), nodeNameTemplate: form.nodeNameTemplate.value.trim(),
    nodeNameOptimization: {
      isEnabled: form.optimizeNodeNames.checked,
      removesEmoji: form.removeNodeNameEmoji.checked,
      smartCleanup: form.smartNodeNameCleanup.checked,
      removalTerms: form.nodeNameRemovalTerms.value.trim()
    },
    nodeProcessing: {
      filtersMetadataNodes: form.filtersMetadataNodes.checked,
      includeKeywords: splitAirportKeywords(form.includeKeywords.value),
      excludeKeywords: splitAirportKeywords(form.excludeKeywords.value),
      sortOrder: form.nodeSortOrder.value,
      sortPriorityKeywords: splitAirportKeywords(form.sortPriorityKeywords.value),
      udpRelay: form.udpRelay.value,
      tcpFastOpen: form.tcpFastOpen.value,
      skipCertificateVerification: form.skipCertificateVerification.value
    },
    iconURL: form.iconURL.value.trim(),
    isEnabled: form.isEnabled.checked
  };
  ui.saveAirport.disabled = true;
  try {
    const path = editingAirportID ? `/api/airports/${editingAirportID}` : '/api/airports';
    const result = await api(path, { method: editingAirportID ? 'PUT' : 'POST', json: payload });
    await closeDialog(ui.airportDialog);
    showToast(result.message);
    await loadState(false, true);
  } catch (error) {
    ui.airportDialogMessage.textContent = error.message;
    ui.airportDialogMessage.hidden = false;
  } finally { ui.saveAirport.disabled = false; }
}

function openConfigurationEditor(configuration = null) {
  editingConfigurationID = configuration?.id || null;
  ui.configurationDialogTitle.textContent = configuration ? '编辑 Surge 配置' : '添加 Surge 配置';
  ui.saveConfiguration.textContent = configuration ? '保存' : '添加';
  ui.configurationDialogMessage.hidden = true;
  ui.configurationForm.elements.path.value = configuration?.path || '';
  openDialog(ui.configurationDialog);
  setTimeout(() => ui.configurationForm.elements.path.focus(), 180);
}

async function saveConfiguration(event) {
  event.preventDefault();
  ui.saveConfiguration.disabled = true;
  try {
    const path = editingConfigurationID
      ? `/api/airports/configurations/${editingConfigurationID}`
      : '/api/airports/configurations';
    const result = await api(path, {
      method: editingConfigurationID ? 'PUT' : 'POST',
      json: { path: ui.configurationForm.elements.path.value.trim() }
    });
    await closeDialog(ui.configurationDialog);
    showToast(result.message);
    await loadState(false, true);
  } catch (error) {
    ui.configurationDialogMessage.textContent = error.message;
    ui.configurationDialogMessage.hidden = false;
  } finally { ui.saveConfiguration.disabled = false; }
}

async function refreshAirport(id, button) {
  if (!id) return;
  button.disabled = true;
  button.classList.add('is-spinning');
  try {
    const result = await api(`/api/airports/${id}/refresh`, { method: 'POST' });
    showToast(result.message);
    await loadState(false, true);
  } catch (error) { showToast(error.message, true); }
  finally { button.disabled = false; button.classList.remove('is-spinning'); }
}

async function previewAirport(id) {
  const airport = state.airports?.subscriptions?.find(item => item.id === id);
  if (!airport) return;
  previewingAirportID = id;
  airportPreviewMode = 'changes';
  setAirportPreviewMode('changes');
  try {
    const [content, processing] = await Promise.all([
      api(`/api/airports/${id}/preview`),
      api(`/api/airports/${id}/processing-preview`)
    ]);
    const records = processing.records || [];
    const included = records.filter(record => record.outputName != null).length;
    ui.airportPreviewTitle.textContent = airport.name;
    ui.airportPreviewSummary.textContent = `保留 ${included} 个，过滤 ${records.length - included} 个`;
    ui.airportPreviewRows.innerHTML = records.map(record => `<tr class="${record.outputName == null ? 'is-filtered' : ''}"><td>${escapeHTML(record.originalName)}</td><td>${record.outputName == null ? '—' : escapeHTML(record.outputName)}</td><td>${escapeHTML(record.status)}</td></tr>`).join('');
    ui.airportPreviewContent.textContent = content;
    openDialog(ui.airportPreviewDialog);
  } catch (error) { showToast(error.message, true); }
}

function setAirportPreviewMode(mode) {
  airportPreviewMode = mode === 'source' ? 'source' : 'changes';
  if (ui.airportPreviewChanges) ui.airportPreviewChanges.hidden = airportPreviewMode !== 'changes';
  if (ui.airportPreviewContent) ui.airportPreviewContent.hidden = airportPreviewMode !== 'source';
  if (ui.airportPreviewSummary) ui.airportPreviewSummary.hidden = airportPreviewMode !== 'changes';
  ui.airportPreviewDialog?.querySelectorAll('[data-airport-preview-mode]').forEach(button => {
    const selected = button.dataset.airportPreviewMode === airportPreviewMode;
    button.classList.toggle('selected', selected);
    button.setAttribute('aria-pressed', String(selected));
  });
}

async function refreshAirportPreview() {
  const id = previewingAirportID;
  const button = ui.airportPreviewRefresh;
  if (!id || !button) return;
  button.disabled = true;
  button.classList.add('is-spinning');
  try {
    await api(`/api/airports/${id}/refresh`, { method: 'POST' });
    const airport = state.airports?.subscriptions?.find(item => item.id === id);
    const [content, processing] = await Promise.all([
      api(`/api/airports/${id}/preview`),
      api(`/api/airports/${id}/processing-preview`)
    ]);
    const records = processing.records || [];
    const included = records.filter(record => record.outputName != null).length;
    if (airport) ui.airportPreviewTitle.textContent = airport.name;
    ui.airportPreviewSummary.textContent = `保留 ${included} 个，过滤 ${records.length - included} 个`;
    ui.airportPreviewRows.innerHTML = records.map(record => `<tr class="${record.outputName == null ? 'is-filtered' : ''}"><td>${escapeHTML(record.originalName)}</td><td>${record.outputName == null ? '—' : escapeHTML(record.outputName)}</td><td>${escapeHTML(record.status)}</td></tr>`).join('');
    ui.airportPreviewContent.textContent = content;
    showToast('机场订阅已刷新');
    await loadState(false, true);
  } catch (error) {
    showToast(error.message, true);
  } finally {
    button.disabled = false;
    button.classList.remove('is-spinning');
  }
}

async function deleteAirport(id) {
  const airport = state.airports?.subscriptions?.find(item => item.id === id);
  if (!airport || !await askConfirmation('删除机场？', `“${airport.name}”及其缓存会被移除。`, '删除')) return;
  try {
    const result = await api(`/api/airports/${id}`, { method: 'DELETE' });
    showToast(result.message);
    await loadState(false, true);
  } catch (error) { showToast(error.message, true); }
}

async function deleteConfiguration(id) {
  const configuration = state.airports?.configurations?.find(item => item.id === id);
  if (!configuration || !await askConfirmation('移除配置文件？', '文件本身不会被删除。', '移除')) return;
  try {
    const result = await api(`/api/airports/configurations/${id}`, { method: 'DELETE' });
    showToast(result.message);
    await loadState(false, true);
  } catch (error) { showToast(error.message, true); }
}

async function writeAirportConfigurations(button) {
  if (!await askConfirmation('写入 Surge 配置？', '现有配置中的其他内容不会被修改。', '写入')) return;
  button.disabled = true;
  try {
    const result = await api('/api/airports/write', { method: 'POST' });
    showToast(result.message);
    await loadState(false, true);
  } catch (error) { showToast(error.message, true); }
  finally { button.disabled = false; }
}

async function updateAll() {
  try { const result = await api('/api/update-all', { method: 'POST' }); showToast(result.message); await loadState(false, false); }
  catch (error) { showToast(error.message, true); }
}

function openWebSettings() {
  settingsPane = 'general';
  settingsMenuOpen = false;
  settingsDraftStorageMode = null;
  settingsDraftDirty = false;
  renderWebSettings();
  openDialog(ui.settingsDialog);
}

function renderWebSettings(animateResize = false) {
  const settings = state?.settings;
  if (!settings) {
    setTemplateHTML(ui.settingsContent, '<div class="empty-state"><p>设置尚未载入。</p></div>');
    return;
  }
  const beforeHeight = animateResize && ui.settingsDialog?.open ? ui.settingsDialog.getBoundingClientRect().height : null;
  if (!SETTINGS_PANES.some(([id]) => id === settingsPane)) settingsPane = 'general';
  const paneTitle = SETTINGS_PANES.find(([id]) => id === settingsPane)?.[1] || '设置';
  const heading = document.querySelector('#settings-dialog-title');
  if (heading) heading.textContent = paneTitle;
  setTemplateHTML(ui.settingsContent, `
    <div class="settings-layout ${settingsMenuOpen ? 'menu-open' : ''}">
      <div class="settings-nav-backdrop" data-settings-action="close-settings-menu"></div>
      <nav class="settings-nav" aria-label="设置分类">
        <div class="settings-nav-brand">${brandIconMarkup()}<div><strong>Surge Relay</strong><span>Web 管理</span></div></div>
        ${SETTINGS_PANES.map(([id, title, icon]) => `<button type="button" data-settings-pane="${id}" class="${settingsPane === id ? 'selected' : ''}" ${settingsPane === id ? 'aria-current="page"' : ''}><span class="symbol" data-symbol="${icon}"></span>${title}</button>`).join('')}
      </nav>
      <div class="settings-pane">${settingsPaneMarkup(settings)}</div>
    </div>`);
  if (beforeHeight) animateSettingsDialogResize(beforeHeight);
}

function animateSettingsDialogResize(beforeHeight) {
  const dialog = ui.settingsDialog;
  if (!dialog || !dialog.open || !matchMedia('(max-width: 700px)').matches) return;
  requestAnimationFrame(() => {
    const afterHeight = dialog.getBoundingClientRect().height;
    if (Math.abs(afterHeight - beforeHeight) < 2) return;
    dialog.animate(
      [{ height: `${beforeHeight}px` }, { height: `${afterHeight}px` }],
      { duration: 220, easing: 'cubic-bezier(.2,.8,.2,1)' }
    );
  });
}

function settingsPaneMarkup(settings) {
  switch (settingsPane) {
  case 'scriptHub': return scriptHubSettingsMarkup(settings);
  case 'sync': return syncSettingsMarkup(settings);
  case 'diagnostics': return diagnosticsSettingsMarkup(settings);
  case 'about': return aboutSettingsMarkup(settings);
  case 'general':
  default: return generalSettingsMarkup(settings);
  }
}

function generalSettingsMarkup(settings) {
  return `
    <section class="editor-section"><h3>配置目录</h3><div class="editor-group">
      <div class="settings-directory-row">
        <img class="settings-directory-icon" src="/surge-directory-icon.png?v=1" alt="" width="48" height="48">
        <div class="settings-directory-copy">
          <strong>Surge 目录</strong>
          <span>${escapeHTML(settings.localModuleDirectory || '由服务端 Mac 管理')}</span>
          <small>Surge 使用的目录；通过 iCloud 同步的模块保存在这里。</small>
        </div>
      </div>
    </div></section>
    <section class="editor-section"><h3>自动化</h3><div class="editor-group">
      <label class="form-row compact-control-row"><span>刷新间隔</span><select data-settings-control="refreshIntervalMinutes">
        ${[[0,'手动'],[15,'每 15 分钟'],[60,'每小时'],[360,'每 6 小时'],[720,'每 12 小时']].map(([value,label]) => `<option value="${value}" ${settings.refreshIntervalMinutes === value ? 'selected' : ''}>${label}</option>`).join('')}
      </select></label>
      ${settingsSwitchRow('登录时启动 Surge Relay', 'launchAtLogin', settings.launchAtLogin)}
      ${settingsSwitchRow('自动同步', 'automaticallyPublish', settings.automaticallyPublish)}
    </div></section>
    <section class="editor-section"><h3>汇总平台</h3><div class="editor-group">
      ${settingsSwitchRow('生成 Surge Relay 汇总 (iOS 和 iPadOS)', 'platform-iOS', settings.platforms?.iOS)}
      ${settingsSwitchRow('生成 Surge Relay 汇总 (macOS)', 'platform-macOS', settings.platforms?.macOS)}
      ${settingsSwitchRow('生成 Surge Relay 汇总 (tvOS)', 'platform-tvOS', settings.platforms?.tvOS)}
      ${settingsSwitchRow('生成 Surge Relay 汇总 (visionOS)', 'platform-visionOS', settings.platforms?.visionOS)}
    </div></section>`;
}

const scriptHubChannels = [
  { title: '稳定版', url: 'https://raw.githubusercontent.com/Script-Hub-Org/Script-Hub/main/modules/script-hub.surge.sgmodule' },
  { title: '测试版', url: 'https://raw.githubusercontent.com/Script-Hub-Org/Script-Hub/main/modules/script-hub.beta.surge.sgmodule' }
];
function scriptHubSettingsMarkup(settings) {
  const channels = [...scriptHubChannels];
  const loadedChannel = settings.scriptHubSourceURL
    ? (scriptHubChannels.find(channel => channel.url === settings.scriptHubSourceURL)?.title || '自定义')
    : '渠道未知';
  const title = settings.scriptHubLastError ? '无法检查 Script Hub 更新。'
    : !settings.scriptHubRevision ? '尚未加载 Script Hub 引擎。'
    : settings.scriptHubSourceURL !== settings.scriptHubModuleURL ? '更新渠道已更改。'
    : 'Script Hub 引擎已是最新版本。';
  return `
    <section class="script-hub-update-layout">
      <div class="script-hub-update-card">
        <span class="script-hub-status-icon ${settings.scriptHubLastError ? 'has-error' : ''}" aria-hidden="true"><svg viewBox="0 0 32 32" focusable="false"><circle cx="16" cy="16" r="11.5" fill="white"/>${settings.scriptHubLastError ? '<path d="M16 9v9m0 4v.2"/>' : settings.scriptHubRevision ? '<path d="m11 16 3.5 4 6.5-9"/>' : '<path d="M16 9v13m-5-5 5 5 5-5"/>'}</svg></span>
        <div class="script-hub-update-copy"><strong>${escapeHTML(title)}</strong><span>${escapeHTML(settings.scriptHubRevision ? `Script Hub · ${loadedChannel}` : '选择更新渠道以下载转换引擎')}</span></div>
        <button class="button script-hub-check-button" data-settings-action="refresh-script-hub">检查更新</button>
      </div>
      <div class="editor-group script-hub-options">
        ${settingsSwitchRow('自动更新', 'automaticallyUpdateScriptHub', settings.automaticallyUpdateScriptHub)}
        <label class="form-row script-hub-channel-row"><span>更新渠道</span><span class="script-hub-channel-control"><select aria-label="更新渠道" data-settings-control="scriptHubModuleURL">${channels.map(channel => `<option value="${escapeAttribute(channel.url)}" ${channel.url === settings.scriptHubModuleURL ? 'selected' : ''}>${escapeHTML(channel.title)}</option>`).join('')}</select><svg viewBox="0 0 16 16" aria-hidden="true"><path d="m5 6 3-3 3 3M5 10l3 3 3-3"/></svg></span></label>
      </div>
      ${settings.scriptHubLastError ? `<div class="dialog-message settings-inline-message">${escapeHTML(settings.scriptHubLastError)}</div>` : ''}
      <div class="script-hub-update-note"><div>上次检查：${escapeHTML(formatDate(settings.scriptHubLastCheckedAt, '尚未检查'))}</div>${settings.scriptHubLastError && settings.scriptHubRevision ? '<div>更新失败，继续使用已加载的引擎。</div>' : ''}</div>
    </section>`;
}

function syncSettingsMarkup(settings) {
  const selectedMode = settingsDraftStorageMode || settings.storageMode || 'local';
  const tokenPlaceholder = settings.githubTokenConfigured ? '已保存，留空则保持不变' : 'GitHub Token';
  return `
    <section class="editor-section"><div class="editor-group">
      <div class="settings-sync-mode-row">
        <strong>同步方式</strong>
        <div class="settings-segmented" role="radiogroup" aria-label="同步方式">
          <button type="button" data-settings-mode="local" class="${selectedMode === 'local' ? 'selected' : ''}">iCloud 云盘</button>
          <button type="button" data-settings-mode="gitHub" class="${selectedMode === 'gitHub' ? 'selected' : ''}">GitHub 私有仓库</button>
        </div>
      </div>
    </div></section>
    ${selectedMode === 'local' ? iCloudSyncSettingsMarkup(settings) : githubSyncSettingsMarkup(settings, tokenPlaceholder)}`;
}

function iCloudSyncSettingsMarkup(settings) {
  return `
    <section class="editor-section settings-sync-section"><h3>iCloud 云盘</h3><div class="group-box settings-sync-box">
      <div class="icloud-sync-card"><img src="/icloud-icon.png?v=2" alt=""><div class="icloud-sync-copy"><strong>通过 iCloud 保持 Surge Relay 同步</strong><span>汇总模块保存在 iCloud 云盘的 Surge 文件夹中。</span></div></div>
      ${settings.storageMode === 'local' ? '<div class="settings-success">当前通过 iCloud 云盘同步，汇总模块已在 Surge 文件夹中生成，请在 Surge 中勾选 Surge Relay 模块。</div>' : ''}
    </div>${settings.storageMode !== 'local' ? '<div class="settings-actions settings-actions-footer settings-sync-footer"><button class="button primary" data-settings-action="switch-storage" data-mode="local">切换到 iCloud 云盘</button></div>' : ''}</section>`;
}

function githubSyncSettingsMarkup(settings, tokenPlaceholder) {
  const selectedMode = settingsDraftStorageMode || settings.storageMode || 'local';
  const isStoredGitHub = settings.storageMode === 'gitHub';
  const isVerified = isStoredGitHub && settings.githubRepositoryIsPrivate === true && Boolean(settings.githubPublicBaseURL);
  const showsTestButton = isStoredGitHub && (settingsDraftDirty || !isVerified);
  const showsSwitchButton = selectedMode === 'gitHub' && !isStoredGitHub;
  const actions = [
    isStoredGitHub ? '<button class="button" data-settings-action="test-github">验证并保存配置</button>' : '',
    showsSwitchButton ? '<button class="button primary" data-settings-action="switch-storage" data-mode="gitHub">验证并切换到 GitHub</button>' : ''
  ].filter(Boolean).join('');
  return `
    <section class="editor-section settings-sync-section"><h3>GitHub 私有仓库</h3><div class="group-box settings-sync-box">
      <div class="icloud-sync-card"><img src="/github-icon.png?v=2" alt=""><div class="icloud-sync-copy"><strong>通过私有仓库同步</strong><span>Surge Relay 会验证仓库权限，并通过 Cloudflare 提供设备可访问的稳定订阅。</span></div></div>
      <div class="settings-field-stack">
        <label><span>仓库地址</span><input type="url" data-settings-control="githubRepository" value="${escapeAttribute(settings.githubRepository)}"></label>
        <label><span>GitHub Token</span><input type="password" data-settings-control="githubToken" placeholder="${escapeAttribute(tokenPlaceholder)}"></label>
        <label><span>公共地址</span><input type="url" data-settings-control="githubPublicBaseURL" value="${escapeAttribute(settings.githubPublicBaseURL)}"></label>
      </div>
      <div class="settings-info-row"><small>公共地址用于生成可在 Surge 中长期使用的稳定订阅地址。</small></div>
      ${isVerified && !settingsDraftDirty ? '<div class="settings-success">GitHub 与 Cloudflare 已验证，汇总模块将通过 GitHub 私有仓库同步并通过 Cloudflare Worker 分发。</div>' : ''}
    </div><div class="settings-actions settings-actions-footer settings-sync-footer" ${showsTestButton || showsSwitchButton ? '' : 'hidden'}>${actions}</div></section>`;
}

function diagnosticsSettingsMarkup(settings) {
  const lint = settings.publishLintIssues?.length ? `<section class="editor-section"><h3>最近发布检查</h3><div class="editor-group">${settings.publishLintIssues.map(issue => `<div class="settings-info-row"><strong>${issue.severity === 'error' ? '错误' : '提醒'} · ${escapeHTML(issue.filePath)}:${issue.line}</strong><small>${escapeHTML(issue.message)}</small></div>`).join('')}</div></section>` : '';
  const rows = settings.updateHistory?.length
    ? settings.updateHistory.map(entry => `<div class="settings-history-row"><div><strong>${escapeHTML(entry.moduleName || '—')}</strong><small>${escapeHTML(entry.message || localizedOutcome(entry.outcome) || '')}</small></div><span>${escapeHTML(localizedOutcome(entry.outcome))}</span></div>`).join('')
    : '<div class="settings-info-row"><strong>暂无更新记录</strong><small>完成一次同步后，结果会显示在这里。</small></div>';
  return `${lint}<section class="editor-section"><h3>最近更新</h3><div class="editor-group">${rows}</div><div class="editor-group settings-action-group"><button class="button" data-settings-action="export-diagnostics"><span class="symbol" data-symbol="square.and.arrow.up"></span>导出诊断</button><button class="button destructive" data-settings-action="clear-diagnostics">清除历史</button></div></section>`;
}

function aboutSettingsMarkup(settings) {
  return `
    <section class="editor-section"><div class="settings-about-hero">${brandIconMarkup()}<strong>Surge Relay</strong><span>版本 ${escapeHTML(settings.appVersion || '—')}</span></div></section>
    <section class="editor-section"><h3>项目</h3><div class="editor-group">
      ${settingsLinkRow('/github-icon.png?v=2', 'Surge Relay', 'EEliberto/SurgeRelay-macOS', 'https://github.com/EEliberto/SurgeRelay-macOS')}
      ${settingsLinkRow('/script-hub-icon.png?v=2', 'Script Hub', 'github.com/Script-Hub-Org', 'https://github.com/Script-Hub-Org')}
      ${settingsLinkRow('/surge-icon.png?v=2', 'Surge', 'nssurge.com', 'https://nssurge.com')}
    </div></section>`;
}

function settingsLinkRow(icon, title, detail, url) {
  return `<a class="settings-link-row" href="${escapeAttribute(url)}" target="_blank" rel="noreferrer"><img src="${icon}" alt=""><span><strong>${escapeHTML(title)}</strong><small>${escapeHTML(detail)}</small></span><span class="symbol disclosure" data-symbol="chevron.right"></span></a>`;
}

function settingsSwitchRow(label, key, checked) {
  return `<div class="form-row switch-row"><span>${escapeHTML(label)}</span><label class="switch-control" aria-label="${escapeAttribute(label)}"><input type="checkbox" data-settings-control="${escapeAttribute(key)}" ${checked ? 'checked' : ''}><span class="toggle-track" aria-hidden="true"></span></label></div>`;
}

function readSettingsControl(key) {
  return ui.settingsContent.querySelector(`[data-settings-control="${key}"]`);
}

function githubSettingsPayload(mode = null) {
  const payload = {
    githubRepository: readSettingsControl('githubRepository')?.value?.trim(),
    githubPublicBaseURL: readSettingsControl('githubPublicBaseURL')?.value?.trim()
  };
  const token = readSettingsControl('githubToken')?.value?.trim();
  if (token) payload.githubToken = token;
  if (mode) payload.storageMode = mode;
  return payload;
}

async function handleSettingsClick(event) {
  const paneButton = event.target.closest('[data-settings-pane]');
  if (paneButton) {
    settingsPane = paneButton.dataset.settingsPane;
    settingsMenuOpen = false;
    settingsDraftDirty = false;
    renderWebSettings(true);
    return;
  }
  const modeButton = event.target.closest('[data-settings-mode]');
  if (modeButton) {
    settingsDraftStorageMode = modeButton.dataset.settingsMode;
    settingsDraftDirty = false;
    renderWebSettings(true);
    return;
  }
  const action = event.target.closest('[data-settings-action]');
  if (!action) return;
  const syncControls = action.closest('.settings-sync-section')?.querySelectorAll('[data-settings-control]') || [];
  syncControls.forEach(control => { control.disabled = true; });
  const shouldShowLoading = ['refresh-script-hub', 'test-github', 'switch-storage', 'clear-diagnostics'].includes(action.dataset.settingsAction);
  if (shouldShowLoading) {
    action.disabled = true;
    action.classList.add('loading');
  }
  try {
    if (action.dataset.settingsAction === 'close-settings-menu') {
      settingsMenuOpen = false;
      ui.settingsContent?.querySelector('.settings-layout')?.classList.remove('menu-open');
      return;
    }
    if (action.dataset.settingsAction === 'copy-settings-url') {
      await copyText(action.dataset.value || '', action);
      return;
    }
    if (action.dataset.settingsAction === 'refresh-script-hub') {
      await api('/api/settings/script-hub/refresh', { method: 'POST' });
    } else if (action.dataset.settingsAction === 'test-github') {
      await api('/api/settings/sync/test', { method: 'POST', json: githubSettingsPayload() });
    } else if (action.dataset.settingsAction === 'switch-storage') {
      const mode = action.dataset.mode;
      const payload = mode === 'gitHub' ? githubSettingsPayload(mode) : { storageMode: mode };
      if (mode === 'gitHub') await api('/api/settings/sync/test', { method: 'POST', json: payload });
      await api('/api/settings/sync', { method: 'PUT', json: { storageMode: mode } });
    } else if (action.dataset.settingsAction === 'clear-diagnostics') {
      await api('/api/settings/diagnostics/clear', { method: 'POST' });
    } else if (action.dataset.settingsAction === 'export-diagnostics') {
      location.href = '/api/settings/diagnostics/export';
      return;
    }
    await loadState(false, true);
    if (!action.isConnected) return;
    settingsDraftStorageMode = null;
    settingsDraftDirty = false;
    renderWebSettings();
  } catch (error) {
    action.disabled = false;
    action.classList.remove('loading');
    showToast(error.message, true);
  } finally {
    syncControls.forEach(control => { control.disabled = false; });
  }
}

function handleSettingsInput(event) {
  const control = event.target.closest('[data-settings-control]');
  if (!control) return;
  if (['githubRepository', 'githubToken', 'githubPublicBaseURL'].includes(control.dataset.settingsControl)) {
    settingsDraftDirty = true;
    const success = ui.settingsContent.querySelector('.settings-success');
    if (success) success.hidden = true;
    const actions = ui.settingsContent.querySelector('.settings-sync-footer');
    if (actions) actions.hidden = false;
  }
}

async function handleSettingsChange(event) {
  const control = event.target.closest('[data-settings-control]');
  if (!control) return;
  const key = control.dataset.settingsControl;
  try {
    if (['refreshIntervalMinutes', 'launchAtLogin', 'automaticallyPublish', 'iconSearchRegion'].includes(key)) {
      const payload = {};
      if (key === 'refreshIntervalMinutes') payload.refreshIntervalMinutes = Number(control.value);
      else if (key === 'iconSearchRegion') payload.iconSearchRegion = control.value;
      else payload[key] = control.checked;
      await api('/api/settings/general', { method: 'PUT', json: payload });
      await loadState(false, false);
    } else if (key.startsWith('platform-')) {
      const platformName = key.substring(9);
      const payload = { platforms: {} };
      payload.platforms[platformName] = control.checked;
      await api('/api/settings/general', { method: 'PUT', json: payload });
      await loadState(false, true);
      renderWebSettings();
    } else if (['webServerEnabled', 'webServerPort'].includes(key)) {
      await api('/api/settings/web', { method: 'PUT', json: { webServerEnabled: readSettingsControl('webServerEnabled')?.checked, webServerPort: Number(readSettingsControl('webServerPort')?.value || 0) } });
      await loadState(false, false);
      renderWebSettings();
    } else if (['scriptHubModuleURL', 'automaticallyUpdateScriptHub'].includes(key)) {
      await api('/api/settings/script-hub', { method: 'PUT', json: { scriptHubModuleURL: readSettingsControl('scriptHubModuleURL')?.value?.trim(), automaticallyUpdateScriptHub: readSettingsControl('automaticallyUpdateScriptHub')?.checked } });
      if (key === 'scriptHubModuleURL') await api('/api/settings/script-hub/refresh', { method: 'POST' });
      await loadState(false, false);
      renderWebSettings();
    }
  } catch (error) {
    showToast(error.message, true);
    await loadState(false, false);
    renderWebSettings();
  }
}

function localizedOutcome(outcome) {
  switch (outcome) {
  case 'updated': return '已更新';
  case 'unchanged': return '没有变化';
  case 'failed': return '失败';
  case 'skipped': return '已跳过';
  default: return outcome || '';
  }
}


async function deleteModule(module) {
  const accepted = await askConfirmation('删除模块？', `“${module.name}”会从 Surge Relay 和总模块中移除。`, '删除');
  if (!accepted) return;
  try { const result = await api(`/api/modules/${module.id}`, { method: 'DELETE' }); showToast(result.message); await loadState(false, true); }
  catch (error) { showToast(error.message, true); }
}

async function writePreview(module, restore) {
  const path = `/api/modules/${module.id}/preview`;
  const editor = document.querySelector('#code-editor');
  if (!editor || editor.disabled || path !== previewPath || pendingPreviewWrites.has(path)) return;
  if (!previewETag) { showToast('缺少服务器内容版本，请拷贝草稿并重新载入。', true); return; }
  if (restore && !await askConfirmation('恢复转换结果？', `“${module.name}”的手动修改会被丢弃。`, '恢复')) return;
  if (!editor.isConnected || pendingPreviewWrites.has(path)) return;

  const submitted = previewText, etag = previewETag;
  const saveButton = document.querySelector('[data-action="save-preview"]');
  const restoreButton = document.querySelector('[data-action="restore-preview"]');
  saveButton.disabled = restoreButton.disabled = true;
  const request = restore
    ? api(path, { method: 'DELETE', headers: { 'If-Match': etag }, metadata: true })
    : api(path, { method: 'PUT', headers: { 'Content-Type': 'text/plain; charset=utf-8', 'If-Match': etag }, body: submitted });
  pendingPreviewWrites.set(path, request);
  try {
    const result = await request;
    const content = restore ? result.data : result.content;
    if (editor.isConnected) {
      previewSavedText = content;
      previewETag = result.etag;
      if (previewText === submitted) {
        previewText = editor.value = content;
        previewEditorMirrorDirty = true;
        refreshPreviewSearch(false);
      }
      persistPreviewDraft();
    } else {
      // Only reconcile this editor's draft. Another tab may have replaced it.
      const key = previewDraftKey(path);
      try {
        const draft = JSON.parse(localStorage.getItem(key) || 'null');
        if (draft?.etag === etag && draft.text === editor.value) {
          if (draft.text === submitted || draft.text === content) localStorage.removeItem(key);
          else localStorage.setItem(key, JSON.stringify({ text: draft.text, base: content, etag: result.etag }));
        }
      } catch (_) { showToast('浏览器无法更新本地草稿。', true); }
    }
    showToast(restore ? '已恢复转换结果' : result.message);
  } catch (error) { showToast(error.message, true); }
  finally {
    pendingPreviewWrites.delete(path);
    if (editor.isConnected) {
      saveButton.disabled = previewText === previewSavedText;
      restoreButton.disabled = !previewETag;
    }
  }
}

function openDialog(dialog) {
  dialog.classList.remove('is-closing');
  lockDialogScroll();
  dialog.showModal();
  if (dialog.id === 'settings-dialog') {
    // Focus the dialog heading, not the first (sidebar) button on touch opening.
    // Tab still reaches the controls with their normal focus-visible styling.
    dialog.querySelector('#settings-dialog-title')?.focus({ preventScroll: true });
  }
}
function closeDialog(dialog) {
  return new Promise(resolve => {
    if (!dialog.open) return resolve();
    dialog.classList.add('is-closing');
    setTimeout(() => {
      dialog.close();
      dialog.classList.remove('is-closing');
      unlockDialogScrollIfIdle();
      resolve();
    }, 165);
  });
}

function lockDialogScroll() {
  if (document.body.classList.contains('dialog-open')) return;
  dialogScrollY = window.scrollY || document.documentElement.scrollTop || 0;
  document.body.classList.add('dialog-open');
  document.body.style.position = 'fixed';
  document.body.style.top = `-${dialogScrollY}px`;
  document.body.style.left = '0';
  document.body.style.right = '0';
  document.body.style.width = '100%';
}

function unlockDialogScrollIfIdle() {
  if ([ui.moduleDialog, ui.settingsDialog, ui.confirmDialog, ui.iconDialog, ui.airportDialog, ui.configurationDialog, ui.airportPreviewDialog].some(item => item?.open)) return;
  if (!document.body.classList.contains('dialog-open')) return;
  document.body.classList.remove('dialog-open');
  document.body.style.position = '';
  document.body.style.top = '';
  document.body.style.left = '';
  document.body.style.right = '';
  document.body.style.width = '';
  window.scrollTo(0, dialogScrollY);
}

function askConfirmation(title, message, acceptLabel = '确认') { ui.confirmTitle.textContent = title; ui.confirmMessage.textContent = message; ui.confirmAccept.textContent = acceptLabel; openDialog(ui.confirmDialog); return new Promise(resolve => { confirmResolver = resolve; }); }
async function resolveConfirmation(value) { const resolver = confirmResolver; confirmResolver = null; await closeDialog(ui.confirmDialog); resolver?.(value); }

async function copyText(text, button = null) {
  try {
    const value = text || '';
    let copied = false;
    if (window.isSecureContext && navigator.clipboard?.writeText) {
      try {
        await navigator.clipboard.writeText(value);
        copied = true;
      } catch (_) {
        copied = copyTextWithoutFocus(value);
      }
    } else {
      copied = copyTextWithoutFocus(value);
    }
    if (!copied) throw new Error('copy failed');
    showCopySuccess(button);
  } catch (_) {
    showToast('拷贝失败', true);
  }
}

function copyTextWithoutFocus(text) {
  const selection = window.getSelection();
  if (!selection) return false;
  const previousRanges = [];
  for (let index = 0; index < selection.rangeCount; index += 1) previousRanges.push(selection.getRangeAt(index).cloneRange());

  const target = document.createElement('span');
  target.textContent = text;
  target.setAttribute('aria-hidden', 'true');
  Object.assign(target.style, {
    position: 'fixed', top: '0', left: '0', opacity: '0', pointerEvents: 'none',
    whiteSpace: 'pre', userSelect: 'text', webkitUserSelect: 'text'
  });
  document.body.append(target);

  let copied = false;
  try {
    const range = document.createRange();
    range.selectNodeContents(target);
    selection.removeAllRanges();
    selection.addRange(range);
    copied = document.execCommand('copy');
  } finally {
    selection.removeAllRanges();
    previousRanges.forEach(range => selection.addRange(range));
    target.remove();
  }
  return copied;
}

function showCopySuccess(button) {
  if (!button) return;
  if (!button.hasAttribute('data-copy-label')) button.dataset.copyLabel = button.innerHTML;
  clearTimeout(Number(button.dataset.copyTimer || 0));
  setTemplateHTML(button, '<span class="symbol" data-symbol="checkmark"></span>拷贝成功');
  button.classList.add('copy-success');
  const timer = setTimeout(() => {
    if (!button.isConnected) return;
    setTemplateHTML(button, button.dataset.copyLabel);
    button.classList.remove('copy-success');
    delete button.dataset.copyLabel;
    delete button.dataset.copyTimer;
  }, 1600);
  button.dataset.copyTimer = String(timer);
}

function highlightCode(text) {
  let sourceOffset = 0;
  return text.split('\n').map(line => {
    const lineStart = sourceOffset;
    sourceOffset += line.length + 1;
    const sourceAttributes = ` data-source-start="${lineStart}" data-source-length="${line.length}"`;
    const trimmed = line.trim();
    if (/^\[[^\]]+\]$/.test(trimmed)) return `<span class="code-line code-section"${sourceAttributes}>${escapeHTML(line)}</span>`;
    if (/^#!/.test(trimmed)) return `<span class="code-line code-metadata"${sourceAttributes}>${highlightInlineCode(line)}</span>`;
    if (/^(#|\/\/|;)/.test(trimmed)) return `<span class="code-line code-comment"${sourceAttributes}>${highlightInlineCode(line)}</span>`;
    const value = highlightInlineCode(line);
    return `<span class="code-line"${sourceAttributes}>${value || '<br>'}</span>`;
  }).join('');
}

function highlightInlineCode(line) {
  let output = '';
  let cursor = 0;
  const tokenPattern = /https?:\/\/[^\s,"]+/g;
  let match;
  while ((match = tokenPattern.exec(line)) !== null) {
    output += escapeHTML(line.slice(cursor, match.index));
    output += `<span class="code-url">${escapeHTML(match[0])}</span>`;
    cursor = match.index + match[0].length;
  }
  return output + escapeHTML(line.slice(cursor));
}

function showToast(message, isError = false) {
  clearTimeout(toastTimer);
  const topDialog = [ui.confirmDialog, ui.airportPreviewDialog, ui.airportDialog, ui.configurationDialog, ui.iconDialog, ui.moduleDialog, ui.settingsDialog].find(dialog => dialog?.open);
  if (topDialog && ui.toast.parentElement !== topDialog) topDialog.appendChild(ui.toast);
  if (!topDialog && ui.toast.parentElement !== document.body) document.body.appendChild(ui.toast);
  ui.toast.textContent = message;
  ui.toast.classList.toggle('error', isError);
  ui.toast.classList.add('visible');
  toastTimer = setTimeout(() => {
    ui.toast.classList.remove('visible');
    if (ui.toast.parentElement !== document.body) document.body.appendChild(ui.toast);
  }, 2600);
}
function formatDate(value, fallback = '—') { if (!value) return fallback; const date = new Date(value); if (Number.isNaN(date.valueOf())) return fallback; return new Intl.DateTimeFormat('zh-CN', { dateStyle: 'medium', timeStyle: 'medium' }).format(date); }
function escapeHTML(value) { return String(value ?? '').replace(/[&<>'"]/g, character => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', "'": '&#39;', '"': '&quot;' })[character]); }
function escapeAttribute(value) { return escapeHTML(value); }

function editorKeywords(editor) {
  const raw = editor.querySelector(`input[name="${editor.dataset.keywordEditor}"]`).value;
  return editor.dataset.separator ? raw.split(editor.dataset.separator).map(value => value.trim()).filter(Boolean) : splitAirportKeywords(raw);
}

function pairedOptionsMarkup(group) {
  const [first, second] = group.fields;
  return `<div class="option-row" data-paired-editor data-first="${first.key}" data-second="${second.key}" data-first-label="${escapeAttribute(first.label)}" data-second-label="${escapeAttribute(second.label)}" data-first-prompt="${escapeAttribute(first.prompt)}" data-second-prompt="${escapeAttribute(second.prompt)}">
    <input type="hidden" name="option_${first.key}"><input type="hidden" name="option_${second.key}">
    <div data-paired-rows></div><button type="button" class="button" data-paired-add disabled>＋ 添加一组</button></div>`;
}

function appendPairedOption(editor, first = '', second = '') {
  const row = document.createElement('div'); row.className = 'paired-option-row';
  setTemplateHTML(row, `<label>${escapeHTML(editor.dataset.firstLabel)}<input type="text" data-pair-first placeholder="${escapeAttribute(editor.dataset.firstPrompt)}"></label><label>${escapeHTML(editor.dataset.secondLabel)}<input type="text" data-pair-second placeholder="${escapeAttribute(editor.dataset.secondPrompt)}"></label><button type="button" class="button" data-paired-remove aria-label="移除此组">−</button>`);
  row.querySelector('[data-pair-first]').value = first;
  row.querySelector('[data-pair-second]').value = second;
  editor.querySelector('[data-paired-rows]').append(row);
  updatePairedAddButton(editor);
  return row;
}

function populatePairedOptions(editor) {
  editor.querySelector('[data-paired-rows]').replaceChildren();
  const read = key => { const value = editor.querySelector(`[name="option_${key}"]`).value; return value ? value.split('+') : []; };
  const first = read(editor.dataset.first), second = read(editor.dataset.second);
  for (let index = 0; index < Math.max(1, first.length, second.length); index++) appendPairedOption(editor, first[index] || '', second[index] || '');
}

function updatePairedAddButton(editor) {
  editor.querySelector('[data-paired-add]').disabled = Array.from(editor.querySelectorAll('.paired-option-row')).some(row =>
    !row.querySelector('[data-pair-first]').value.trim() || !row.querySelector('[data-pair-second]').value.trim());
}

function persistPairedOptions(editor) {
  updatePairedAddButton(editor);
  const rows = Array.from(editor.querySelectorAll('.paired-option-row')).map(row => [row.querySelector('[data-pair-first]').value, row.querySelector('[data-pair-second]').value]).filter(pair => pair.some(Boolean));
  editor.querySelector(`[name="option_${editor.dataset.first}"]`).value = rows.map(pair => pair[0]).join('+');
  editor.querySelector(`[name="option_${editor.dataset.second}"]`).value = rows.map(pair => pair[1]).join('+');
}

ui.advancedOptions.addEventListener('input', event => {
  handleAirportKeywordInput(event);
  const editor = event.target.closest('[data-paired-editor]');
  if (editor) persistPairedOptions(editor);
});
ui.advancedOptions.addEventListener('keydown', handleAirportKeywordKeyDown);
ui.advancedOptions.addEventListener('click', event => {
  handleAirportKeywordClick(event);
  const editor = event.target.closest('[data-paired-editor]');
  if (!editor) return;
  if (event.target.closest('[data-paired-add]') && !editor.querySelector('[data-paired-add]').disabled) appendPairedOption(editor).querySelector('input').focus();
  if (event.target.closest('[data-paired-remove]')) {
    event.target.closest('.paired-option-row').remove();
    if (!editor.querySelector('.paired-option-row')) appendPairedOption(editor);
    persistPairedOptions(editor);
  }
});

// Start only after all script-level state has been initialized.
loadState(true, true).finally(startStateEvents);
