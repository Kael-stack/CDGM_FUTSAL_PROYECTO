<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<!DOCTYPE html><html class="dark" lang="es"><head>
<meta charset="utf-8">
<meta content="width=device-width, initial-scale=1.0" name="viewport">
<title>CDGM Futsal — Sistema de Gestión de Torneos</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/theme.css">
<script src="${pageContext.request.contextPath}/js/theme.js"></script>
<script src="https://cdn.tailwindcss.com?plugins=forms,container-queries"></script>
<script>
  tailwind.config = {
    darkMode: "class",
    theme: {
      extend: {
        colors: {
          background: "rgb(var(--c-background) / <alpha-value>)",
          surface: "rgb(var(--c-surface) / <alpha-value>)",
          "surface-container": "rgb(var(--c-surface-container) / <alpha-value>)",
          primary: "#2979FF",
          "primary-hover": "#1a5fd4",
          border: "rgb(var(--c-border) / <alpha-value>)",
          success: "#00C853",
          warning: "#FFD740",
          error: "#ffb4ab",
          text: {
            primary: "rgb(var(--c-text-primary) / <alpha-value>)",
            secondary: "rgb(var(--c-text-secondary) / <alpha-value>)",
            muted: "rgb(var(--c-text-muted) / <alpha-value>)"
          }
        },
        fontFamily: {
          sans: ['Inter', 'sans-serif'],
        }
      }
    }
  }
</script>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&amp;display=swap" rel="stylesheet">
<link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200" rel="stylesheet">
<style>
  body { font-family: 'Inter', sans-serif; }
  .hero-bg {
    background: linear-gradient(135deg, #0A0F1C 0%, #131b2f 50%, #0A0F1C 100%);
    position: relative;
    overflow: hidden;
  }
  .hero-bg::before {
    content: '';
    position: absolute;
    inset: 0;
    background: radial-gradient(ellipse at 50% 50%, rgba(41,121,255,0.15) 0%, transparent 70%);
  }
  .cancha-bg {
    position: absolute;
    inset: 0;
    opacity: 0.08;
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
  .card-hover { transition: all 0.2s ease; }
  .card-hover:hover { transform: translateY(-4px); box-shadow: 0 10px 30px -10px rgba(41,121,255,0.2); border-color: rgba(41,121,255,0.5); }
  .nav-fixed { backdrop-filter: blur(12px); }
  .glass-card {
    background: rgba(13, 21, 37, 0.7);
    backdrop-filter: blur(10px);
  }
  #loginModal.login-modal-backdrop {
    background: transparent !important;
    backdrop-filter: none !important;
  }
  #loginModal .login-modal-card,
  #recoveryModal .login-modal-card,
  #registerModal .login-modal-card {
    background: #070d18 !important;
    border: 1px solid #438dff !important;
    box-shadow:
      0 0 0 1px rgba(91, 158, 255, 0.45),
      0 0 18px rgba(41, 121, 255, 0.55),
      0 0 42px rgba(41, 121, 255, 0.25),
      0 28px 70px rgba(0, 0, 0, 0.75) !important;
  }
  #loginModal .login-modal-card > p,
  #loginModal .login-modal-card label,
  #recoveryModal .login-modal-card > p,
  #recoveryModal .login-modal-card label,
  #registerModal .login-modal-card > p,
  #registerModal .login-modal-card label {
    color: #e2eaff !important;
  }
  #loginModal .login-modal-field,
  #recoveryModal .login-modal-field,
  #registerModal .login-modal-field {
    background: #050c18 !important;
    border-color: #3b6fb5 !important;
    color: #ffffff !important;
  }
  #loginModal .login-modal-field::placeholder,
  #recoveryModal .login-modal-field::placeholder,
  #registerModal .login-modal-field::placeholder {
    color: #9badc8 !important;
    opacity: 1;
  }
  #loginModal .login-modal-field:focus,
  #recoveryModal .login-modal-field:focus,
  #registerModal .login-modal-field:focus {
    border-color: #69a8ff !important;
    box-shadow: 0 0 0 3px rgba(41, 121, 255, 0.28) !important;
  }
  #loginModal .login-modal-submit,
  #recoveryModal .login-modal-submit,
  #registerModal .login-modal-submit {
    background: linear-gradient(100deg, #2878ff, #145de0) !important;
    box-shadow: 0 0 18px rgba(41, 121, 255, 0.55) !important;
  }
  #loginModal .login-modal-submit:hover,
  #recoveryModal .login-modal-submit:hover,
  #registerModal .login-modal-submit:hover {
    background: linear-gradient(100deg, #4892ff, #2878ff) !important;
    box-shadow: 0 0 26px rgba(41, 121, 255, 0.75) !important;
  }
  .modal-feedback {
    border: 1px solid rgba(59, 130, 246, 0.45);
    border-radius: 0.5rem;
    background: #0c1930;
    color: #dbeafe;
    padding: 0.75rem;
    font-size: 0.875rem;
  }
  .modal-feedback.is-error {
    border-color: rgba(248, 113, 113, 0.65);
    background: #21121a;
    color: #fecaca;
  }
  /* ===== Modo Claro / Oscuro (landing) ===== */
  :root {
    --c-background: 10 15 28; --c-surface: 13 21 37; --c-surface-container: 19 27 47;
    --c-border: 30 58 110; --c-text-primary: 255 255 255;
    --c-text-secondary: 156 163 175; --c-text-muted: 107 114 128;
  }
  html[data-theme="light"] {
    --c-background: 238 243 251; --c-surface: 255 255 255; --c-surface-container: 243 247 253;
    --c-border: 211 222 239; --c-text-primary: 16 32 63;
    --c-text-secondary: 75 90 120; --c-text-muted: 120 132 155;
  }
  html[data-theme="light"] .text-white { color: rgb(var(--c-text-primary)); }
  html[data-theme="light"] .bg-primary.text-white,
  html[data-theme="light"] .from-primary .text-white,
  html[data-theme="light"] [class*="hover:bg-primary"].text-white:hover,
  html[data-theme="light"] [class*="hover:bg-success"].text-white:hover { color: #fff; }
  html[data-theme="light"] .hover\:text-white:hover { color: #2979FF; }
  html[data-theme="light"] .hover\:text-background:hover { color: #0A0F1C; }
  html[data-theme="light"] .text-slate-300,
  html[data-theme="light"] .text-slate-200 { color: #4b5a78; }
  html[data-theme="light"] .text-blue-300 { color: #1a5fd4; }
  html[data-theme="light"] .hover\:text-blue-200:hover { color: #2979FF; }
  html[data-theme="light"] .hero-bg {
    background: linear-gradient(135deg, #eef3fb 0%, #dde8f8 50%, #eef3fb 100%);
  }
  html[data-theme="light"] .cancha-bg { opacity: 0.14; }
  html[data-theme="light"] .glass-card { background: rgba(255, 255, 255, 0.8); }
  html[data-theme="light"] nav img[alt="CDGM Futsal"],
  html[data-theme="light"] footer img { background: #000; border-radius: 6px; padding: 2px; }
  html[data-theme="light"] .shadow-lg { --tw-shadow-color: rgba(16, 32, 63, .08); }
  html[data-theme="light"] #loginModal .login-modal-card,
  html[data-theme="light"] #recoveryModal .login-modal-card,
  html[data-theme="light"] #registerModal .login-modal-card {
    background: #ffffff !important;
    border-color: #9cc0ff !important;
    box-shadow: 0 0 0 1px rgba(41,121,255,.15), 0 28px 70px rgba(16,32,63,.25) !important;
  }
  html[data-theme="light"] #loginModal .login-modal-card > p,
  html[data-theme="light"] #loginModal .login-modal-card label,
  html[data-theme="light"] #recoveryModal .login-modal-card > p,
  html[data-theme="light"] #recoveryModal .login-modal-card label,
  html[data-theme="light"] #registerModal .login-modal-card > p,
  html[data-theme="light"] #registerModal .login-modal-card label { color: #4b5a78 !important; }
  html[data-theme="light"] #loginModal .login-modal-field,
  html[data-theme="light"] #recoveryModal .login-modal-field,
  html[data-theme="light"] #registerModal .login-modal-field {
    background: #f7f9fd !important; border-color: #c9d8f0 !important; color: #10203f !important;
  }
  html[data-theme="light"] #loginModal .login-modal-field::placeholder,
  html[data-theme="light"] #recoveryModal .login-modal-field::placeholder,
  html[data-theme="light"] #registerModal .login-modal-field::placeholder { color: #9aa8c0 !important; }
  html[data-theme="light"] .bg-\[\#101b2d\],
  html[data-theme="light"] .bg-\[\#111d31\],
  html[data-theme="light"] .bg-\[\#081321\] { background-color: #f2f6fc; }
  html[data-theme="light"] .border-slate-600,
  html[data-theme="light"] .border-slate-500,
  html[data-theme="light"] .border-slate-700 { border-color: #d3deef; }
  html[data-theme="light"] .modal-feedback { background: #e6efff; color: #1a3e7a; }
  html[data-theme="light"] .modal-feedback.is-error { background: #fdeaea; color: #b42318; }
  /* ===== Selector de rol (modales) ===== */
  .role-option {
    border-radius: 0.5rem; padding: 0.75rem 0.5rem; cursor: pointer;
    border: 1px solid #475569; background: #101b2d; color: #cbd5e1;
    line-height: 1.6; transition: all .15s ease;
  }
  .role-option:hover { border-color: #60a5fa; color: #bfdbfe; }
  .role-option:focus-visible { outline: 2px solid #2979FF; outline-offset: 2px; }
  .role-option.is-active {
    border-color: #3b82f6; background: rgba(59,130,246,.12); color: #93c5fd;
    box-shadow: inset 0 2px 4px rgba(30,58,138,.3);
  }
  html[data-theme="light"] .role-option { border-color: #d3deef; background: #f7f9fd; color: #4b5a78; }
  html[data-theme="light"] .role-option:hover { border-color: #2979FF; color: #2979FF; }
  html[data-theme="light"] .role-option.is-active { border-color: #2979FF; background: #e6efff; color: #1a5fd4; box-shadow: none; }
</style>
</head>
<body class="bg-background text-text-primary flex flex-col min-h-screen">
<!-- NAVBAR -->
<nav class="fixed top-0 w-full z-50 bg-background/90 border-b border-border shadow-lg nav-fixed flex justify-between items-center px-6 md:px-12 h-16">
<div class="flex items-center gap-3">
<img alt="CDGM Futsal" class="h-8 w-auto object-contain brightness-200" src="${pageContext.request.contextPath}/img/logo.png">
<span class="font-bold text-white text-lg hidden md:block tracking-tight">CDGM <span class="text-primary font-black">FUTSAL</span></span>
</div>
<div class="hidden md:flex items-center gap-8">
<a class="text-text-secondary hover:text-white text-sm font-medium transition-colors" href="#torneos">Torneos</a>
<a class="text-text-secondary hover:text-white text-sm font-medium transition-colors" href="#modulos">Módulos</a>
<a class="text-text-secondary hover:text-white text-sm font-medium transition-colors" href="#roles">Roles</a>
</div>
<div class="flex items-center gap-3" data-theme-slot>
<button type="button" data-login-trigger class="bg-primary hover:bg-primary-hover text-white font-semibold text-sm py-2 px-5 rounded-lg flex items-center gap-2 transition-all shadow-lg shadow-primary/20">
<span class="material-symbols-outlined text-[18px]">login</span> Iniciar Sesión
  </button>
</div>
</nav>
<!-- HERO -->
<main class="flex-grow pt-16">
<section class="hero-bg relative w-full py-32 md:py-48 flex items-center justify-center border-b border-border">
<!-- Cancha SVG fondo -->
<svg class="cancha-bg absolute inset-0 w-full h-full" preserveAspectRatio="xMidYMid slice" viewBox="0 0 1440 700" xmlns="http://www.w3.org/2000/svg">
<g fill="none" stroke="#2979FF" stroke-linecap="round">
<rect height="580" stroke-width="3" width="1280" x="80" y="60"></rect>
<line stroke-width="2" x1="720" x2="720" y1="60" y2="640"></line>
<circle cx="720" cy="350" r="110" stroke-width="2"></circle>
<circle cx="720" cy="350" fill="#2979FF" r="5" stroke="none"></circle>
<rect height="260" stroke-width="2" width="220" x="80" y="220"></rect>
<rect height="130" stroke-width="1.5" width="90" x="80" y="285"></rect>
<rect height="260" stroke-width="2" width="220" x="1140" y="220"></rect>
<rect height="130" stroke-width="1.5" width="90" x="1270" y="285"></rect>
<rect height="100" stroke-width="4" width="60" x="20" y="300"></rect>
<line stroke-dasharray="5,4" stroke-width="1" x1="20" x2="80" y1="320" y2="320"></line>
<line stroke-dasharray="5,4" stroke-width="1" x1="20" x2="80" y1="340" y2="340"></line>
<line stroke-dasharray="5,4" stroke-width="1" x1="20" x2="80" y1="360" y2="360"></line>
<line stroke-dasharray="5,4" stroke-width="1" x1="20" x2="80" y1="380" y2="380"></line>
<line stroke-dasharray="5,4" stroke-width="1" x1="35" x2="35" y1="300" y2="400"></line>
<line stroke-dasharray="5,4" stroke-width="1" x1="52" x2="52" y1="300" y2="400"></line>
<line stroke-dasharray="5,4" stroke-width="1" x1="68" x2="68" y1="300" y2="400"></line>
<rect height="100" stroke-width="4" width="60" x="1360" y="300"></rect>
<line stroke-dasharray="5,4" stroke-width="1" x1="1360" x2="1420" y1="320" y2="320"></line>
<line stroke-dasharray="5,4" stroke-width="1" x1="1360" x2="1420" y1="340" y2="340"></line>
<line stroke-dasharray="5,4" stroke-width="1" x1="1360" x2="1420" y1="360" y2="360"></line>
<line stroke-dasharray="5,4" stroke-width="1" x1="1360" x2="1420" y1="380" y2="380"></line>
<line stroke-dasharray="5,4" stroke-width="1" x1="1375" x2="1375" y1="300" y2="400"></line>
<line stroke-dasharray="5,4" stroke-width="1" x1="1392" x2="1392" y1="300" y2="400"></line>
<line stroke-dasharray="5,4" stroke-width="1" x1="1408" x2="1408" y1="300" y2="400"></line>
</g>
</svg>
<div class="relative z-10 text-center px-6 md:px-12 max-w-4xl mx-auto flex flex-col items-center gap-8">
<div class="inline-flex items-center gap-2 px-4 py-2 rounded-full bg-surface border border-border text-sm text-text-secondary shadow-lg">
<span class="w-2 h-2 rounded-full bg-success animate-pulse"></span> Sistema de Gestión de Torneos
      </div>
<h1 class="text-4xl md:text-6xl lg:text-7xl font-extrabold text-white leading-tight tracking-tight">
        Gestión profesional<br><span class="text-primary bg-clip-text text-transparent bg-gradient-to-r from-primary to-blue-400">de torneos de fútsal</span>
</h1>
<p class="text-lg md:text-xl text-text-secondary max-w-2xl leading-relaxed">
        La plataforma integral para organizar, administrar y controlar competiciones. Equipos, partidos, estadísticas en tiempo real y más, en un solo lugar.
      </p>
<div class="flex flex-col sm:flex-row gap-4 mt-6">
<button type="button" data-login-trigger class="bg-primary hover:bg-primary-hover text-white font-bold py-3 px-8 rounded-lg shadow-lg shadow-primary/20 transition-all text-center flex items-center justify-center gap-2">
          Ingresar al Sistema <span class="material-symbols-outlined text-sm">arrow_forward</span>
</button>
<a class="bg-surface/50 backdrop-blur-sm border border-border text-white hover:border-primary hover:bg-surface font-semibold py-3 px-8 rounded-lg transition-all text-center" href="#torneos">
          Ver torneos activos
        </a>
</div>
</div>
</section>
<!-- STATS -->
<section class="bg-surface border-b border-border py-12 relative z-20">
<div class="max-w-6xl mx-auto px-6 grid grid-cols-2 md:grid-cols-4 gap-8 text-center divide-x divide-border">
<div class="flex flex-col items-center">
<div class="text-4xl font-extrabold text-white mb-1">6+</div>
<div class="text-text-secondary text-sm font-medium uppercase tracking-wider">Equipos Activos</div>
</div>
<div class="flex flex-col items-center">
<div class="text-4xl font-extrabold text-success mb-1">3</div>
<div class="text-text-secondary text-sm font-medium uppercase tracking-wider">Torneos en Curso</div>
</div>
<div class="flex flex-col items-center">
<div class="text-4xl font-extrabold text-primary mb-1">8</div>
<div class="text-text-secondary text-sm font-medium uppercase tracking-wider">Módulos del Sistema</div>
</div>
<div class="flex flex-col items-center">
<div class="text-4xl font-extrabold text-warning mb-1">5</div>
<div class="text-text-secondary text-sm font-medium uppercase tracking-wider">Roles de Usuario</div>
</div>
</div>
</section>
<!-- TORNEOS ACTIVOS -->
<section class="py-20 md:py-28 px-6 md:px-12 max-w-7xl mx-auto relative" id="torneos">
<div class="absolute top-0 left-1/2 -translate-x-1/2 w-3/4 h-32 bg-primary/5 blur-[100px] -z-10 rounded-full"></div>
<div class="flex flex-col md:flex-row justify-between items-start md:items-end mb-12 gap-4">
<div>
<h2 class="text-3xl md:text-4xl font-bold text-white mb-3">Torneos Activos</h2>
<p class="text-text-secondary text-lg">Únete a las competiciones en curso o explora las próximas.</p>
</div>
<button type="button" data-login-trigger class="text-primary font-semibold text-sm flex items-center gap-1 hover:text-primary-hover transition-colors bg-surface border border-border px-4 py-2 rounded-lg">
        Ver todos <span class="material-symbols-outlined text-sm">arrow_forward</span>
</button>
</div>
<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
<!-- Torneo 1 -->
<div class="bg-surface rounded-xl border border-border shadow-lg card-hover overflow-hidden flex flex-col group relative">
<div class="absolute inset-0 bg-gradient-to-b from-primary/5 to-transparent opacity-0 group-hover:opacity-100 transition-opacity"></div>
<div class="h-1 bg-primary w-full"></div>
<div class="p-8 flex-grow flex flex-col relative z-10">
<div class="flex justify-between items-start mb-6">
<span class="bg-primary/10 border border-primary/20 text-primary px-3 py-1 rounded-full text-xs font-bold uppercase tracking-wide">Liga</span>
<span class="text-text-secondary text-xs flex items-center gap-1 bg-surface-container px-2 py-1 rounded">
<span class="material-symbols-outlined text-[14px]">calendar_today</span> Ene - Mar 2026
            </span>
</div>
<h3 class="text-2xl font-bold text-white mb-3 group-hover:text-primary transition-colors">Apertura 2026</h3>
<p class="text-text-secondary text-sm mb-8 flex-grow">Categorías A, B y C • Mixto</p>
<div class="bg-surface-container rounded-lg p-4 mb-6">
<div class="flex items-center justify-between mb-2">
<span class="text-xs text-text-secondary font-medium">Equipos inscritos</span>
<span class="font-bold text-white">6 / 16</span>
</div>
<div class="w-full bg-border rounded-full h-1.5">
<div class="bg-primary h-1.5 rounded-full" style="width: 37.5%"></div>
</div>
</div>
<button type="button" data-login-trigger class="w-full bg-surface-container border border-border text-white font-semibold py-3 rounded-lg hover:bg-primary hover:border-primary transition-all text-center text-sm">
            Ver detalles
          </button>
</div>
</div>
<!-- Torneo 2 -->
<div class="bg-surface rounded-xl border border-border shadow-lg card-hover overflow-hidden flex flex-col group relative">
<div class="absolute inset-0 bg-gradient-to-b from-success/5 to-transparent opacity-0 group-hover:opacity-100 transition-opacity"></div>
<div class="h-1 bg-success w-full"></div>
<div class="p-8 flex-grow flex flex-col relative z-10">
<div class="flex justify-between items-start mb-6">
<span class="bg-success/10 border border-success/20 text-success px-3 py-1 rounded-full text-xs font-bold uppercase tracking-wide">Próximo</span>
<span class="text-text-secondary text-xs flex items-center gap-1 bg-surface-container px-2 py-1 rounded">
<span class="material-symbols-outlined text-[14px]">calendar_today</span> Abr - Jun 2026
            </span>
</div>
<h3 class="text-2xl font-bold text-white mb-3 group-hover:text-success transition-colors">Clausura 2026</h3>
<p class="text-text-secondary text-sm mb-8 flex-grow">Categorías A y B • Masculino</p>
<div class="bg-surface-container rounded-lg p-4 mb-6">
<div class="flex items-center justify-between mb-2">
<span class="text-xs text-text-secondary font-medium">Equipos inscritos</span>
<span class="font-bold text-white">2 / 16</span>
</div>
<div class="w-full bg-border rounded-full h-1.5">
<div class="bg-success h-1.5 rounded-full" style="width: 12.5%"></div>
</div>
</div>
<button type="button" data-login-trigger class="w-full bg-surface-container border border-border text-white font-semibold py-3 rounded-lg hover:bg-success hover:border-success transition-all text-center text-sm">
            Ver detalles
          </button>
</div>
</div>
<!-- Torneo 3 -->
<div class="bg-surface rounded-xl border border-border shadow-lg card-hover overflow-hidden flex flex-col group relative">
<div class="absolute inset-0 bg-gradient-to-b from-warning/5 to-transparent opacity-0 group-hover:opacity-100 transition-opacity"></div>
<div class="h-1 bg-warning w-full"></div>
<div class="p-8 flex-grow flex flex-col relative z-10">
<div class="flex justify-between items-start mb-6">
<span class="bg-warning/10 border border-warning/20 text-warning px-3 py-1 rounded-full text-xs font-bold uppercase tracking-wide">Copa</span>
<span class="text-text-secondary text-xs flex items-center gap-1 bg-surface-container px-2 py-1 rounded">
<span class="material-symbols-outlined text-[14px]">calendar_today</span> Jul - Ago 2026
            </span>
</div>
<h3 class="text-2xl font-bold text-white mb-3 group-hover:text-warning transition-colors">Copa CDGM 2026</h3>
<p class="text-text-secondary text-sm mb-8 flex-grow">Grupos + Eliminación • Mixto</p>
<div class="bg-surface-container rounded-lg p-4 mb-6">
<div class="flex items-center justify-between mb-2">
<span class="text-xs text-text-secondary font-medium">Equipos inscritos</span>
<span class="font-bold text-white">0 / 8</span>
</div>
<div class="w-full bg-border rounded-full h-1.5">
<div class="bg-warning h-1.5 rounded-full" style="width: 0%"></div>
</div>
</div>
<button type="button" data-login-trigger class="w-full bg-surface-container border border-border text-white font-semibold py-3 rounded-lg hover:bg-warning hover:border-warning hover:text-background transition-all text-center text-sm">
            Ver detalles
          </button>
</div>
</div>
</div>
</section>
<!-- MÓDULOS DEL SISTEMA -->
<section class="bg-surface border-y border-border py-20 md:py-28 px-6 md:px-12 relative overflow-hidden" id="modulos">
<!-- Decorative background elements -->
<div class="absolute top-0 right-0 w-1/2 h-full bg-[radial-gradient(ellipse_at_top_right,_var(--tw-gradient-stops))] from-primary/5 via-background/0 to-transparent"></div>
<div class="max-w-7xl mx-auto relative z-10">
<div class="text-center mb-16 max-w-2xl mx-auto">
<h2 class="text-3xl md:text-4xl font-bold text-white mb-4">Módulos del Sistema</h2>
<p class="text-text-secondary text-lg">Una suite completa de herramientas diseñadas para gestionar cada aspecto de tus torneos de fútsal.</p>
</div>
<div class="grid grid-cols-2 md:grid-cols-4 gap-4 md:gap-6"><!-- Panel -->
<div class="bg-surface-container border border-border rounded-xl p-6 flex flex-col items-center justify-center text-center hover:border-primary hover:bg-surface transition-all group cursor-pointer shadow-sm">
  <div class="w-12 h-12 bg-background rounded-full flex items-center justify-center mb-4 group-hover:scale-110 transition-transform group-hover:shadow-[0_0_15px_rgba(41,121,255,0.3)]">
    <span class="material-symbols-outlined text-primary text-2xl">dashboard</span>
  </div>
  <div class="text-white font-semibold text-sm">Panel</div>
</div>
<!-- Usuarios -->
<div class="bg-surface-container border border-border rounded-xl p-6 flex flex-col items-center justify-center text-center hover:border-primary hover:bg-surface transition-all group cursor-pointer shadow-sm">
  <div class="w-12 h-12 bg-background rounded-full flex items-center justify-center mb-4 group-hover:scale-110 transition-transform group-hover:shadow-[0_0_15px_rgba(41,121,255,0.3)]">
    <span class="material-symbols-outlined text-primary text-2xl">group</span>
  </div>
  <div class="text-white font-semibold text-sm">Usuarios</div>
</div>
<!-- Equipos y Jugadores -->
<div class="bg-surface-container border border-border rounded-xl p-6 flex flex-col items-center justify-center text-center hover:border-primary hover:bg-surface transition-all group cursor-pointer shadow-sm">
  <div class="w-12 h-12 bg-background rounded-full flex items-center justify-center mb-4 group-hover:scale-110 transition-transform group-hover:shadow-[0_0_15px_rgba(41,121,255,0.3)]">
    <span class="material-symbols-outlined text-primary text-2xl">sports_soccer</span>
  </div>
  <div class="text-white font-semibold text-sm">Equipos y Jugadores</div>
</div>
<!-- Torneos e Inscripciones -->
<div class="bg-surface-container border border-border rounded-xl p-6 flex flex-col items-center justify-center text-center hover:border-primary hover:bg-surface transition-all group cursor-pointer shadow-sm">
  <div class="w-12 h-12 bg-background rounded-full flex items-center justify-center mb-4 group-hover:scale-110 transition-transform group-hover:shadow-[0_0_15px_rgba(41,121,255,0.3)]">
    <span class="material-symbols-outlined text-primary text-2xl">emoji_events</span>
  </div>
  <div class="text-white font-semibold text-sm">Torneos e Inscripciones</div>
</div>
<!-- Partidos -->
<div class="bg-surface-container border border-border rounded-xl p-6 flex flex-col items-center justify-center text-center hover:border-primary hover:bg-surface transition-all group cursor-pointer shadow-sm">
  <div class="w-12 h-12 bg-background rounded-full flex items-center justify-center mb-4 group-hover:scale-110 transition-transform group-hover:shadow-[0_0_15px_rgba(41,121,255,0.3)]">
    <span class="material-symbols-outlined text-primary text-2xl">calendar_today</span>
  </div>
  <div class="text-white font-semibold text-sm">Partidos</div>
</div>
<!-- Estadísticas -->
<div class="bg-surface-container border border-border rounded-xl p-6 flex flex-col items-center justify-center text-center hover:border-primary hover:bg-surface transition-all group cursor-pointer shadow-sm">
  <div class="w-12 h-12 bg-background rounded-full flex items-center justify-center mb-4 group-hover:scale-110 transition-transform group-hover:shadow-[0_0_15px_rgba(41,121,255,0.3)]">
    <span class="material-symbols-outlined text-primary text-2xl">bar_chart</span>
  </div>
  <div class="text-white font-semibold text-sm">Estadísticas</div>
</div>
<!-- Pagos y Auditoría -->
<div class="bg-surface-container border border-border rounded-xl p-6 flex flex-col items-center justify-center text-center hover:border-primary hover:bg-surface transition-all group cursor-pointer shadow-sm">
  <div class="w-12 h-12 bg-background rounded-full flex items-center justify-center mb-4 group-hover:scale-110 transition-transform group-hover:shadow-[0_0_15px_rgba(41,121,255,0.3)]">
    <span class="material-symbols-outlined text-primary text-2xl">credit_card</span>
  </div>
  <div class="text-white font-semibold text-sm">Pagos y Auditoría</div>
</div>
<!-- Reportes -->
<div class="bg-surface-container border border-border rounded-xl p-6 flex flex-col items-center justify-center text-center hover:border-primary hover:bg-surface transition-all group cursor-pointer shadow-sm">
  <div class="w-12 h-12 bg-background rounded-full flex items-center justify-center mb-4 group-hover:scale-110 transition-transform group-hover:shadow-[0_0_15px_rgba(41,121,255,0.3)]">
    <span class="material-symbols-outlined text-primary text-2xl">show_chart</span>
  </div>
  <div class="text-white font-semibold text-sm">Reportes</div>
</div></div>
</div>
</section>
<!-- ROLES -->
<section class="py-20 md:py-28 px-6 md:px-12 max-w-7xl mx-auto" id="roles">
<div class="text-center mb-16 max-w-2xl mx-auto">
<h2 class="text-3xl md:text-4xl font-bold text-white mb-4">Roles del Sistema</h2>
<p class="text-text-secondary text-lg">Cada usuario accede a un panel personalizado según su rol y permisos.</p>
</div>
<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
<div class="bg-surface border border-border rounded-xl p-8 shadow-lg card-hover">
<div class="w-12 h-12 bg-primary/10 border border-primary/20 rounded-lg flex items-center justify-center mb-6">
<span class="material-symbols-outlined text-primary text-2xl">admin_panel_settings</span>
</div>
<h3 class="font-bold text-xl text-white mb-3">Administrador</h3>
<p class="text-text-secondary text-sm leading-relaxed">Control total del sistema. Gestiona usuarios, torneos, equipos, pagos y auditoría general.</p>
</div>
<div class="bg-surface border border-border rounded-xl p-8 shadow-lg card-hover">
<div class="w-12 h-12 bg-success/10 border border-success/20 rounded-lg flex items-center justify-center mb-6">
<span class="material-symbols-outlined text-success text-2xl">settings</span>
</div>
<h3 class="font-bold text-xl text-white mb-3">Organizador</h3>
<p class="text-text-secondary text-sm leading-relaxed">Gestiona torneos específicos, inscripciones, partidos, reportes y notificaciones del sistema.</p>
</div>
<div class="bg-surface border border-border rounded-xl p-8 shadow-lg card-hover">
<div class="w-12 h-12 bg-warning/10 border border-warning/20 rounded-lg flex items-center justify-center mb-6">
<span class="material-symbols-outlined text-warning text-2xl">sports</span>
</div>
<h3 class="font-bold text-xl text-white mb-3">Árbitro</h3>
<p class="text-text-secondary text-sm leading-relaxed">Registra goles, tarjetas y actas arbitrales de los partidos que le han sido asignados.</p>
</div>
<div class="bg-surface border border-border rounded-xl p-8 shadow-lg card-hover">
<div class="w-12 h-12 bg-purple-500/10 border border-purple-500/20 rounded-lg flex items-center justify-center mb-6">
<span class="material-symbols-outlined text-purple-400 text-2xl">assignment_ind</span>
</div>
<h3 class="font-bold text-xl text-white mb-3">Delegado</h3>
<p class="text-text-secondary text-sm leading-relaxed">Gestiona su equipo, jugadores e inscripciones. Consulta partidos y estadísticas de su equipo.</p>
</div>
<div class="bg-surface border border-border rounded-xl p-8 shadow-lg card-hover">
<div class="w-12 h-12 bg-red-500/10 border border-red-500/20 rounded-lg flex items-center justify-center mb-6">
<span class="material-symbols-outlined text-red-400 text-2xl">directions_run</span>
</div>
<h3 class="font-bold text-xl text-white mb-3">Jugador</h3>
<p class="text-text-secondary text-sm leading-relaxed">Consulta su perfil público, estadísticas personales, calendario de partidos y tabla de posiciones.</p>
</div>
<div class="bg-gradient-to-br from-primary to-blue-600 rounded-xl p-8 shadow-lg shadow-primary/20 card-hover flex flex-col items-center justify-center text-center">
<span class="material-symbols-outlined text-white text-5xl mb-4">sports_soccer</span>
<h3 class="font-bold text-xl text-white mb-6">¿Listo para comenzar?</h3>
<button type="button" data-login-trigger class="w-full bg-white text-primary font-bold py-3 px-6 rounded-lg text-sm hover:bg-gray-50 transition-colors">
          Ingresar al sistema
        </button>
</div>
</div>
</section>
</main>
<!-- FOOTER -->
<footer class="bg-surface border-t border-border py-10 px-6 md:px-12 mt-auto">
<div class="max-w-7xl mx-auto flex flex-col md:flex-row justify-between items-center gap-6">
<div class="flex items-center gap-3">
<img alt="CDGM Futsal" class="h-8 w-auto object-contain brightness-200" src="${pageContext.request.contextPath}/img/logo.png">
<span class="font-bold text-white tracking-tight">CDGM <span class="text-primary font-black">FUTSAL</span></span>
</div>
<p class="text-text-secondary text-sm text-center">© 2026 CDGM Futsal — Sistema de Gestión de Torneos · SENA · KALYX SYSTEMS</p>
<div class="flex gap-6 text-sm">
<a class="text-text-secondary hover:text-white transition-colors" href="#">Privacidad</a>
<a class="text-text-secondary hover:text-white transition-colors" href="#">Términos</a>
<a class="text-text-secondary hover:text-white transition-colors" href="#">Soporte</a>
</div>
</div>
</footer>

<div id="loginModal" class="login-modal-backdrop fixed inset-0 z-[100] hidden items-center justify-center px-4">
  <div class="login-modal-card relative w-full max-w-md rounded-2xl p-6">
    <button type="button" data-close-login class="absolute right-4 top-4 flex h-9 w-9 items-center justify-center rounded-full border border-blue-500/30 bg-[#111d31] text-slate-300 transition-colors hover:border-blue-400 hover:text-white" aria-label="Cerrar modal">
      <span class="material-symbols-outlined text-xl">close</span>
    </button>

    <div class="mb-6 flex justify-center">
      <img class="h-16 w-auto rounded-xl object-contain ring-2 ring-blue-500/30" src="${pageContext.request.contextPath}/img/logo.png" alt="CDGM Futsal">
    </div>

    <p class="text-center text-sm font-semibold text-white">Iniciar sesión</p>
    <p class="mt-1 text-center text-xs text-slate-300">Selecciona tu rol y accede al sistema</p>
    <c:if test="${not empty loginError}">
      <p id="serverLoginError" class="modal-feedback is-error mt-4" role="alert"><c:out value="${loginError}"/></p>
    </c:if>

    <div class="mt-5 grid grid-cols-3 gap-2 text-center" data-role-group="loginForm">
      <button type="button" class="role-option text-[10px]" data-role="ADMINISTRADOR" aria-pressed="false">🛡️<br>Administrador</button>
      <button type="button" class="role-option is-active text-[10px]" data-role="ORGANIZADOR" aria-pressed="true">⚙️<br>Organizador</button>
      <button type="button" class="role-option text-[10px]" data-role="ARBITRO" aria-pressed="false">🏁<br>Árbitro</button>
      <button type="button" class="role-option text-[10px]" data-role="DELEGADO" aria-pressed="false">📋<br>Delegado</button>
      <button type="button" class="role-option text-[10px]" data-role="JUGADOR" aria-pressed="false">⚽<br>Jugador</button>
    </div>

    <form id="loginForm" action="${pageContext.request.contextPath}/login" method="POST" class="mt-6" novalidate>
      <input type="hidden" name="rol" value="ORGANIZADOR"/>
      <p id="loginStatus" class="modal-feedback is-error mb-4 hidden" role="alert" aria-live="polite"></p>
      <div id="loginCredentials">
        <label for="modal-email" class="mb-2 block text-xs font-medium text-slate-200">Correo electrónico</label>
        <input type="text" inputmode="email" autocomplete="email" id="modal-email" name="email" placeholder="Correo electrónico" required class="login-modal-field w-full rounded-lg border px-3 py-2.5 text-sm placeholder:text-slate-400 focus:outline-none"/>

        <label for="modal-password" class="mb-2 mt-4 block text-xs font-medium text-slate-200">Contraseña</label>
        <input type="password" id="modal-password" name="password" placeholder="••••••••" required class="login-modal-field w-full rounded-lg border px-3 py-2.5 text-sm placeholder:text-slate-400 focus:outline-none"/>

        <div class="mt-4 flex items-center gap-2 text-xs text-slate-200">
          <input type="checkbox" id="modal-rem" checked class="h-4 w-4 rounded border-slate-500 bg-[#081321] text-blue-500 focus:ring-blue-500"/>
          <label for="modal-rem">Recordarme</label>
          <span class="flex-1"></span>
          <button type="button" data-open-recovery class="border-0 bg-transparent p-0 text-blue-300 hover:text-blue-200">¿Olvidé mi contraseña?</button>
        </div>
      </div>
      <p id="playerGuestNotice" class="hidden mt-4 text-center text-sm text-slate-300"></p>

      <button id="loginSubmit" type="submit" class="login-modal-submit mt-6 w-full rounded-lg px-4 py-3 text-sm font-bold text-white transition-all">INGRESAR AL SISTEMA</button>
    </form>

    <hr class="my-5 border-slate-700"/>
    <p id="loginRegisterLink" class="text-center text-xs text-slate-300">¿No tienes cuenta? <button type="button" data-open-register class="border-0 bg-transparent p-0 text-blue-300 hover:text-blue-200">Regístrate aquí</button></p>
  </div>
</div>

<div id="recoveryModal" class="login-modal-backdrop fixed inset-0 z-[110] hidden items-center justify-center overflow-y-auto px-4 py-8">
  <div class="login-modal-card relative my-auto w-full max-w-md rounded-2xl p-6">
    <button type="button" data-close-modal aria-label="Cerrar modal" class="absolute right-4 top-4 flex h-9 w-9 items-center justify-center rounded-full border border-blue-500/30 bg-[#111d31] text-slate-300 transition-colors hover:border-blue-400 hover:text-white">
      <span class="material-symbols-outlined text-xl">close</span>
    </button>
    <div class="mb-5 flex justify-center">
      <img class="h-16 w-auto rounded-xl object-contain ring-2 ring-blue-500/30" src="${pageContext.request.contextPath}/img/logo.png" alt="CDGM Futsal">
    </div>
    <p class="text-center text-base font-semibold text-white">¿Olvidaste tu contraseña?</p>
    <p class="mt-2 text-center text-sm text-slate-300">Ingresa tu correo registrado para recibir el enlace de restablecimiento.</p>
    <p id="recoveryStatus" class="modal-feedback mt-4 hidden" role="status" aria-live="polite"></p>
    <form action="${pageContext.request.contextPath}/recuperar" method="POST" class="mt-6" data-modal-form="recovery" novalidate>
      <label for="recovery-email" class="mb-2 block text-sm font-medium">Correo electrónico</label>
      <input type="text" inputmode="email" autocomplete="email" id="recovery-email" name="email" placeholder="Correo electrónico" required class="login-modal-field w-full rounded-lg border px-3 py-3 text-sm placeholder:text-slate-400 focus:outline-none"/>
      <button type="submit" class="login-modal-submit mt-5 w-full rounded-lg px-4 py-3 text-sm font-bold text-white transition-all">ENVIAR ENLACE</button>
    </form>
    <p class="mt-5 text-center text-sm text-slate-300">¿Recordaste tu contraseña? <button type="button" data-show-login class="border-0 bg-transparent p-0 text-blue-300 hover:text-blue-200">Volver al inicio de sesión</button></p>
  </div>
</div>

<div id="registerModal" class="login-modal-backdrop fixed inset-0 z-[110] hidden items-center justify-center overflow-y-auto px-4 py-8">
  <div class="login-modal-card relative my-auto w-full max-w-lg rounded-2xl p-6">
    <button type="button" data-close-modal aria-label="Cerrar modal" class="absolute right-4 top-4 flex h-9 w-9 items-center justify-center rounded-full border border-blue-500/30 bg-[#111d31] text-slate-300 transition-colors hover:border-blue-400 hover:text-white">
      <span class="material-symbols-outlined text-xl">close</span>
    </button>
    <div class="mb-5 flex justify-center">
      <img class="h-16 w-auto rounded-xl object-contain ring-2 ring-blue-500/30" src="${pageContext.request.contextPath}/img/logo.png" alt="CDGM Futsal">
    </div>
    <p class="text-center text-base font-semibold text-white">Crear cuenta nueva</p>
    <p class="mt-2 text-center text-sm text-slate-300">Selecciona tu rol y completa tus datos.</p>
    <p id="registerStatus" class="modal-feedback mt-4 hidden" role="status" aria-live="polite"></p>
    <div class="mt-5 grid grid-cols-3 gap-2 text-center" data-role-group="modalRegistroForm">
      <button type="button" class="role-option is-active text-xs" data-role="ORGANIZADOR" aria-pressed="true">Organizador</button>
      <button type="button" class="role-option text-xs" data-role="JUGADOR" aria-pressed="false">Jugador</button>
      <button type="button" class="role-option text-xs" data-role="ARBITRO" aria-pressed="false">Árbitro</button>
    </div>
    <form id="modalRegistroForm" action="${pageContext.request.contextPath}/registro" method="POST" class="mt-5" data-modal-form="register" novalidate>
      <input type="hidden" name="rol" value="ORGANIZADOR"/>
      <label for="register-name" class="mb-2 block text-sm font-medium">Nombre completo</label>
      <input type="text" id="register-name" name="fullName" placeholder="Ingresa tu nombre y apellido" required class="login-modal-field w-full rounded-lg border px-3 py-3 text-sm placeholder:text-slate-400 focus:outline-none"/>

      <label for="register-email" class="mb-2 mt-4 block text-sm font-medium">Correo electrónico</label>
      <input type="text" inputmode="email" autocomplete="email" id="register-email" name="email" placeholder="Correo electrónico" required class="login-modal-field w-full rounded-lg border px-3 py-3 text-sm placeholder:text-slate-400 focus:outline-none"/>

      <label for="register-password" class="mb-2 mt-4 block text-sm font-medium">Contraseña</label>
      <input type="password" id="register-password" name="password" placeholder="Ingresa una contraseña" required class="login-modal-field w-full rounded-lg border px-3 py-3 text-sm placeholder:text-slate-400 focus:outline-none"/>

      <label for="register-confirm-password" class="mb-2 mt-4 block text-sm font-medium">Confirmar contraseña</label>
      <input type="password" id="register-confirm-password" name="confirmPassword" placeholder="••••••••" required class="login-modal-field w-full rounded-lg border px-3 py-3 text-sm placeholder:text-slate-400 focus:outline-none"/>

      <button type="submit" class="login-modal-submit mt-5 w-full rounded-lg px-4 py-3 text-sm font-bold text-white transition-all">REGISTRARSE</button>
    </form>
    <p class="mt-5 text-center text-sm text-slate-300">¿Ya tienes una cuenta? <button type="button" data-show-login class="border-0 bg-transparent p-0 text-blue-300 hover:text-blue-200">Inicia sesión</button></p>
  </div>
</div>

<script>
  const loginModal = document.getElementById('loginModal');
  const recoveryModal = document.getElementById('recoveryModal');
  const registerModal = document.getElementById('registerModal');
  const loginTriggers = document.querySelectorAll('[data-login-trigger]');
  const allModals = document.querySelectorAll('.login-modal-backdrop');

  function openLoginModal() {
    openModal(loginModal);
  }

  function openModal(modal) {
    if (!modal) return;
    allModals.forEach(function (item) {
      item.classList.add('hidden');
      item.classList.remove('flex');
    });
    modal.classList.remove('hidden');
    modal.classList.add('flex');
    document.body.classList.add('overflow-hidden');
  }

  function closeModal(modal) {
    if (!modal) return;
    modal.classList.add('hidden');
    modal.classList.remove('flex');
    if (Array.from(allModals).every(function (item) { return item.classList.contains('hidden'); })) {
      document.body.classList.remove('overflow-hidden');
    }
  }

  loginTriggers.forEach(function (button) {
    button.addEventListener('click', openLoginModal);
  });

  if (document.getElementById('serverLoginError')) {
    openLoginModal();
  }

  const loginForm = document.getElementById('loginForm');
  const loginCredentials = document.getElementById('loginCredentials');
  const playerGuestNotice = document.getElementById('playerGuestNotice');
  const loginSubmit = document.getElementById('loginSubmit');
  const loginRegisterLink = document.getElementById('loginRegisterLink');

  function updateLoginRole(rol) {
    // Taller 2: el jugador también inicia sesión con su cuenta (ya no hay acceso sin contraseña).
    const isPlayer = false;
    loginCredentials.classList.toggle('hidden', isPlayer);
    playerGuestNotice.classList.toggle('hidden', !isPlayer);
    loginRegisterLink.classList.toggle('hidden', isPlayer);
    document.getElementById('modal-email').required = !isPlayer;
    document.getElementById('modal-password').required = !isPlayer;
    loginSubmit.textContent = isPlayer ? 'ENTRAR COMO JUGADOR' : 'INGRESAR AL SISTEMA';
  }

  loginForm.addEventListener('submit', function (event) {
    const email = document.getElementById('modal-email');
    const password = document.getElementById('modal-password');
    const status = document.getElementById('loginStatus');
    const isPlayer = false;   // Taller 2: todos los roles validan correo y contraseña
    let message = '';

    if (!isPlayer && (!email.value.trim() || !password.value)) {
      message = 'Completa tu correo electrónico y contraseña.';
    }

    if (message) {
      event.preventDefault();
      status.textContent = message;
      status.classList.remove('hidden');
      status.focus();
    } else {
      status.textContent = '';
      status.classList.add('hidden');
    }
  });

  document.querySelectorAll('[data-open-recovery]').forEach(function (button) {
    button.addEventListener('click', function () { openModal(recoveryModal); });
  });

  document.querySelectorAll('[data-open-register]').forEach(function (button) {
    button.addEventListener('click', function () { openModal(registerModal); });
  });

  document.querySelectorAll('[data-show-login]').forEach(function (button) {
    button.addEventListener('click', openLoginModal);
  });

  document.querySelectorAll('.login-modal-backdrop [data-close-modal], #loginModal [data-close-login]').forEach(function (button) {
    button.addEventListener('click', function () {
      closeModal(button.closest('.login-modal-backdrop'));
    });
  });

  allModals.forEach(function (modal) {
    modal.addEventListener('click', function (event) {
      if (event.target === modal) closeModal(modal);
    });
  });

  document.addEventListener('keydown', function (event) {
    if (event.key === 'Escape') {
      allModals.forEach(function (modal) {
        if (!modal.classList.contains('hidden')) closeModal(modal);
      });
    }
  });

  document.querySelectorAll('[data-modal-form]').forEach(function (form) {
    form.addEventListener('submit', async function (event) {
      event.preventDefault();
      const formType = form.dataset.modalForm;
      const status = document.getElementById(formType === 'recovery' ? 'recoveryStatus' : 'registerStatus');
      const submitButton = form.querySelector('button[type="submit"]');
      let validationMessage = '';

      const emptyRequiredField = Array.from(form.querySelectorAll('[required]'))
        .find(function (field) { return !field.value.trim(); });

      if (emptyRequiredField) {
        validationMessage = 'Completa todos los campos obligatorios.';
        emptyRequiredField.focus();
      }

      if (formType === 'register') {
        const password = form.querySelector('#register-password');
        const confirmation = form.querySelector('#register-confirm-password');

        if (!validationMessage && !password.value) {
          validationMessage = 'Ingresa una contraseña.';
          password.focus();
        } else if (!validationMessage && password.value !== confirmation.value) {
          validationMessage = 'Las contraseñas no coinciden.';
          confirmation.focus();
        }
      }

      status.classList.remove('hidden');
      status.setAttribute('role', validationMessage ? 'alert' : 'status');
      status.classList.toggle('is-error', Boolean(validationMessage));
      if (validationMessage) {
        status.textContent = validationMessage;
        return;
      }

      submitButton.disabled = true;
      status.textContent = 'Enviando...';
      status.classList.remove('is-error');

      try {
        const response = await fetch(form.action, {
          method: 'POST',
          body: new URLSearchParams(new FormData(form)),
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8',
            'X-Requested-With': 'XMLHttpRequest'
          }
        });

        if (!response.ok) {
          const responseText = await response.text();
          const responseDocument = new DOMParser().parseFromString(responseText, 'text/html');
          const serverError = responseDocument.querySelector('.validation-error');
          throw new Error(serverError ? serverError.textContent.trim() : 'No se pudo completar la solicitud. Inténtalo de nuevo.');
        }

        if (formType === 'recovery') {
          const html = await response.text();
          const resultDocument = new DOMParser().parseFromString(html, 'text/html');
          const message = resultDocument.querySelector('.alert');
          if (!message) throw new Error('No se recibió la confirmación de recuperación.');
          status.textContent = message.textContent.trim();
          form.reset();
        } else {
          const dashboardPath = new URL(form.action, window.location.href).pathname.replace(/\/registro$/, '/dashboard');
          if (!response.redirected || !response.url.endsWith(dashboardPath)) {
            throw new Error('No se pudo completar el registro. Inténtalo nuevamente.');
          }
          window.location.assign(response.url);
        }
      } catch (error) {
        status.textContent = error.message || 'No se pudo completar la solicitud. Inténtalo de nuevo.';
        status.classList.add('is-error');
        status.setAttribute('role', 'alert');
      } finally {
        submitButton.disabled = false;
      }
    });
  });
</script>

<script>
  // Selector de rol: marca la opción elegida y la envía en el campo oculto "rol"
  document.querySelectorAll('[data-role-group]').forEach(function (group) {
    var form = document.getElementById(group.getAttribute('data-role-group'));
    var hidden = form ? form.querySelector('input[name="rol"]') : null;
    group.querySelectorAll('.role-option').forEach(function (btn) {
      btn.addEventListener('click', function () {
        group.querySelectorAll('.role-option').forEach(function (b) {
          b.classList.remove('is-active');
          b.setAttribute('aria-pressed', 'false');
        });
        btn.classList.add('is-active');
        btn.setAttribute('aria-pressed', 'true');
        if (hidden) {
          hidden.value = btn.getAttribute('data-role');
          if (form.id === 'loginForm') updateLoginRole(hidden.value);
        }
      });
    });
  });
</script>
</body></html>