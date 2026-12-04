<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1.0"/>
<title>CDGM Futsal - Login</title>

<link rel="stylesheet" href="${pageContext.request.contextPath}/css/login.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/theme.css">
<script src="${pageContext.request.contextPath}/js/theme.js"></script>
</head>
<body>

<!-- ===== FONDO CANCHA COMPLETA FUTSAL ===== -->
<svg class="fondo-svg" viewBox="0 0 1440 900" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <radialGradient id="glowCenter" cx="50%" cy="50%" r="60%">
      <stop offset="0%" stop-color="#2979FF" stop-opacity="0.06"/>
      <stop offset="100%" stop-color="#0A0F1C" stop-opacity="0"/>
    </radialGradient>
    <!-- Patrón grama -->
    <pattern id="grama" x="0" y="0" width="40" height="40" patternUnits="userSpaceOnUse">
      <rect x="0" y="0" width="40" height="20" fill="#0d1a0d" opacity="0.15"/>
      <rect x="0" y="20" width="40" height="20" fill="#0a1a0a" opacity="0.15"/>
    </pattern>
  </defs>

  <!-- Fondo glow -->
  <rect width="1440" height="900" fill="url(#glowCenter)"/>

  <!-- ===== CANCHA COMPLETA ===== -->
  <g opacity="0.13" stroke="#2979FF" fill="none" stroke-linecap="round" stroke-linejoin="round">

    <!-- Borde exterior cancha -->
    <rect x="60" y="100" width="1320" height="700" stroke-width="4"/>

    <!-- Línea central vertical -->
    <line x1="720" y1="100" x2="720" y2="800" stroke-width="3"/>

    <!-- Círculo central -->
    <circle cx="720" cy="450" r="110" stroke-width="2.5"/>
    <!-- Punto central -->
    <circle cx="720" cy="450" r="6" fill="#2979FF" stroke="none"/>

    <!-- Semicírculo izquierda (área) -->
    <path d="M 310 310 A 145 145 0 0 1 310 590" stroke-width="2" stroke-dasharray="8,5"/>
    <!-- Semicírculo derecha (área) -->
    <path d="M 1130 310 A 145 145 0 0 0 1130 590" stroke-width="2" stroke-dasharray="8,5"/>

    <!-- Área penal izquierda -->
    <rect x="60" y="300" width="250" height="300" stroke-width="2.5"/>
    <!-- Área pequeña izquierda -->
    <rect x="60" y="370" width="100" height="160" stroke-width="2"/>
    <!-- Punto penal izquierdo -->
    <circle cx="370" cy="450" r="6" fill="#2979FF" stroke="none"/>

    <!-- Área penal derecha -->
    <rect x="1130" y="300" width="250" height="300" stroke-width="2.5"/>
    <!-- Área pequeña derecha -->
    <rect x="1280" y="370" width="100" height="160" stroke-width="2"/>
    <!-- Punto penal derecho -->
    <circle cx="1070" cy="450" r="6" fill="#2979FF" stroke="none"/>

    <!-- Esquinas (cuartos de círculo) -->
    <path d="M 60 100 Q 90 100 90 130" stroke-width="2"/>
    <path d="M 1380 100 Q 1350 100 1350 130" stroke-width="2"/>
    <path d="M 60 800 Q 90 800 90 770" stroke-width="2"/>
    <path d="M 1380 800 Q 1350 800 1350 770" stroke-width="2"/>

    <!-- ===== PORTERÍA IZQUIERDA ===== -->
    <!-- Marco portería -->
    <rect x="0" y="370" width="60" height="160" stroke-width="5"/>
    <!-- Red vertical -->
    <line x1="12"  y1="370" x2="12"  y2="530" stroke-width="1.2" stroke-dasharray="5,4"/>
    <line x1="24"  y1="370" x2="24"  y2="530" stroke-width="1.2" stroke-dasharray="5,4"/>
    <line x1="36"  y1="370" x2="36"  y2="530" stroke-width="1.2" stroke-dasharray="5,4"/>
    <line x1="48"  y1="370" x2="48"  y2="530" stroke-width="1.2" stroke-dasharray="5,4"/>
    <!-- Red horizontal -->
    <line x1="0" y1="390" x2="60" y2="390" stroke-width="1.2" stroke-dasharray="5,4"/>
    <line x1="0" y1="410" x2="60" y2="410" stroke-width="1.2" stroke-dasharray="5,4"/>
    <line x1="0" y1="430" x2="60" y2="430" stroke-width="1.2" stroke-dasharray="5,4"/>
    <line x1="0" y1="450" x2="60" y2="450" stroke-width="1.2" stroke-dasharray="5,4"/>
    <line x1="0" y1="470" x2="60" y2="470" stroke-width="1.2" stroke-dasharray="5,4"/>
    <line x1="0" y1="490" x2="60" y2="490" stroke-width="1.2" stroke-dasharray="5,4"/>
    <line x1="0" y1="510" x2="60" y2="510" stroke-width="1.2" stroke-dasharray="5,4"/>

    <!-- ===== PORTERÍA DERECHA ===== -->
    <!-- Marco portería -->
    <rect x="1380" y="370" width="60" height="160" stroke-width="5"/>
    <!-- Red vertical -->
    <line x1="1392" y1="370" x2="1392" y2="530" stroke-width="1.2" stroke-dasharray="5,4"/>
    <line x1="1404" y1="370" x2="1404" y2="530" stroke-width="1.2" stroke-dasharray="5,4"/>
    <line x1="1416" y1="370" x2="1416" y2="530" stroke-width="1.2" stroke-dasharray="5,4"/>
    <line x1="1428" y1="370" x2="1428" y2="530" stroke-width="1.2" stroke-dasharray="5,4"/>
    <!-- Red horizontal -->
    <line x1="1380" y1="390" x2="1440" y2="390" stroke-width="1.2" stroke-dasharray="5,4"/>
    <line x1="1380" y1="410" x2="1440" y2="410" stroke-width="1.2" stroke-dasharray="5,4"/>
    <line x1="1380" y1="430" x2="1440" y2="430" stroke-width="1.2" stroke-dasharray="5,4"/>
    <line x1="1380" y1="450" x2="1440" y2="450" stroke-width="1.2" stroke-dasharray="5,4"/>
    <line x1="1380" y1="470" x2="1440" y2="470" stroke-width="1.2" stroke-dasharray="5,4"/>
    <line x1="1380" y1="490" x2="1440" y2="490" stroke-width="1.2" stroke-dasharray="5,4"/>
    <line x1="1380" y1="510" x2="1440" y2="510" stroke-width="1.2" stroke-dasharray="5,4"/>

    <!-- Balón decorativo arriba -->
    <circle cx="720" cy="50" r="35" stroke-width="2"/>
    <path d="M720,15 L735,25 L730,42 L710,42 L705,25 Z" stroke-width="1.5"/>

    <!-- Balón decorativo abajo -->
    <circle cx="720" cy="850" r="35" stroke-width="2"/>
    <path d="M720,815 L735,825 L730,842 L710,842 L705,825 Z" stroke-width="1.5"/>
  </g>

  <!-- Líneas del piso - grama muy sutil -->
  <g opacity="0.03">
    <rect x="60" y="100" width="1320" height="700" fill="url(#grama)"/>
  </g>
</svg>

<!-- ===== LOGIN CARD ===== -->
<div class="card">
  <div class="logo-area">
    <img src="${pageContext.request.contextPath}/img/logo.png" alt="Logo CDGM Futsal" class="logo-img">
  </div>

  <p class="section-title">Iniciar sesión</p>
  <p class="section-sub">Selecciona tu rol y accede al sistema</p>

  <div class="role-row">
    <button type="button" class="role-btn" data-role="ADMINISTRADOR" aria-pressed="false">🛡️<br/>Administrador</button>
    <button type="button" class="role-btn active" data-role="ORGANIZADOR" aria-pressed="true">⚙️<br/>Organizador</button>
    <button type="button" class="role-btn" data-role="ARBITRO" aria-pressed="false">🏁<br/>Árbitro</button>
    <button type="button" class="role-btn" data-role="DELEGADO" aria-pressed="false">📋<br/>Delegado</button>
    <button type="button" class="role-btn" data-role="JUGADOR" aria-pressed="false">⚽<br/>Jugador</button>
  </div>

  <form id="loginForm" action="${pageContext.request.contextPath}/login" method="POST">
    <input type="hidden" name="rol" value="ORGANIZADOR"/>
    <div id="loginCredentials">
      <label for="email">Correo electrónico</label>
      <input type="text" inputmode="email" autocomplete="email" id="email" name="email" placeholder="Correo electrónico" required/>

      <label for="password">Contraseña</label>
      <input type="password" id="password" name="password" placeholder="••••••••" required/>

      <div class="remember-row">
        <input type="checkbox" id="rem" checked/>
        <label for="rem">Recordarme</label>
        <span></span>
        <a href="${pageContext.request.contextPath}/recuperar">¿Olvidé mi contraseña?</a>
      </div>
    </div>
    <p id="playerGuestNotice" class="player-guest-notice" hidden></p>

    <button id="loginSubmit" type="submit" class="btn-login">INGRESAR AL SISTEMA</button>
  </form>

  <hr/>
  <p id="loginRegisterLink" class="register">¿No tienes cuenta? <a href="${pageContext.request.contextPath}/registro">Regístrate aquí</a></p>
</div>

<script>
  // Selector de rol: marca la opción elegida y la envía en el campo oculto "rol"
  (function () {
    var row = document.querySelector('.role-row');
    var form = document.getElementById('loginForm');
    if (!row || !form) return;
    var hidden = form.querySelector('input[name="rol"]');
    var credentials = document.getElementById('loginCredentials');
    var notice = document.getElementById('playerGuestNotice');
    var submit = document.getElementById('loginSubmit');
    var registerLink = document.getElementById('loginRegisterLink');
    row.querySelectorAll('.role-btn').forEach(function (btn) {
      function select() {
        row.querySelectorAll('.role-btn').forEach(function (b) {
          b.classList.remove('active');
          b.setAttribute('aria-pressed', 'false');
        });
        btn.classList.add('active');
        btn.setAttribute('aria-pressed', 'true');
        if (hidden) {
          hidden.value = btn.getAttribute('data-role');
          var isPlayer = false;   // Taller 2: el jugador también inicia sesión con su cuenta
          credentials.hidden = isPlayer;
          notice.hidden = !isPlayer;
          registerLink.hidden = isPlayer;
          form.querySelector('#email').required = !isPlayer;
          form.querySelector('#password').required = !isPlayer;
          submit.textContent = isPlayer ? 'ENTRAR COMO JUGADOR' : 'INGRESAR AL SISTEMA';
        }
      }
      btn.addEventListener('click', select);
    });
  })();
</script>
</body>
</html>