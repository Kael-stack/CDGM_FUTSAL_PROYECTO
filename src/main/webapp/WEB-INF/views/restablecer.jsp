<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1.0"/>
<title>CDGM Futsal - Cambiar contraseña</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/recuperar.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/theme.css">
<script src="${pageContext.request.contextPath}/js/theme.js"></script>
</head>
<body>
<div class="card">
  <div class="logo-area">
    <img src="${pageContext.request.contextPath}/img/logo.png" alt="Logo CDGM Futsal" class="logo-img">
  </div>

  <c:choose>
    <c:when test="${restablecida}">
      <div class="section-title">CONTRASEÑA ACTUALIZADA</div>
      <div class="section-sub">Ya puedes iniciar sesión con tu nueva contraseña.</div>
      <a class="btn-submit" href="${pageContext.request.contextPath}/login">VOLVER AL LOGIN</a>
    </c:when>
    <c:otherwise>
      <div class="section-title">CREA UNA NUEVA CONTRASEÑA</div>
      <div class="section-sub">Elige una contraseña de 8 a 72 caracteres.</div>
      <c:if test="${not empty validationError}">
        <p class="validation-error" role="alert"><c:out value="${validationError}"/></p>
      </c:if>
      <form action="${pageContext.request.contextPath}/recuperar" method="POST">
        <input type="hidden" name="token" value="<c:out value='${token}'/>"/>
        <label for="password">Nueva contraseña</label>
        <input type="password" id="password" name="password" autocomplete="new-password"
               minlength="8" maxlength="72" required/>
        <label for="confirmPassword">Confirma la contraseña</label>
        <input type="password" id="confirmPassword" name="confirmPassword" autocomplete="new-password"
               minlength="8" maxlength="72" required/>
        <button type="submit" class="btn-submit">CAMBIAR CONTRASEÑA</button>
      </form>
    </c:otherwise>
  </c:choose>

  <hr/>
  <div class="register">
    <a href="${pageContext.request.contextPath}/login">Volver al Login</a>
  </div>
</div>
</body>
</html>
