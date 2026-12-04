<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="es"><head><meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1.0"/>
<title>CDGM - Tabla de Posiciones</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/posiciones.css?v=20261107-neon-charts"><link rel="stylesheet" href="${pageContext.request.contextPath}/css/theme.css">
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
        <nav class="sidebar-nav"><a href="${pageContext.request.contextPath}/dashboard" class="menu-item" id="mi-panel"><span class="menu-icon">🏠</span><span class="menu-label">Panel</span></a><a href="${pageContext.request.contextPath}/torneos" class="menu-item" id="mi-torneos"><span class="menu-icon">🏆</span><span class="menu-label">Organización de Torneos</span></a><a href="${pageContext.request.contextPath}/partidos" class="menu-item" id="mi-partidos"><span class="menu-icon">📅</span><span class="menu-label">Programación de Partidos</span></a><a href="${pageContext.request.contextPath}/posiciones" class="menu-item active" id="mi-posiciones"><span class="menu-icon">📊</span><span class="menu-label">Tabla de Posiciones</span></a></nav>
        <div class="sidebar-footer"><a href="${pageContext.request.contextPath}/logout" class="menu-item" style="text-decoration:none;"><span class="menu-icon">🚪</span><span class="menu-label">Cerrar Sesión</span></a></div>
    </aside>
<header class="topbar">
        <div><div class="topbar-title">Tabla de Posiciones</div><div class="topbar-sub">Clasificación de los equipos por torneo.</div></div>
        <div class="topbar-actions">
            <button class="topbar-btn"><span>🔔</span><span class="notif-badge">3</span></button>
            <button class="topbar-btn">⚙️</button>
            <div class="topbar-avatar">A</div>
        </div>
    </header>
<main class="main-content">

  <div class="page-header-row">
    <div class="page-header">
      <h2>Tabla de Posiciones</h2>
      <p>Se calcula sola con los resultados de los partidos finalizados (3 pts victoria, 1 empate).</p>
    </div>
  </div>

  <!-- POSICIONES (solo lectura: vista v_tabla_posiciones) -->
  <div class="tab-content active" id="tab-posiciones">
    <div class="filtros">
      <select class="filter-select" id="pos-fTor" onchange="filtrarPos()" style="min-width:250px">
        <option value="">Cargando torneos...</option>
      </select>
    </div>

    <!-- Top 3 -->
    <div class="card">
      <div class="card-head"><h3>🏆 Top 3 — Equipos</h3></div>
      <div style="padding:20px;display:flex;justify-content:space-around;align-items:flex-end;gap:12px" id="pos-top3"></div>
    </div>

    <div class="card chart-card compact-chart-card compact-chart-card-posiciones">
      <div class="card-head"><h3>Puntos por equipo</h3><span id="pos-chart-tournament">Apertura 2026</span></div>
      <div class="compact-chart-canvas-wrap"><canvas id="pos-chart" aria-label="Gráfica de puntos por equipo"></canvas><p class="compact-chart-error" hidden>No se pudo cargar Chart.js. Revisa tu conexión a internet.</p></div>
    </div>

    <div class="card">
      <div class="card-head"><h3>Tabla de Posiciones</h3><span id="pos-jornada">Jornada 5</span></div>
      <table>
        <thead><tr><th>Pos</th><th>Equipo</th><th>PJ</th><th>G</th><th>E</th><th>P</th><th>GF</th><th>GC</th><th>DG</th><th>Pts</th></tr></thead>
        <tbody id="pos-tbl"></tbody>
      </table>
    </div>
  </div>

</main>
</div>

<div class="toast" id="toast"></div>
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.7/dist/chart.umd.min.js"></script>
<script>
function mostrarToast(msg,err=false){const t=document.getElementById('toast');t.textContent=msg;t.className='toast show'+(err?' error':'');setTimeout(()=>t.className='toast',3000);}

// ====== GRÁFICA (Chart.js) ======
let posPointsChart=null;
const chartTeamColors=['#2979FF','#00C853','#FFD740','#EA80FC','#26C6DA','#FF7043','#8BC34A','#AB47BC'];
const chartGridColor='rgba(137, 160, 195, 0.14)';
const chartTextColor='#C5D2E5';
const barValueLabels={
  id:'barValueLabels',
  afterDatasetsDraw(chart){
    const {ctx}=chart;
    ctx.save();
    ctx.font='600 12px Arial';
    ctx.textAlign='center';
    ctx.textBaseline='bottom';
    ctx.fillStyle='#F4F7FC';
    chart.data.datasets.forEach(function(dataset,datasetIndex){
      const meta=chart.getDatasetMeta(datasetIndex);
      meta.data.forEach(function(bar,index){
        if(meta.hidden||!chart.getDataVisibility(index))return;
        const value=dataset.data[index];
        if(value===null||value===undefined)return;
        const point=bar.getProps(['x','y'],true);
          if(chart.options.indexAxis==='y'){
            ctx.textAlign='left';
            ctx.textBaseline='middle';
            ctx.fillText(String(value),point.x+8,point.y);
          }else{
            ctx.textAlign='center';
            ctx.textBaseline='bottom';
            ctx.fillText(String(value),point.x,point.y-6);
          }
      });
    });
    ctx.restore();
  }
};
const neonBarGlow={
  id:'neonBarGlow',
  beforeDatasetDraw(chart,args){
    const dataset=chart.data.datasets[args.index];
    chart.ctx.save();
    chart.ctx.shadowColor=dataset.glowColor||'rgba(41,121,255,.6)';
    chart.ctx.shadowBlur=16;
    chart.ctx.shadowOffsetX=0;
    chart.ctx.shadowOffsetY=0;
  },
  afterDatasetDraw(chart){
    chart.ctx.restore();
  }
};
const teamNeonPalettes=[
  ['#51D5FF','#145BFA'],['#40F5A0','#008C57'],['#FFF078','#C98118'],
  ['#D384FF','#7028D8'],['#52E9ED','#087DAB'],['#FF6BCB','#A71F76'],
  ['#B0FF6B','#4E9F1D'],['#FF996B','#BA3C30']
];
const minuteNeonPalettes=[
  ['#51D5FF','#145BFA'],['#40F5A0','#008C57'],
  ['#FFF078','#C98118'],['#D384FF','#7028D8']
];
function neonBarBackground(context){
  const chart=context.chart;
  const palettes=context.dataset.neonPalettes||teamNeonPalettes;
  const palette=palettes[context.dataIndex%palettes.length]||teamNeonPalettes[0];
  const area=chart.chartArea;
  if(!area)return palette[0];
  const gradient=chart.options.indexAxis==='y'
    ?chart.ctx.createLinearGradient(area.left,0,area.right,0)
    :chart.ctx.createLinearGradient(0,area.bottom,0,area.top);
  gradient.addColorStop(0,palette[1]);
  gradient.addColorStop(1,palette[0]);
  return gradient;
}
function neonBarBorder(context){
  const palettes=context.dataset.neonPalettes||teamNeonPalettes;
  return (palettes[context.dataIndex%palettes.length]||teamNeonPalettes[0])[0];
}
const doughnutCenterLabel={
  id:'doughnutCenterLabel',
  afterDraw(chart){
    if(chart.config.type!=='doughnut')return;
    const {ctx,chartArea}=chart;
    if(!chartArea)return;
    const x=(chartArea.left+chartArea.right)/2;
    const y=(chartArea.top+chartArea.bottom)/2;
    ctx.save();
    ctx.textAlign='center';
    ctx.textBaseline='middle';
    ctx.fillStyle='#F4F7FC';
    ctx.font='700 26px Arial';
    ctx.fillText(String(chart.$totalGoals||0),x,y-8);
    ctx.fillStyle=chartTextColor;
    ctx.font='12px Arial';
    ctx.fillText('goles',x,y+15);
    ctx.restore();
  }
};

const chartTooltipOptions={
  backgroundColor:'#101b2d',
  borderColor:'rgba(41,121,255,.55)',
  borderWidth:1,
  titleColor:'#fff',
  bodyColor:'#D8E4F5',
  padding:12
};
function createMetricBarChart(canvas,labels,values,colors,label,indexAxis='x'){
  return new Chart(canvas,{
    type:'bar',
    data:{labels,datasets:[{
      label,
      data:values,
      neonPalettes:colors,
      backgroundColor:neonBarBackground,
      borderColor:neonBarBorder,
      borderWidth:1,
      borderRadius:8,
      borderSkipped:false,
      maxBarThickness:indexAxis==='y'?30:58,
      glowColor:colors[0]?.[0]||'#51D5FF'
    }]},
    plugins:[barValueLabels,neonBarGlow],
    options:{
      indexAxis,
      responsive:true,
      maintainAspectRatio:false,
      animation:{duration:750,easing:'easeOutQuart'},
      layout:{padding:indexAxis==='y'?{top:8,right:28,bottom:8}:{top:22,right:12}},
      plugins:{
        legend:{display:false},
        tooltip:{...chartTooltipOptions,callbacks:{label:function(context){
          const value=Number(context.raw)||0;
          const total=context.dataset.data.reduce((sum,item)=>sum+(Number(item)||0),0);
          const percentage=total?((value/total)*100).toFixed(1):'0.0';
          return label+': '+value+' ('+percentage+'% del total)';
        }}}
      },
      scales:indexAxis==='y'?{
        x:{beginAtZero:true,grace:'15%',ticks:{color:chartTextColor,precision:0,stepSize:1},grid:{color:chartGridColor},border:{display:false}},
        y:{ticks:{color:chartTextColor},grid:{display:false},border:{color:chartGridColor}}
      }:{
        x:{ticks:{color:chartTextColor,maxRotation:0,autoSkip:false},grid:{display:false},border:{color:chartGridColor}},
        y:{beginAtZero:true,grace:'20%',ticks:{color:chartTextColor,precision:0,stepSize:1},grid:{color:chartGridColor},border:{display:false}}
      }
    }
  });
}

// ====== POSICIONES ======
// Tabla de posiciones: { 'Apertura 2026': [{eq,pj,g,e,p,gf,gc}, ...], ... } armada con GET /api/consultas/posiciones
let posData={};
async function cargarPosiciones(torneos){
  const r=await api('consultas/posiciones');
  if(!r.exito){mostrarErrorApi(r);return;}
  posData={};
  r.datos.forEach(x=>{(posData[x.nomTorneo]=posData[x.nomTorneo]||[]).push({eq:esc(x.nomEquipo),pj:Number(x.pj),g:Number(x.g),e:Number(x.e),p:Number(x.p),gf:Number(x.gf),gc:Number(x.gc)});});
  // primero los torneos con partidos finalizados; luego los demás
  const nombres=Object.keys(posData).concat(torneos.map(t=>t.nomTorneo).filter(n=>!posData[n]));
  llenarSelect('pos-fTor',nombres,n=>n,n=>n+(posData[n]?'':' (sin partidos finalizados)'));
}
function renderPos(){
  const tor=document.getElementById('pos-fTor').value;
  const data=(posData[tor]||[]).map(d=>{const dg=d.gf-d.gc;const pts=d.g*3+d.e;return{...d,dg,pts};}).sort((a,b)=>b.pts-a.pts||b.dg-a.dg||b.gf-a.gf);
  document.getElementById('pos-chart-tournament').textContent=tor;
  document.getElementById('pos-jornada').textContent=data.length?'Jornada '+Math.max(...data.map(d=>d.pj)):'Sin partidos finalizados';
  updatePosChart(data);
  
  // Top 3
  const medals=['m-1','m-2','m-3'];
  document.getElementById('pos-top3').innerHTML=data.slice(0,3).map((d,i)=>`
    <div style="text-align:center;flex:1">
      <div class="pos-medal \${medals[i]||'m-n'}" style="margin:0 auto 8px">\${i+1}</div>
      <div style="color:#fff;font-weight:700;font-size:13px">\${d.eq}</div>
      <div style="color:var(--accent);font-weight:800;font-size:18px;margin-top:4px">\${d.pts} pts</div>
    </div>`).join('');

  document.getElementById('pos-tbl').innerHTML=data.map((d,i)=>`<tr>
    <td><span class="pos-medal \${i<3?medals[i]:'m-n'}" style="display:inline-flex">\${i+1}</span></td>
    <td><b>\${d.eq}</b></td>
    <td class="c-muted">\${d.pj}</td><td class="c-green fw7">\${d.g}</td>
    <td class="c-muted">\${d.e}</td><td class="c-red">\${d.p}</td>
    <td class="c-muted">\${d.gf}</td><td class="c-muted">\${d.gc}</td>
    <td style="color:\${d.dg>=0?'var(--green)':'var(--red)'};font-weight:700">\${d.dg>=0?'+':''}\${d.dg}</td>
    <td style="color:var(--accent);font-weight:800;font-size:15px">\${d.pts}</td>
  </tr>`).join('');
}
function updatePosChart(teams){
  const canvas=document.getElementById('pos-chart');
  const error=document.querySelector('.compact-chart-card-posiciones .compact-chart-error');
  if(typeof Chart==='undefined'){
    error.hidden=false;
    return;
  }
  error.hidden=true;
  const labels=teams.map(team=>team.eq);
  const values=teams.map(team=>team.pts);
  const palettes=labels.map((_,index)=>[
    ['#51EBC1','#087C80'],['#9B8CFF','#4B36B8'],['#51D5FF','#145BFA'],
    ['#FF6BCB','#A71F76'],['#FFF078','#C98118'],['#40F5A0','#008C57']
  ][index%6]);
  if(!posPointsChart)posPointsChart=createMetricBarChart(canvas,labels,values,palettes,'Puntos','y');
  else{
    posPointsChart.data.labels=labels;
    posPointsChart.data.datasets[0].data=values;
    posPointsChart.data.datasets[0].neonPalettes=palettes;
    posPointsChart.data.datasets[0].glowColor=palettes[0]?.[0]||'#51D5FF';
    posPointsChart.update();
  }
}
function filtrarPos(){renderPos();}

// Init: sesión -> torneos para el filtro -> tabla de posiciones
async function iniciar(){
  await cargarSesion();
  const torneos=await api('torneos');
  await cargarPosiciones(torneos.exito?torneos.datos:[]);
  renderPos();
}
iniciar();
</script>
</body></html>
