package com.cdgm.futsal.services;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Pattern;

/**
 * LectorFormulario  -  Paquete SERVICES  ·  Taller 2
 * Ayudante de ValidadorDatos: lee cada campo del formulario, revisa la regla
 * y deja el valor ya LIMPIO y con su TIPO correcto (Integer, LocalDate...)
 * dentro del mismo mapa. Si algo falla agrega el mensaje a la lista de errores.
 *
 *   LectorFormulario campos = new LectorFormulario(datos);
 *   campos.texto("nomEquipo", "El nombre del equipo", 100, true);
 *   campos.entero("dorsal", "El dorsal", 1, 99, true);
 *   return campos.errores();
 */
public class LectorFormulario {

    private static final Pattern PATRON_CORREO = Pattern.compile("^[\\w.+-]+@[\\w-]+(\\.[\\w-]+)+$");
    private static final Pattern PATRON_DOCUMENTO = Pattern.compile("^\\d{5,20}$");
    private static final Pattern PATRON_TELEFONO = Pattern.compile("^[+\\d][\\d\\s-]{6,19}$");

    private final Map<String, Object> datos;
    private final List<String> errores = new ArrayList<>();

    public LectorFormulario(Map<String, Object> datos) {
        this.datos = datos;
    }

    public List<String> errores() {
        return errores;
    }

    public void agregarError(String mensaje) {
        errores.add(mensaje);
    }

    /** Texto: quita espacios; vacío -> null. */
    public String texto(String campo, String etiqueta, int maximo, boolean requerido) {
        Object valor = datos.get(campo);
        String texto = valor == null ? "" : String.valueOf(valor).trim();
        if (texto.isEmpty()) {
            datos.put(campo, null);
            if (requerido) {
                errores.add(etiqueta + " es obligatorio.");
            }
            return null;
        }
        if (texto.length() > maximo) {
            errores.add(etiqueta + " admite máximo " + maximo + " caracteres.");
        }
        datos.put(campo, texto);
        return texto;
    }

    public String correo(String campo, String etiqueta, boolean requerido) {
        String correo = texto(campo, etiqueta, 150, requerido);
        if (correo != null) {
            correo = correo.toLowerCase();
            datos.put(campo, correo);
            if (!PATRON_CORREO.matcher(correo).matches()) {
                errores.add(etiqueta + " no tiene un formato válido.");
            }
        }
        return correo;
    }

    public String documento(String campo, String etiqueta, boolean requerido) {
        String documento = texto(campo, etiqueta, 20, requerido);
        if (documento != null && !PATRON_DOCUMENTO.matcher(documento).matches()) {
            errores.add(etiqueta + " debe tener solo números (5 a 20 dígitos).");
        }
        return documento;
    }

    public String telefono(String campo, String etiqueta) {
        String telefono = texto(campo, etiqueta, 20, false);
        if (telefono != null && !PATRON_TELEFONO.matcher(telefono).matches()) {
            errores.add(etiqueta + " no es válido.");
        }
        return telefono;
    }

    /** Valor de una lista cerrada (los ENUM de MySQL). Si no viene usa el valor por defecto. */
    public String opcion(String campo, String etiqueta, Set<String> opciones, String porDefecto) {
        String valor = texto(campo, etiqueta, 40, porDefecto == null);
        if (valor == null) {
            datos.put(campo, porDefecto);
            return porDefecto;
        }
        if (!opciones.contains(valor)) {
            errores.add(etiqueta + " debe ser uno de: " + String.join(", ", opciones) + ".");
        }
        return valor;
    }

    public Integer entero(String campo, String etiqueta, int minimo, int maximo, boolean requerido) {
        Object valor = datos.get(campo);
        String texto = valor == null ? "" : String.valueOf(valor).trim();
        if (texto.isEmpty()) {
            datos.put(campo, null);
            if (requerido) {
                errores.add(etiqueta + " es obligatorio.");
            }
            return null;
        }
        try {
            // Gson entrega los números de JSON como Double (10 -> 10.0)
            double numero = valor instanceof Number n ? n.doubleValue() : Double.parseDouble(texto);
            if (numero != Math.rint(numero)) {
                throw new NumberFormatException();
            }
            int entero = (int) numero;
            if (entero < minimo || entero > maximo) {
                errores.add(etiqueta + " debe estar entre " + minimo + " y " + maximo + ".");
            }
            datos.put(campo, entero);
            return entero;
        } catch (NumberFormatException errorNumero) {
            errores.add(etiqueta + " debe ser un número entero.");
            datos.put(campo, null);
            return null;
        }
    }

    /** Id de otra tabla (llave foránea). La BD confirma que exista (ErrorReferenciaInvalida). */
    public Integer id(String campo, String etiqueta, boolean requerido) {
        return entero(campo, etiqueta, 1, Integer.MAX_VALUE, requerido);
    }

    public BigDecimal dinero(String campo, String etiqueta, boolean requerido, boolean permitirCero) {
        Object valor = datos.get(campo);
        String texto = valor == null ? "" : String.valueOf(valor).replace("$", "").replace(".", "")
                .replace(",", ".").trim();
        if (valor instanceof Number numero) {
            texto = BigDecimal.valueOf(numero.doubleValue()).toPlainString();
        }
        if (texto.isEmpty()) {
            datos.put(campo, null);
            if (requerido) {
                errores.add(etiqueta + " es obligatorio.");
            }
            return null;
        }
        try {
            BigDecimal monto = new BigDecimal(texto);
            if (monto.signum() < 0 || (!permitirCero && monto.signum() == 0)) {
                errores.add(etiqueta + (permitirCero ? " no puede ser negativo." : " debe ser mayor que cero."));
            } else if (monto.compareTo(new BigDecimal("9999999999")) > 0) {
                errores.add(etiqueta + " es demasiado alto.");
            }
            datos.put(campo, monto);
            return monto;
        } catch (NumberFormatException errorNumero) {
            errores.add(etiqueta + " debe ser un valor numérico.");
            datos.put(campo, null);
            return null;
        }
    }

    /** Fecha AAAA-MM-DD (la que envía el input type="date"). */
    public LocalDate fecha(String campo, String etiqueta, boolean requerido) {
        String texto = texto(campo, etiqueta, 10, requerido);
        if (texto == null) {
            return null;
        }
        try {
            LocalDate fecha = LocalDate.parse(texto);
            datos.put(campo, fecha);
            return fecha;
        } catch (DateTimeParseException errorFecha) {
            errores.add(etiqueta + " no es una fecha válida.");
            datos.put(campo, null);
            return null;
        }
    }

    /** Hora HH:MM (la que envía el input type="time"). */
    public LocalTime hora(String campo, String etiqueta, boolean requerido) {
        String texto = texto(campo, etiqueta, 8, requerido);
        if (texto == null) {
            return null;
        }
        try {
            LocalTime hora = LocalTime.parse(texto.length() == 5 ? texto + ":00" : texto);
            datos.put(campo, hora);
            return hora;
        } catch (DateTimeParseException errorHora) {
            errores.add(etiqueta + " no es una hora válida.");
            datos.put(campo, null);
            return null;
        }
    }
}
