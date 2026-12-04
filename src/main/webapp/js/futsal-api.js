/* =====================================================================
   futsal-api.js  -  Taller 2 · Capa VISTA
   Funciones compartidas por todas las pantallas del dashboard para hablar
   con la API del servidor (los Servlets de controllers/api) usando fetch.

   Toda respuesta del servidor tiene la forma:
       { "exito": true|false, "mensaje": "...", "datos": ... }
   ===================================================================== */

// Ruta base de la aplicación (/cdgm-futsal). La escribe cada JSP en <meta name="ctx">.
const CTX = (document.querySelector('meta[name="ctx"]') || {}).content || '';

// Usuario que inició sesión: { nombre, correo, rol, modulosEditables: [...] }
let SESION = null;

/**
 * Llama a la API.  api('equipos')  ·  api('equipos', 'POST', datos)  ·  api('equipos/3', 'DELETE')
 * NUNCA lanza excepciones: siempre devuelve { exito, codigo, mensaje, datos, errores }.
 */
async function api(ruta, metodo = 'GET', datos = null) {
  const opciones = { method: metodo, headers: { Accept: 'application/json' }, credentials: 'same-origin' };
  if (datos !== null) {
    opciones.headers['Content-Type'] = 'application/json';
    opciones.body = JSON.stringify(datos);
  }
  try {
    const respuesta = await fetch(CTX + '/api/' + ruta, opciones);
    let cuerpo = {};
    try {
      cuerpo = await respuesta.json();
    } catch (errorJson) {
      cuerpo = { exito: false, mensaje: 'El servidor respondió algo inesperado (' + respuesta.status + ').' };
    }
    if (respuesta.status === 401) {          // la sesión terminó: volver al login
      window.location.href = CTX + '/login';
    }
    const errores = (cuerpo.datos && Array.isArray(cuerpo.datos.errores)) ? cuerpo.datos.errores : [];
    return { exito: respuesta.ok && cuerpo.exito === true, codigo: respuesta.status,
             mensaje: cuerpo.mensaje || '', datos: cuerpo.datos, errores: errores };
  } catch (errorRed) {
    return { exito: false, codigo: 0, mensaje: 'No hay conexión con el servidor.', datos: null, errores: [] };
  }
}

/** Lee quién inició sesión y pinta sus iniciales en la barra superior. */
async function cargarSesion() {
  const r = await api('consultas/sesion');
  if (r.exito) {
    SESION = r.datos;
    const avatar = document.querySelector('.topbar-avatar');
    if (avatar) {
      avatar.textContent = iniciales(SESION.nombre);
      avatar.title = SESION.nombre + ' · ' + SESION.rol;
    }
  }
  return SESION;
}

/** ¿El rol del usuario puede crear/editar/eliminar en este módulo? */
function puedeModificar(modulo) {
  return !!SESION && Array.isArray(SESION.modulosEditables) && SESION.modulosEditables.indexOf(modulo) !== -1;
}

/** Si no puede modificar, oculta los botones de editar/eliminar dentro del contenedor (ver theme.css). */
function aplicarPermiso(idContenedor, modulo) {
  const contenedor = document.getElementById(idContenedor);
  if (contenedor) {
    contenedor.toggleAttribute('data-solo-lectura', !puedeModificar(modulo));
  }
}

/** Muestra el botón "+ Nuevo" solo si el rol puede modificar ese módulo. */
function mostrarBotonNuevo(modulo, texto) {
  const boton = document.getElementById('btnNuevo') || document.querySelector('.page-header-row .btn-primary');
  if (!boton) {
    return;
  }
  if (texto !== undefined) {
    boton.textContent = texto;
  }
  boton.style.display = (texto !== '' && puedeModificar(modulo)) ? 'inline-flex' : 'none';
}

/** Mensaje de error de la API: lista de validaciones o el mensaje principal. */
function mostrarErrorApi(r) {
  mostrarToast('⚠️ ' + (r.errores.length ? r.errores.join(' ') : r.mensaje), true);
}

/** Llena un <select> con una lista: llenarSelect('eq-fSede', canchas, c => c.idCancha, c => c.nomCancha, 'Sin sede') */
function llenarSelect(idSelect, lista, valor, texto, textoVacio) {
  const select = document.getElementById(idSelect);
  if (!select) {
    return;
  }
  const opciones = lista.map(function (item) {
    return '<option value="' + esc(valor(item)) + '">' + esc(texto(item)) + '</option>';
  });
  if (textoVacio !== undefined) {
    opciones.unshift('<option value="">' + esc(textoVacio) + '</option>');
  }
  select.innerHTML = opciones.join('');
}

/** Escapa texto antes de meterlo en innerHTML (evita que un nombre con <script> se ejecute). */
function esc(texto) {
  return String(texto === null || texto === undefined ? '' : texto).replace(/[&<>"']/g, function (c) {
    return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
  });
}

/** '2026-06-17' -> '17/06/2026' */
function fechaCorta(iso) {
  if (!iso) {
    return '-';
  }
  const partes = String(iso).substring(0, 10).split('-');
  return partes[2] + '/' + partes[1] + '/' + partes[0];
}

/** codigo('E', 3) -> '#E03' (el formato que ya mostraban las tablas). */
function codigo(prefijo, numero, ancho) {
  return '#' + prefijo + String(numero).padStart(ancho || 2, '0');
}

function iniciales(nombre) {
  return String(nombre || '?').split(' ').filter(Boolean).map(function (x) { return x[0]; })
    .join('').substring(0, 2).toUpperCase();
}

/** Fecha de hoy en formato AAAA-MM-DD (hora local, no UTC). */
function hoyIso() {
  const hoy = new Date();
  hoy.setMinutes(hoy.getMinutes() - hoy.getTimezoneOffset());
  return hoy.toISOString().split('T')[0];
}

/** Valor de un input/select; '' -> null (el servidor lo trata como "sin dato"). */
function valorCampo(id) {
  const campo = document.getElementById(id);
  if (!campo) {
    return null;
  }
  const valor = String(campo.value).trim();
  return valor === '' ? null : valor;
}

function ponerValor(id, valor) {
  const campo = document.getElementById(id);
  if (campo) {
    campo.value = (valor === null || valor === undefined) ? '' : valor;
  }
}

/** Busca por id en una lista de objetos de la API. */
function porId(lista, campo, id) {
  return lista.find(function (x) { return String(x[campo]) === String(id); });
}
