// ==UserScript==
// @name         Bloxd Brightness
// @namespace    doubao
// @version      2.0
// @description  Ctrl+Up brighter, Ctrl+Down darker (negative allowed), Ctrl+0 reset
// @match        https://bloxd.io/*
// @match        https://*.bloxd.io/*
// @grant        none
// @run-at       document-start
// ==/UserScript==
(function () {
  'use strict';
  const KEY = 'dc-bri-ctrl';
  const MIN = -0.9, MAX = 3.0, STEP = 0.1;
  let v = parseFloat(localStorage.getItem(KEY));
  if (!isFinite(v)) v = 0;

  const clamp = (x) => Math.min(MAX, Math.max(MIN, Math.round(x * 100) / 100));
  const style = document.createElement('style');
  style.id = 'dc-bri-ctrl-style';
  (document.head || document.documentElement).appendChild(style);

  let tip = null, tipTimer = 0;
  function toast() {
    if (!tip) {
      tip = document.createElement('div');
      tip.style.cssText = 'position:fixed;left:50%;top:12%;transform:translateX(-50%);z-index:2147483647;' +
        'padding:8px 14px;border-radius:8px;background:rgba(0,0,0,.72);color:#fff;' +
        'font:600 15px/1.2 system-ui;transition:opacity .25s';
      tip.style.pointerEvents = 'none';
      document.body.appendChild(tip);
    }
    tip.textContent = 'Brightness ' + (v > 0 ? '+' : '') + v.toFixed(2);
    tip.style.opacity = '1';
    clearTimeout(tipTimer);
    tipTimer = setTimeout(() => { tip.style.opacity = '0'; }, 900);
  }
  function paint() {
    style.textContent = 'canvas{filter:brightness(' + (1 + v).toFixed(3) + ') !important;}';
  }
  function set(nv) {
    v = clamp(nv);
    paint();
    try { localStorage.setItem(KEY, v); } catch (e) {}
    toast();
  }
  addEventListener('keydown', function (e) {
    if (!e.ctrlKey || e.altKey || e.metaKey) return;
    if (e.key === 'ArrowUp') { e.preventDefault(); set(v + STEP); }
    else if (e.key === 'ArrowDown') { e.preventDefault(); set(v - STEP); }
    else if (e.key === '0') { e.preventDefault(); set(0); }
  }, true);
  paint();
})();
