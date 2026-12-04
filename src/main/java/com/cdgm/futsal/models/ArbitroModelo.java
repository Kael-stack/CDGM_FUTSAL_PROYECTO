package com.cdgm.futsal.models;

import java.sql.SQLException;

/**
 * ArbitroModelo  -  Paquete MODELS (acceso a datos de "arbitros")  ·  Taller 2
 * "partidos_dirigidos" cuenta los partidos En Vivo o Finalizados (igual que la vista v_arbitros).
 */
public class ArbitroModelo extends CrudModelo<Arbitro> {

    public ArbitroModelo() {
        super(Arbitro::desdeMapa);
    }

    @Override
    protected String consultaBase() {
        return "SELECT a.id_arbitro, a.id_usuario, a.nom_arbitro, a.documento, a.correo_arbitro, a.telefono, "
                + "a.nivel, a.licencia, a.estado_arbitro, "
                + "(SELECT COUNT(*) FROM partidos p WHERE p.id_arbitro = a.id_arbitro "
                + "AND p.estado_partido IN ('En Vivo','Finalizado')) AS partidos_dirigidos "
                + "FROM arbitros a";
    }

    @Override protected String columnaLlaveConsulta() { return "a.id_arbitro"; }
    @Override protected String ordenListado() { return "a.nom_arbitro"; }
    @Override protected String tabla() { return "arbitros"; }
    @Override protected String llavePrimaria() { return "id_arbitro"; }

    @Override
    public int insertar(Arbitro a) throws SQLException {
        return insertarYObtenerId("INSERT INTO arbitros (nom_arbitro, documento, correo_arbitro, telefono, nivel, "
                        + "licencia, estado_arbitro) VALUES (?, ?, ?, ?, ?, ?, ?)",
                a.getNomArbitro(), a.getDocumento(), a.getCorreoArbitro(), a.getTelefono(), a.getNivel(),
                a.getLicencia(), a.getEstadoArbitro());
    }

    @Override
    public int actualizar(Arbitro a) throws SQLException {
        return ejecutarComando("UPDATE arbitros SET nom_arbitro = ?, documento = ?, correo_arbitro = ?, "
                        + "telefono = ?, nivel = ?, licencia = ?, estado_arbitro = ? WHERE id_arbitro = ?",
                a.getNomArbitro(), a.getDocumento(), a.getCorreoArbitro(), a.getTelefono(), a.getNivel(),
                a.getLicencia(), a.getEstadoArbitro(), a.getIdArbitro());
    }
}
