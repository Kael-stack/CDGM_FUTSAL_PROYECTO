<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1.0"/>
<title>CDGM Futsal - Registro</title>

<link rel="stylesheet" href="${pageContext.request.contextPath}/css/registro.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/theme.css">
<script src="${pageContext.request.contextPath}/js/theme.js"></script>
</head>
<body>

<!-- FONDO CANCHA COMPLETA FUTSAL -->
<svg class="fondo-svg" viewBox="0 0 1440 900" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <radialGradient id="glowCenter" cx="50%" cy="50%" r="60%">
      <stop offset="0%" stop-color="#2979FF" stop-opacity="0.06"/>
      <stop offset="100%" stop-color="#0A0F1C" stop-opacity="0"/>
    </radialGradient>
    <pattern id="grama" x="0" y="0" width="40" height="40" patternUnits="userSpaceOnUse">
      <rect x="0" y="0" width="40" height="20" fill="#0d1a0d" opacity="0.15"/>
      <rect x="0" y="20" width="40" height="20" fill="#0a1a0a" opacity="0.15"/>
    </pattern>
  </defs>
  <rect width="1440" height="900" fill="url(#glowCenter)"/>
  <g opacity="0.13" stroke="#2979FF" fill="none" stroke-linecap="round" stroke-linejoin="round">
    <rect x="60" y="100" width="1320" height="700" stroke-width="4"/>
    <line x1="720" y1="100" x2="720" y2="800" stroke-width="3"/>
    <circle cx="720" cy="450" r="110" stroke-width="2.5"/>
    <circle cx="720" cy="450" r="6" fill="#2979FF" stroke="none"/>
    <path d="M 310 310 A 145 145 0 0 1 310 590" stroke-width="2" stroke-dasharray="8,5"/>
    <path d="M 1130 310 A 145 145 0 0 0 1130 590" stroke-width="2" stroke-dasharray="8,5"/>
    <rect x="60" y="300" width="250" height="300" stroke-width="2.5"/>
    <rect x="60" y="370" width="100" height="160" stroke-width="2"/>
    <circle cx="370" cy="450" r="6" fill="#2979FF" stroke="none"/>
    <rect x="1130" y="300" width="250" height="300" stroke-width="2.5"/>
    <rect x="1280" y="370" width="100" height="160" stroke-width="2"/>
    <circle cx="1070" cy="450" r="6" fill="#2979FF" stroke="none"/>
    <path d="M 60 100 Q 90 100 90 130" stroke-width="2"/>
    <path d="M 1380 100 Q 1350 100 1350 130" stroke-width="2"/>
    <path d="M 60 800 Q 90 800 90 770" stroke-width="2"/>
    <path d="M 1380 800 Q 1350 800 1350 770" stroke-width="2"/>
    <rect x="0" y="370" width="60" height="160" stroke-width="5"/>
    <rect x="1380" y="370" width="60" height="160" stroke-width="5"/>
  </g>
  <g opacity="0.03">
    <rect x="60" y="100" width="1320" height="700" fill="url(#grama)"/>
  </g>
</svg>

<!-- TARJETA DE REGISTRO -->
<div class="card">
  <div class="logo-area">
    <img src="${pageContext.request.contextPath}/img/logo.png" alt="Logo CDGM Futsal" class="logo-img">
  </div>

  <div class="section-title">CREAR CUENTA NUEVA</div>
  <div class="section-sub">Selecciona tu rol y completa los campos</div>
  <c:if test="${not empty validationError}">
    <p class="validation-error" role="alert" style="border:1px solid rgba(248,113,113,.65);border-radius:8px;background:#21121a;color:#fecaca;padding:12px;font-size:13px;">${validationError}</p>
  </c:if>

  <div class="role-row">
    <button type="button" class="role-btn active" data-role="ORGANIZADOR">ORGANIZADOR</button>
    <button type="button" class="role-btn" data-role="JUGADOR">JUGADOR</button>
    <button type="button" class="role-btn" data-role="ARBITRO">ÁRBITRO</button>
  </div>

  <form id="registroForm" action="${pageContext.request.contextPath}/registro" method="POST">
    <input type="hidden" name="rol" value="ORGANIZADOR"/>
    <label for="fullName">Nombre Completo</label>
    <input type="text" id="fullName" name="fullName" placeholder="Ingresa tu nombre y apellido" required />

    <label for="email">Correo Electrónico</label>
    <input type="text" inputmode="email" autocomplete="email" id="email" name="email" placeholder="Correo electrónico" required />

    <label for="password">Contraseña</label>
    <input type="password" id="password" name="password" placeholder="Ingresa una contraseña" required />

    <label for="confirmPassword">Confirmar Contraseña</label>
    <input type="password" id="confirmPassword" name="confirmPassword" placeholder="••••••••" required />

    <button type="submit" class="btn-submit">REGISTRARSE</button>
  </form>

  <hr/>

  <div class="register">
    ¿Ya tienes una cuenta? <a href="${pageContext.request.contextPath}/login">Inicia Sesión</a>
  </div>
</div>

<script>
  // Selector de rol: marca la opción elegida y la envía en el campo oculto "rol"
  (function () {
    var row = document.querySelector('.role-row');
    var form = document.querySelector('form');
    if (!row || !form) return;
    var hidden = form.querySelector('input[name="rol"]');
    row.querySelectorAll('.role-btn').forEach(function (btn) {
      btn.setAttribute('role', 'button');
      btn.setAttribute('tabindex', '0');
      function select() {
        row.querySelectorAll('.role-btn').forEach(function (b) {
          b.classList.remove('active');
          b.setAttribute('aria-pressed', 'false');
        });
        btn.classList.add('active');
        btn.setAttribute('aria-pressed', 'true');
        if (hidden) hidden.value = btn.getAttribute('data-role');
      }
      btn.addEventListener('click', select);
      btn.addEventListener('keydown', function (e) {
        if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); select(); }
      });
    });
  })();
</script>
</body>
</html>