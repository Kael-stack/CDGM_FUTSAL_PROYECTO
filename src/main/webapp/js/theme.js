/* =========================================================
   CDGM Futsal - Modo Claro / Modo Oscuro
   - Guarda la preferencia en localStorage ("cdgm-theme")
   - Aplica el tema antes de pintar la página (sin parpadeo)
   - Inserta el botón en la topbar o flotante arriba a la derecha
   - Ajusta los colores de las gráficas de Chart.js
   ========================================================= */
(function () {
  var KEY = 'cdgm-theme';
  var root = document.documentElement;

  function getSaved() {
    try { return localStorage.getItem(KEY); } catch (e) { return null; }
  }
  function save(theme) {
    try { localStorage.setItem(KEY, theme); } catch (e) { /* sin almacenamiento */ }
  }
  function current() {
    return root.getAttribute('data-theme') === 'light' ? 'light' : 'dark';
  }

  // 1) Aplicar el tema guardado lo antes posible (oscuro por defecto)
  root.setAttribute('data-theme', getSaved() === 'light' ? 'light' : 'dark');

  // 2) Colores de las gráficas según el tema
  var CHART = {
    dark:  { text: '#C5D2E5', grid: 'rgba(137,160,195,.14)' },
    light: { text: '#3d4f6e', grid: 'rgba(30,58,110,.12)' }
  };

  function themeChart(chart) {
    var c = CHART[current()];
    var o = chart.options || {};
    var scales = o.scales || {};
    Object.keys(scales).forEach(function (k) {
      var s = scales[k];
      if (!s) return;
      if (s.ticks) s.ticks.color = c.text;
      if (s.grid && s.grid.display !== false) s.grid.color = c.grid;
      if (s.border && s.border.display !== false) s.border.color = c.grid;
    });
    var legend = o.plugins && o.plugins.legend;
    if (legend && legend.labels) legend.labels.color = c.text;
  }

  var chartPluginReady = false;
  function setupCharts() {
    if (!window.Chart || chartPluginReady) return;
    chartPluginReady = true;
    window.Chart.register({
      id: 'cdgmTheme',
      beforeUpdate: function (chart) { themeChart(chart); }
    });
  }

  function refreshCharts() {
    setupCharts();
    if (!window.Chart || !window.Chart.instances) return;
    var inst = window.Chart.instances;
    Object.keys(inst).forEach(function (id) {
      try { inst[id].update(); } catch (e) { /* ignorar */ }
    });
  }

  // 3) Botón
  function label(btn) {
    var light = current() === 'light';
    btn.innerHTML = '<span class="theme-toggle-icon">' + (light ? '🌙' : '☀️') + '</span>' +
                    '<span class="theme-toggle-text">' + (light ? 'Modo Oscuro' : 'Modo Claro') + '</span>';
    btn.setAttribute('aria-label', light ? 'Cambiar a modo oscuro' : 'Cambiar a modo claro');
    btn.title = btn.getAttribute('aria-label');
  }

  function toggle() {
    var next = current() === 'light' ? 'dark' : 'light';
    root.setAttribute('data-theme', next);
    save(next);
    document.querySelectorAll('.theme-toggle').forEach(label);
    refreshCharts();
  }

  function mountButton() {
    if (document.querySelector('.theme-toggle')) return;
    var btn = document.createElement('button');
    btn.type = 'button';
    btn.className = 'theme-toggle';
    btn.addEventListener('click', toggle);
    label(btn);

    var topbar = document.querySelector('.topbar-actions');
    var landingNav = document.querySelector('[data-theme-slot]');
    if (topbar) {
      btn.classList.add('theme-toggle--inline');
      topbar.insertBefore(btn, topbar.firstChild);
    } else if (landingNav) {
      btn.classList.add('theme-toggle--inline');
      landingNav.insertBefore(btn, landingNav.firstChild);
    } else {
      btn.classList.add('theme-toggle--floating');
      document.body.appendChild(btn);
    }
  }

  function init() {
    mountButton();
    setupCharts();
    setTimeout(function () { root.classList.add("theme-ready"); }, 50);
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
  // Por si Chart.js se carga después o las gráficas se crearon antes del plugin
  window.addEventListener('load', refreshCharts);
})();
