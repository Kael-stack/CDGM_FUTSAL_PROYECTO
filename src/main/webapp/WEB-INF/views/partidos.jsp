<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="es"><head><meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1.0"/>
<title>CDGM - Programación de Partidos</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/partidos.css"><link rel="stylesheet" href="${pageContext.request.contextPath}/css/theme.css">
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
        <div class="sidebar-brand"><img src="${pageContext.request.contextPath}/img/logo.png" class="brand-logo"/>
        <div><span class="brand-name">CDGM FUTSAL</span><span class="brand-sub">Gestión de Torneos</span></div></div>
        <nav class="sidebar-nav"><a href="${pageContext.request.contextPath}/dashboard" class="menu-item" id="mi-panel"><span class="menu-icon">🏠</span><span class="menu-label">Panel</span></a><a href="${pageContext.request.contextPath}/torneos" class="menu-item" id="mi-torneos"><span class="menu-icon">🏆</span><span class="menu-label">Organización de Torneos</span></a><a href="${pageContext.request.contextPath}/partidos" class="menu-item active" id="mi-partidos"><span class="menu-icon">📅</span><span class="menu-label">Programación de Partidos</span></a><a href="${pageContext.request.contextPath}/posiciones" class="menu-item" id="mi-posiciones"><span class="menu-icon">📊</span><span class="menu-label">Tabla de Posiciones</span></a></nav>
        <div class="sidebar-footer"><a href="${pageContext.request.contextPath}/logout" class="menu-item" style="text-decoration:none;"><span class="menu-icon">🚪</span><span class="menu-label">Cerrar Sesión</span></a></div>
    </aside>
<header class="topbar">
        <div><div class="topbar-title">Programación de Partidos</div><div class="topbar-sub">Calendario de encuentros y resultados.</div></div>
        <div class="topbar-actions">
            <button class="topbar-btn"><span>🔔</span><span class="notif-badge">3</span></button>
            <button class="topbar-btn">⚙️</button>
            <div class="topbar-avatar">A</div>
        </div>
    </header>
<main class="main-content">

  <div class="page-header-row">
    <div class="page-header">
      <h2>Programación de Partidos</h2>
      <p>Programa los encuentros de cada torneo y registra sus resultados.</p>
    </div>
    <button class="btn btn-primary" id="btnNuevo" onclick="abrirModalActivo()" style="display:none">+ Nuevo Partido</button>
  </div>

  <!-- TAB PARTIDOS -->
  <div class="tab-content active" id="tab-partidos">
    <div class="stats-grid">
      <div class="stat-card"><span class="stat-label">Total Partidos</span><span class="stat-value c-blue" id="par-st1">5</span></div>
      <div class="stat-card"><span class="stat-label">En Vivo</span><span class="stat-value c-green" id="par-st2">1</span></div>
      <div class="stat-card"><span class="stat-label">Programados</span><span class="stat-value c-yellow" id="par-st3">2</span></div>
      <div class="stat-card"><span class="stat-label">Finalizados</span><span class="stat-value c-red" id="par-st4">2</span></div>
    </div>
    <div class="filtros">
      <input class="search-box" id="par-bus" placeholder="🔍 Buscar por equipo o torneo..." oninput="filtrarPar()"/>
      <select class="filter-select" id="par-fEst" onchange="filtrarPar()">
        <option value="">Todos los estados</option>
        <option>Programado</option><option>En Vivo</option>
        <option>Finalizado</option><option>Suspendido</option><option>Cancelado</option>
      </select>
    </div>
    <div class="card">
      <div class="card-head"><h3>Lista de Partidos</h3><span id="par-cnt">5 partidos</span></div>
      <table>
        <thead><tr><th>ID</th><th>Local</th><th>Marcador</th><th>Visitante</th><th>Fecha / Hora</th><th>Cancha</th><th>Árbitro</th><th>Estado</th><th>Acciones</th></tr></thead>
        <tbody id="par-tbl"></tbody>
      </table>
    </div>
  </div>

</main>
</div>

<!-- MODAL PARTIDO -->
<div class="modal-overlay" id="modalPar">
<div class="modal">
  <div class="modal-head">
    <div><h2 id="par-mTit">➕ Nuevo Partido</h2><p>Programa un nuevo encuentro en el torneo.</p></div>
    <button class="modal-close" onclick="cerrarModal('modalPar')">✕</button>
  </div>
  <div class="modal-body">
    <div class="form-grid" style="grid-template-columns:1fr">
      <div class="form-group"><label>Torneo (id_torneo)</label>
        <select class="form-select" id="par-fTor"><option value="">Seleccione torneo...</option><option>Apertura 2026</option><option>Clausura 2026</option></select>
      </div>
    </div>
    <div class="form-grid">
      <div class="form-group"><label>Equipo local</label>
        <select class="form-select" id="par-fLocal"><option value="">Seleccione...</option><option>Halcones FC</option><option>Tigres</option><option>Rayos</option><option>Leones</option><option>Cóndores</option><option>Lobos</option></select>
      </div>
      <div class="form-group"><label>Equipo visitante</label>
        <select class="form-select" id="par-fVisit"><option value="">Seleccione...</option><option>Halcones FC</option><option>Tigres</option><option>Rayos</option><option>Leones</option><option>Cóndores</option><option>Lobos</option></select>
      </div>
    </div>
    <div class="form-grid">
      <div class="form-group"><label>Fecha</label><input class="form-input" id="par-fFecha" type="date"/></div>
      <div class="form-group"><label>Hora</label><input class="form-input" id="par-fHora" type="time"/></div>
    </div>
    <div class="form-grid">
      <div class="form-group"><label>Cancha</label>
        <select class="form-select" id="par-fCancha"><option value="">Seleccione...</option><option>Cancha Norte</option><option>Cancha Sur</option><option>Cancha Central</option><option>Coliseo CDGM</option></select>
      </div>
      <div class="form-group"><label>Árbitro</label>
        <select class="form-select" id="par-fArb"><option value="">Seleccione...</option><option>Pedro Gil</option><option>Sandra Mora</option><option>Claudia Ríos</option></select>
      </div>
    </div>
    <div class="form-grid">
      <div class="form-group"><label>Goles local</label><input class="form-input" id="par-fGL" type="number" value="0" min="0"/></div>
      <div class="form-group"><label>Goles visitante</label><input class="form-input" id="par-fGV" type="number" value="0" min="0"/></div>
    </div>
    <div class="form-grid" style="grid-template-columns:1fr">
      <div class="form-group"><label>Estado</label>
        <select class="form-select" id="par-fEst2">
          <option value="Programado">📋 Programado</option><option value="En Vivo">🔴 En Vivo</option>
          <option value="Finalizado">✅ Finalizado</option><option value="Suspendido">⚠️ Suspendido</option><option value="Cancelado">❌ Cancelado</option>
        </select>
      </div>
    </div>
  </div>
  <div class="modal-foot">
    <button class="btn-cancel" onclick="cerrarModal('modalPar')">Cancelar</button>
    <button class="btn-save" onclick="guardarPar()">Guardar Partido</button>
  </div>
</div></div>

<!-- MODAL ELIMINAR -->
<div class="modal-overlay" id="modalDel">
<div class="modal m-danger" style="max-width:420px;">
  <div class="modal-head"><div><h2 style="color:var(--red)">🗑️ Eliminar</h2><p id="delMsg">¿Seguro?</p></div>
  <button class="modal-close" onclick="cerrarModal('modalDel')">✕</button></div>
  <div class="modal-foot"><button class="btn-cancel" onclick="cerrarModal('modalDel')">Cancelar</button><button class="btn-danger" onclick="confirmarDel()">Sí, eliminar</button></div>
</div></div>

<div class="toast" id="toast"></div>
<script>

function cerrarModal(id){document.getElementById(id).classList.remove('show');}
function mostrarToast(msg,err=false){const t=document.getElementById('toast');t.textContent=msg;t.className='toast show'+(err?' error':'');setTimeout(()=>t.className='toast',3000);}
// ====== PARTIDOS ======
// Taller 2: los datos vienen de MySQL (GET /api/partidos, /api/canchas, /api/arbitros). _raw = fila original de la API.
const BPE={Programado:'b-programado','En Vivo':'b-encurso',Finalizado:'b-finalizado',Suspendido:'b-suspendido',Cancelado:'b-cancelado'};
let partidos=[];
let parEdit=false,parId=null;
function parStats(){document.getElementById('par-st1').textContent=partidos.length;document.getElementById('par-st2').textContent=partidos.filter(d=>d.estado==='En Vivo').length;document.getElementById('par-st3').textContent=partidos.filter(d=>d.estado==='Programado').length;document.getElementById('par-st4').textContent=partidos.filter(d=>d.estado==='Finalizado').length;}
function renderPar(lst){
  document.getElementById('par-tbl').innerHTML=lst.map(d=>`<tr>
    <td class="c-muted">\${d.id}</td>
    <td><b>\${d.local}</b></td>
    <td><div class="marcador"><span class="score">\${d.gl}</span><span class="vs">vs</span><span class="score">\${d.gv}</span></div></td>
    <td><b>\${d.visitante}</b></td>
    <td class="c-muted">\${d.fecha} \${d.hora}</td>
    <td class="c-muted" style="font-size:12px">\${d.cancha}</td>
    <td class="c-muted" style="font-size:12px">\${d.arbitro}</td>
    <td><span class="badge \${BPE[d.estado]}">\${d.estado}</span></td>
    <td><div class="action-btns">
      <button class="btn-edit" onclick="abrirPar('editar','\${d.id}')">✏️</button>
      <button class="btn-del" onclick="abrirDel('par','\${d.id}')">🗑️</button>
    </div></td></tr>`).join('');
  document.getElementById('par-cnt').textContent=lst.length+' partidos';parStats();
}
function filtrarPar(){const t=document.getElementById('par-bus').value.toLowerCase();const e=document.getElementById('par-fEst').value;renderPar(partidos.filter(d=>(d._raw.nomEquipoLocal.toLowerCase().includes(t)||d._raw.nomEquipoVisitante.toLowerCase().includes(t)||d._raw.nomTorneo.toLowerCase().includes(t))&&(e===''||d.estado===e)));}
async function cargarPartidos(){
  const r=await api('partidos');
  if(!r.exito){mostrarErrorApi(r);return;}
  partidos=r.datos.map(x=>({id:codigo('P',x.idPartido),torneo:esc(x.nomTorneo),local:esc(x.nomEquipoLocal),visitante:esc(x.nomEquipoVisitante),
    gl:x.golesLocal,gv:x.golesVisitante,fecha:fechaCorta(x.fechaPartido),hora:esc(x.horaPartido),cancha:esc(x.nomCancha||'—'),
    arbitro:esc(x.nomArbitro||'—'),estado:x.estadoPartido,_raw:x}));
  filtrarPar();
}
function abrirPar(modo,id=null){
  parEdit=modo==='editar';parId=id;
  ['par-fTor','par-fLocal','par-fVisit','par-fCancha','par-fArb'].forEach(x=>ponerValor(x,''));
  ponerValor('par-fGL',0);ponerValor('par-fGV',0);ponerValor('par-fEst2','Programado');
  ponerValor('par-fFecha',hoyIso());ponerValor('par-fHora','18:00');
  if(parEdit&&id){const d=partidos.find(x=>x.id===id);if(d){const p=d._raw;document.getElementById('par-mTit').textContent='✏️ Editar Partido';
    ponerValor('par-fTor',p.idTorneo);ponerValor('par-fLocal',p.idEquipoLocal);ponerValor('par-fVisit',p.idEquipoVisitante);
    ponerValor('par-fCancha',p.idCancha);ponerValor('par-fArb',p.idArbitro);ponerValor('par-fGL',p.golesLocal);ponerValor('par-fGV',p.golesVisitante);
    ponerValor('par-fFecha',p.fechaPartido);ponerValor('par-fHora',p.horaPartido);ponerValor('par-fEst2',p.estadoPartido);}}
  else{document.getElementById('par-mTit').textContent='➕ Nuevo Partido';}
  document.getElementById('modalPar').classList.add('show');
}
async function guardarPar(){
  const torneo=valorCampo('par-fTor'),local=valorCampo('par-fLocal'),visitante=valorCampo('par-fVisit');
  if(!torneo||!local||!visitante){mostrarToast('⚠️ Torneo y equipos son obligatorios.',true);return;}
  if(local===visitante){mostrarToast('⚠️ Los equipos no pueden ser iguales.',true);return;}
  const cuerpo={idTorneo:torneo,idEquipoLocal:local,idEquipoVisitante:visitante,fechaPartido:valorCampo('par-fFecha'),
    horaPartido:valorCampo('par-fHora'),idCancha:valorCampo('par-fCancha'),idArbitro:valorCampo('par-fArb'),
    golesLocal:valorCampo('par-fGL'),golesVisitante:valorCampo('par-fGV'),estadoPartido:valorCampo('par-fEst2')};
  const d=parEdit?partidos.find(x=>x.id===parId):null;
  const r=d?await api('partidos/'+d._raw.idPartido,'PUT',cuerpo):await api('partidos','POST',cuerpo);
  if(!r.exito){mostrarErrorApi(r);return;}
  cerrarModal('modalPar');mostrarToast('✅ '+r.mensaje);cargarPartidos();
}
// ====== CATÁLOGOS (solo consulta): canchas y árbitros para los selects ======
async function cargarCatalogos(){
  const [canchas,arbitros]=await Promise.all([api('canchas'),api('arbitros')]);
  if(canchas.exito)llenarSelect('par-fCancha',canchas.datos,x=>x.idCancha,x=>x.nomCancha,'Sin cancha');
  if(arbitros.exito)llenarSelect('par-fArb',arbitros.datos.filter(a=>a.estadoArbitro==='Activo'),x=>x.idArbitro,x=>x.nomArbitro+' ('+x.nivel+')','Sin árbitro');
}
// ====== ELIMINAR ======
let delId=null;
function abrirDel(tipo,id){
  delId=id;
  const d=partidos.find(x=>x.id===id);
  const nombre=d?d._raw.nomEquipoLocal+' vs '+d._raw.nomEquipoVisitante:'';
  document.getElementById('delMsg').textContent='¿Eliminar "'+nombre+'"? Esta acción no se puede deshacer.';
  document.getElementById('modalDel').classList.add('show');
}
async function confirmarDel(){
  const d=partidos.find(x=>x.id===delId);if(!d)return;
  const r=await api('partidos/'+d._raw.idPartido,'DELETE');
  cerrarModal('modalDel');
  if(!r.exito){mostrarErrorApi(r);return;}
  mostrarToast('🗑️ '+r.mensaje);cargarPartidos();
}
function abrirModalActivo(){ abrirPar('crear'); }
// Init: sesión (permisos) -> torneos, equipos, canchas y árbitros para los selects -> datos
async function iniciar(){
  await cargarSesion();
  aplicarPermiso('tab-partidos','partidos');
  mostrarBotonNuevo('partidos','+ Nuevo Partido');
  const [torneosApi,equiposApi]=await Promise.all([api('torneos'),api('equipos')]);
  if(torneosApi.exito)llenarSelect('par-fTor',torneosApi.datos,x=>x.idTorneo,x=>x.nomTorneo,'Seleccione torneo...');
  if(equiposApi.exito){
    llenarSelect('par-fLocal',equiposApi.datos,x=>x.idEquipo,x=>x.nomEquipo,'Seleccione...');
    llenarSelect('par-fVisit',equiposApi.datos,x=>x.idEquipo,x=>x.nomEquipo,'Seleccione...');
  }
  await cargarCatalogos();
  cargarPartidos();
}
iniciar();
</script>
</body></html>