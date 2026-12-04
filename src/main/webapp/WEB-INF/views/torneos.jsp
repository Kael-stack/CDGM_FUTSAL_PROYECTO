<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="es"><head><meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1.0"/>
<title>CDGM - Organización de Torneos</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/torneos.css"><link rel="stylesheet" href="${pageContext.request.contextPath}/css/theme.css">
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
        <nav class="sidebar-nav"><a href="${pageContext.request.contextPath}/dashboard" class="menu-item" id="mi-panel"><span class="menu-icon">🏠</span><span class="menu-label">Panel</span></a><a href="${pageContext.request.contextPath}/torneos" class="menu-item active" id="mi-torneos"><span class="menu-icon">🏆</span><span class="menu-label">Organización de Torneos</span></a><a href="${pageContext.request.contextPath}/partidos" class="menu-item" id="mi-partidos"><span class="menu-icon">📅</span><span class="menu-label">Programación de Partidos</span></a><a href="${pageContext.request.contextPath}/posiciones" class="menu-item" id="mi-posiciones"><span class="menu-icon">📊</span><span class="menu-label">Tabla de Posiciones</span></a></nav>
        <div class="sidebar-footer"><a href="${pageContext.request.contextPath}/logout" class="menu-item" style="text-decoration:none;"><span class="menu-icon">🚪</span><span class="menu-label">Cerrar Sesión</span></a></div>
    </aside>
<header class="topbar">
        <div><div class="topbar-title">Organización de Torneos</div><div class="topbar-sub">Administra torneos, formatos, fechas y cupos.</div></div>
        <div class="topbar-actions">
            <button class="topbar-btn"><span>🔔</span><span class="notif-badge">3</span></button>
            <button class="topbar-btn">⚙️</button>
            <div class="topbar-avatar">A</div>
        </div>
    </header>
<main class="main-content">

  <div class="page-header-row">
    <div class="page-header">
      <h2>Organización de Torneos</h2>
      <p>Crea y administra los torneos del club.</p>
    </div>
    <button class="btn btn-primary" id="btnNuevo" onclick="abrirModalActivo()" style="display:none">+ Nuevo Torneo</button>
  </div>

  <!-- TAB TORNEOS -->
  <div class="tab-content active" id="tab-torneos">
    <div class="stats-grid">
      <div class="stat-card"><span class="stat-label">Total Torneos</span><span class="stat-value c-blue" id="tor-st1">4</span></div>
      <div class="stat-card"><span class="stat-label">En Curso</span><span class="stat-value c-green" id="tor-st2">1</span></div>
      <div class="stat-card"><span class="stat-label">Planificados</span><span class="stat-value c-yellow" id="tor-st3">2</span></div>
      <div class="stat-card"><span class="stat-label">Finalizados</span><span class="stat-value c-red" id="tor-st4">1</span></div>
    </div>
    <div class="filtros">
      <input class="search-box" id="tor-bus" placeholder="🔍 Buscar torneo..." oninput="filtrarTor()"/>
      <select class="filter-select" id="tor-fEst" onchange="filtrarTor()">
        <option value="">Todos los estados</option>
        <option>Planificado</option><option>Inscripciones</option>
        <option>En curso</option><option>Finalizado</option><option>Cancelado</option>
      </select>
    </div>
    <div class="card" id="zona-torneos">
      <div class="card-head"><h3>Lista de Torneos</h3><span id="tor-cnt">4 torneos</span></div>
      <table>
        <thead><tr><th>Torneo</th><th>Organizador</th><th>F. Inicio</th><th>F. Fin</th><th>Formato</th><th>Cupo</th><th>Estado</th><th>Acciones</th></tr></thead>
        <tbody id="tor-tbl"></tbody>
      </table>
    </div>
  </div>

</main>
</div>

<!-- MODAL TORNEO -->
<div class="modal-overlay" id="modalTor">
<div class="modal">
  <div class="modal-head">
    <div><h2 id="tor-mTit">➕ Nuevo Torneo</h2><p id="tor-mSub">Completa la información del torneo.</p></div>
    <button class="modal-close" onclick="cerrarModal('modalTor')">✕</button>
  </div>
  <div class="modal-body">
    <div class="form-grid" style="grid-template-columns:1fr">
      <div class="form-group"><label>Nombre del torneo (nom_torneo)</label><small>Requerido</small><input class="form-input" id="tor-fNom" placeholder="Ej: Apertura 2026"/></div>
    </div>
    <div class="form-grid">
      <div class="form-group"><label>Organizador (id_organizador)</label><select class="form-select" id="tor-fOrg"><option value="">Sin organizador</option></select></div>
      <div class="form-group"><label>Formato (formato_torneo)</label>
        <select class="form-select" id="tor-fFormato">
          <option value="Liga">Liga (todos contra todos)</option>
          <option value="Eliminación directa">Eliminación directa</option>
          <option value="Grupos + Eliminación">Grupos + Eliminación</option>
        </select>
      </div>
    </div>
    <div class="form-grid">
      <div class="form-group"><label>Fecha inicio</label><input class="form-input" id="tor-fInicio" type="date"/></div>
      <div class="form-group"><label>Fecha fin</label><input class="form-input" id="tor-fFin" type="date"/></div>
    </div>
    <div class="form-grid">
      <div class="form-group"><label>Cupo máximo equipos</label><input class="form-input" id="tor-fCupo" type="number" placeholder="16" min="2"/></div>
      <div class="form-group"><label>Estado (estado_torneo)</label>
        <select class="form-select" id="tor-fEstF">
          <option value="Planificado">📋 Planificado</option>
          <option value="Inscripciones">📝 Inscripciones abiertas</option>
          <option value="En curso">🟢 En curso</option>
          <option value="Finalizado">✅ Finalizado</option>
          <option value="Cancelado">❌ Cancelado</option>
        </select>
      </div>
    </div>
    <div class="form-grid" style="grid-template-columns:1fr">
      <div class="form-group"><label>Reglamento / Descripción</label><textarea class="form-textarea" id="tor-fDesc" placeholder="Descripción del torneo..."></textarea></div>
    </div>
  </div>
  <div class="modal-foot">
    <button class="btn-cancel" onclick="cerrarModal('modalTor')">Cancelar</button>
    <button class="btn-save" onclick="guardarTor()">Guardar Torneo</button>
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
// ====== TORNEOS ======
// Taller 2: los datos vienen de MySQL (GET /api/torneos y /api/inscripciones). _raw = fila original de la API.
const BTE={Planificado:'b-planificado',Inscripciones:'b-inscripciones','En curso':'b-encurso',Finalizado:'b-finalizado',Cancelado:'b-cancelado'};
let torneos=[];
let torEdit=false,torId=null;
function torStats(){
  document.getElementById('tor-st1').textContent=torneos.length;
  document.getElementById('tor-st2').textContent=torneos.filter(d=>d.estado==='En curso').length;
  document.getElementById('tor-st3').textContent=torneos.filter(d=>d.estado==='Planificado'||d.estado==='Inscripciones').length;
  document.getElementById('tor-st4').textContent=torneos.filter(d=>d.estado==='Finalizado').length;
}
function renderTor(lst){
  document.getElementById('tor-tbl').innerHTML=lst.map(d=>`<tr>
    <td><div style="font-weight:600">\${d.nom}</div><div style="color:var(--muted);font-size:11px">\${d.id}</div></td>
    <td class="c-muted">\${d.org}</td><td class="c-muted">\${d.inicio}</td><td class="c-muted">\${d.fin}</td>
    <td style="color:var(--muted);font-size:12px">\${d.formato}</td>
    <td style="color:var(--accent);font-weight:700">\${d.inscritos}/\${d.cupo}</td>
    <td><span class="badge \${BTE[d.estado]||'b-planificado'}">\${d.estado}</span></td>
    <td><div class="action-btns">
      <button class="btn-edit" onclick="abrirTor('editar','\${d.id}')">✏️ Editar</button>
      <button class="btn-del" onclick="abrirDel('tor','\${d.id}')">🗑️</button>
    </div></td></tr>`).join('');
  document.getElementById('tor-cnt').textContent=lst.length+' torneos';torStats();
}
function filtrarTor(){
  const t=document.getElementById('tor-bus').value.toLowerCase();
  const e=document.getElementById('tor-fEst').value;
  renderTor(torneos.filter(d=>d._raw.nomTorneo.toLowerCase().includes(t)&&(e===''||d.estado===e)));
}
async function cargarTorneos(){
  const r=await api('torneos');
  if(!r.exito){mostrarErrorApi(r);return;}
  torneos=r.datos.map(x=>({id:codigo('T',x.idTorneo),nom:esc(x.nomTorneo),org:esc(x.nomOrganizador||'—'),inicio:fechaCorta(x.fechaInicio),
    fin:fechaCorta(x.fechaFin),formato:esc(x.formatoTorneo),cupo:x.cupoMaximo,inscritos:x.totalInscritos,estado:x.estadoTorneo,_raw:x}));
  filtrarTor();
}
function abrirTor(modo,id=null){
  torEdit=modo==='editar';torId=id;
  ['tor-fNom','tor-fOrg','tor-fDesc','tor-fCupo','tor-fFin'].forEach(x=>ponerValor(x,''));
  ponerValor('tor-fEstF','Planificado');ponerValor('tor-fFormato','Liga');ponerValor('tor-fInicio',hoyIso());
  if(torEdit&&id){const d=torneos.find(x=>x.id===id);if(d){const t=d._raw;document.getElementById('tor-mTit').textContent='✏️ Editar Torneo';
    ponerValor('tor-fNom',t.nomTorneo);ponerValor('tor-fOrg',t.idOrganizador);ponerValor('tor-fFormato',t.formatoTorneo);
    ponerValor('tor-fInicio',t.fechaInicio);ponerValor('tor-fFin',t.fechaFin);ponerValor('tor-fCupo',t.cupoMaximo);
    ponerValor('tor-fEstF',t.estadoTorneo);ponerValor('tor-fDesc',t.reglamento);}}
  else{document.getElementById('tor-mTit').textContent='➕ Nuevo Torneo';}
  document.getElementById('modalTor').classList.add('show');
}
async function guardarTor(){
  const nom=valorCampo('tor-fNom');
  if(!nom){mostrarToast('⚠️ El nombre es obligatorio.',true);return;}
  const cuerpo={nomTorneo:nom,idOrganizador:valorCampo('tor-fOrg'),formatoTorneo:valorCampo('tor-fFormato'),fechaInicio:valorCampo('tor-fInicio'),
    fechaFin:valorCampo('tor-fFin'),cupoMaximo:valorCampo('tor-fCupo'),estadoTorneo:valorCampo('tor-fEstF'),reglamento:valorCampo('tor-fDesc')};
  const d=torEdit?torneos.find(x=>x.id===torId):null;
  const r=d?await api('torneos/'+d._raw.idTorneo,'PUT',cuerpo):await api('torneos','POST',cuerpo);
  if(!r.exito){mostrarErrorApi(r);return;}
  cerrarModal('modalTor');mostrarToast('✅ '+r.mensaje);cargarTorneos();
}
// ====== ELIMINAR ======
let delId=null;
function abrirDel(tipo,id){
  delId=id;
  const d=torneos.find(x=>x.id===id);
  document.getElementById('delMsg').textContent='¿Eliminar "'+(d?d._raw.nomTorneo:'')+'"? Esta acción no se puede deshacer. También se borran sus partidos e inscripciones.';
  document.getElementById('modalDel').classList.add('show');
}
async function confirmarDel(){
  const d=torneos.find(x=>x.id===delId);
  if(!d)return;
  const r=await api('torneos/'+d._raw.idTorneo,'DELETE');
  cerrarModal('modalDel');
  if(!r.exito){mostrarErrorApi(r);return;}
  mostrarToast('🗑️ '+r.mensaje);cargarTorneos();
}
function abrirModalActivo(){ abrirTor('crear'); }
// Init: sesión (permisos) -> usuarios para el select de organizador -> datos
async function iniciar(){
  await cargarSesion();
  aplicarPermiso('zona-torneos','torneos');
  mostrarBotonNuevo('torneos','+ Nuevo Torneo');
  const usuarios=await api('usuarios');
  if(usuarios.exito){
    const activos=usuarios.datos.filter(u=>u.estadoUsuario==='Activo');
    llenarSelect('tor-fOrg',activos.filter(u=>u.nomRol==='Organizador'||u.nomRol==='Administrador'),x=>x.idUsuario,x=>x.nomUsuario+' ('+x.nomRol+')','Sin organizador');
  }
  cargarTorneos();
}
iniciar();
</script>
</body></html>