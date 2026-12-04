<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="es"><head><meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1.0"/>
<title>CDGM - Panel</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard.css?v=20261107-neon-charts">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/theme.css">
<meta name="ctx" content="${pageContext.request.contextPath}"/>
<script src="${pageContext.request.contextPath}/js/theme.js"></script>
<script src="${pageContext.request.contextPath}/js/futsal-api.js"></script>
</head><body>
<svg class="fondo-svg" viewBox="0 0 1440 900" xmlns="http://www.w3.org/2000/svg">
  <defs><radialGradient id="gc" cx="50%" cy="50%" r="60%"><stop offset="0%" stop-color="#2979FF" stop-opacity="0.04"/><stop offset="100%" stop-color="#0A0F1C" stop-opacity="0"/></radialGradient></defs>
  <rect width="1440" height="900" fill="url(#gc)"/>
  <g opacity="0.06" stroke="#2979FF" fill="none" stroke-linecap="round">
    <rect x="60" y="80" width="1320" height="740" stroke-width="3"/>
    <line x1="720" y1="80" x2="720" y2="820" stroke-width="2"/>
    <circle cx="720" cy="450" r="110" stroke-width="2"/>
    <circle cx="720" cy="450" r="5" fill="#2979FF" stroke="none"/>
    <rect x="60" y="290" width="250" height="320" stroke-width="2"/>
    <rect x="60" y="360" width="100" height="180" stroke-width="1.5"/>
    <rect x="1130" y="290" width="250" height="320" stroke-width="2"/>
    <rect x="1280" y="360" width="100" height="180" stroke-width="1.5"/>
    <rect x="0" y="360" width="60" height="180" stroke-width="4"/>
    <line x1="15" y1="360" x2="15" y2="540" stroke-width="1" stroke-dasharray="5,4"/>
    <line x1="30" y1="360" x2="30" y2="540" stroke-width="1" stroke-dasharray="5,4"/>
    <line x1="45" y1="360" x2="45" y2="540" stroke-width="1" stroke-dasharray="5,4"/>
    <line x1="0" y1="400" x2="60" y2="400" stroke-width="1" stroke-dasharray="5,4"/>
    <line x1="0" y1="440" x2="60" y2="440" stroke-width="1" stroke-dasharray="5,4"/>
    <line x1="0" y1="480" x2="60" y2="480" stroke-width="1" stroke-dasharray="5,4"/>
    <rect x="1380" y="360" width="60" height="180" stroke-width="4"/>
    <line x1="1395" y1="360" x2="1395" y2="540" stroke-width="1" stroke-dasharray="5,4"/>
    <line x1="1410" y1="360" x2="1410" y2="540" stroke-width="1" stroke-dasharray="5,4"/>
    <line x1="1425" y1="360" x2="1425" y2="540" stroke-width="1" stroke-dasharray="5,4"/>
    <line x1="1380" y1="400" x2="1440" y2="400" stroke-width="1" stroke-dasharray="5,4"/>
    <line x1="1380" y1="440" x2="1440" y2="440" stroke-width="1" stroke-dasharray="5,4"/>
    <line x1="1380" y1="480" x2="1440" y2="480" stroke-width="1" stroke-dasharray="5,4"/>
  </g>
</svg>
<div class="app-layout">
<aside class="sidebar">
        <div class="sidebar-brand">
            <img src="${pageContext.request.contextPath}/img/logo.png" class="brand-logo"/>
            <div><span class="brand-name">CDGM FUTSAL</span><span class="brand-sub">Gestión de Torneos</span></div>
        </div>
        <nav class="sidebar-nav"><a href="${pageContext.request.contextPath}/dashboard" class="menu-item active" id="mi-panel"><span class="menu-icon">🏠</span><span class="menu-label">Panel</span></a><a href="${pageContext.request.contextPath}/torneos" class="menu-item" id="mi-torneos"><span class="menu-icon">🏆</span><span class="menu-label">Organización de Torneos</span></a><a href="${pageContext.request.contextPath}/partidos" class="menu-item" id="mi-partidos"><span class="menu-icon">📅</span><span class="menu-label">Programación de Partidos</span></a><a href="${pageContext.request.contextPath}/posiciones" class="menu-item" id="mi-posiciones"><span class="menu-icon">📊</span><span class="menu-label">Tabla de Posiciones</span></a></nav>
        <div class="sidebar-footer">
            <a href="${pageContext.request.contextPath}/logout" class="menu-item" style="text-decoration:none;"><span class="menu-icon">🚪</span><span class="menu-label">Cerrar Sesión</span></a>
        </div>
    </aside>
<header class="topbar">
        <div>
            <div class="topbar-title">Panel de Administración</div>
            <div class="topbar-sub">Métricas en tiempo real y próximos eventos.</div>
        </div>
        <div class="topbar-actions">
            <button class="topbar-btn"><span>🔔</span><span class="notif-badge">3</span></button>
            <button class="topbar-btn">⚙️</button>
            <div class="topbar-avatar">A</div>
        </div>
    </header>
<main class="main-content">

  <div class="page-header">
    <h2>Resumen del Panel</h2>
    <p>Métricas en tiempo real y próximos horarios.</p>
  </div>

  <!-- STATS -->
  <div class="stats-grid">
    <div class="stat-card">
      <span class="stat-label">Total Torneos</span>
      <span class="stat-value c-blue" id="pan-torneos">-</span>
    </div>
    <div class="stat-card">
      <span class="stat-label">Torneos en Curso</span>
      <span class="stat-value c-green" id="pan-encurso">-</span>
      <span class="stat-badge badge-green">EN CURSO</span>
    </div>
    <div class="stat-card">
      <span class="stat-label">Partidos Programados</span>
      <span class="stat-value c-yellow" id="pan-programados">-</span>
    </div>
    <div class="stat-card">
      <span class="stat-label">Partidos Finalizados</span>
      <span class="stat-value c-red" id="pan-finalizados">-</span>
    </div>
  </div>

  <!-- ACCESO RÁPIDO -->
  <div class="acceso-grid">
    <a href="${pageContext.request.contextPath}/torneos" class="acceso-card"><div class="acceso-icon">🏆</div><div class="acceso-label">Organización de Torneos</div></a>
    <a href="${pageContext.request.contextPath}/partidos" class="acceso-card"><div class="acceso-icon">📅</div><div class="acceso-label">Programación de Partidos</div></a>
    <a href="${pageContext.request.contextPath}/posiciones" class="acceso-card"><div class="acceso-icon">📊</div><div class="acceso-label">Tabla de Posiciones</div></a>
  </div>

  <!-- PRÓXIMOS PARTIDOS -->
  <div class="card">
    <div class="card-head"><h3>Próximos Partidos</h3><a href="${pageContext.request.contextPath}/partidos">Ver Todo</a></div>
    <table>
      <thead><tr><th>ID</th><th>Equipos</th><th>Fecha y Hora</th><th>Cancha</th><th>Árbitro</th><th>Estado</th></tr></thead>
      <tbody id="pan-partidos"><tr class="cargando-fila"><td colspan="6">Cargando...</td></tr></tbody>
    </table>
  </div>

</main>
</div>
<script>
// Taller 2: el panel se llena con GET /api/consultas/panel (datos reales de MySQL)
const BADGE_PARTIDO={Programado:'b-programado','En Vivo':'b-encurso',Finalizado:'b-finalizado',Suspendido:'b-suspendido',Cancelado:'b-cancelado'};
function filaVacia(columnas,texto){return '<tr class="cargando-fila"><td colspan="'+columnas+'">'+texto+'</td></tr>';}
async function cargarPanel(){
  await cargarSesion();
  const r=await api('consultas/panel');
  if(!r.exito){document.getElementById('pan-partidos').innerHTML=filaVacia(6,esc(r.mensaje));return;}
  const p=r.datos;
  document.getElementById('pan-torneos').textContent=p.resumen.totalTorneos;
  document.getElementById('pan-encurso').textContent=p.resumen.torneosEnCurso;
  document.getElementById('pan-programados').textContent=p.resumen.partidosProgramados;
  document.getElementById('pan-finalizados').textContent=p.resumen.partidosFinalizados;
  document.getElementById('pan-partidos').innerHTML=p.proximosPartidos.length?p.proximosPartidos.map(x=>'<tr>'
    +'<td class="c-muted">'+codigo('P',x.idPartido)+'</td>'
    +'<td><b>'+esc(x.equipoLocal)+' vs '+esc(x.equipoVisitante)+'</b></td>'
    +'<td class="c-muted">'+fechaCorta(x.fechaPartido)+', '+esc(x.horaPartido)+'</td>'
    +'<td class="c-muted">'+esc(x.nomCancha||'—')+'</td>'
    +'<td class="c-muted">'+esc(x.nomArbitro||'—')+'</td>'
    +'<td><span class="badge '+(BADGE_PARTIDO[x.estadoPartido]||'b-programado')+'">'+esc(x.estadoPartido)+'</span></td></tr>').join(''):filaVacia(6,'No hay partidos programados.');
}
cargarPanel();
</script>
</body></html>