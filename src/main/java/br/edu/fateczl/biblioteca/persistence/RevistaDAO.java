package br.edu.fateczl.biblioteca.persistence;

import br.edu.fateczl.biblioteca.model.Revista;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/*
    Aplicacao do SOLID
    SRP (Singles Responsibility Principle) - Responsavel somente pela persistencia da revista
    OCP (Open Closed Principle) - Passivel de expansao sem modificacao do codigo original
    DIP (Dependency Inversion Principle) - Dependencias injetadas
 */

@Repository
public class RevistaDAO implements IExemplarDAO<Revista> {

    //DIP - Inversao de dependencia/Injecao de dependencia
    @Autowired
    private DBConnection dbConnection;

    @Override
    public Revista buscar(Revista revista) throws SQLException, ClassNotFoundException {
        String sql = "SELECT * FROM v_revista WHERE codigo = ?";
        try (Connection conn = dbConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);) {
            stmt.setString(1, revista.getCodigo());

            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                revista.setNome(rs.getString("nome"));
                revista.setQtPaginas(rs.getInt("qt_paginas"));
                revista.setISSN(rs.getString("ISSN"));
            }
            rs.close();
        }
        return revista;
    }

    @Override
    public List<Revista> listar() throws SQLException, ClassNotFoundException {
        String sql = "SELECT * FROM v_revista";
        try (Connection conn = dbConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            List<Revista> revistas = new ArrayList<>();
            while (rs.next()) {
                Revista r = new Revista();
                r.setCodigo(rs.getString("codigo"));
                r.setNome(rs.getString("nome"));
                r.setQtPaginas(rs.getInt("qt_paginas"));
                r.setISSN(rs.getString("ISSN"));

                revistas.add(r);
            }
            rs.close();
            return revistas;
    }
        }

    @Override
    public String inserir(Revista revista) throws SQLException, ClassNotFoundException {
        String sql = "{CALL sp_exemplar(?, ?, ?, ?, ?, ?, ?)}";
            try (Connection conn = dbConnection.getConnection();
                 CallableStatement cs = conn.prepareCall(sql)) {
                cs.setString(1, "I");
                return callExemplar(revista, cs);
            }
    }

    @Override
    public String atualizar(Revista revista) throws SQLException, ClassNotFoundException {
        String sql = "{CALL sp_exemplar(?, ?, ?, ?, ?, ?, ?)}";
            try (Connection conn = dbConnection.getConnection();
                 CallableStatement cs = conn.prepareCall(sql)) {
                cs.setString(1, "A");
                return callExemplar(revista, cs);
            }
    }

    @Override
    public String deletar(Revista revista) throws SQLException, ClassNotFoundException {
        String sql = "{CALL sp_exemplar(?, ?, ?, ?, ?, ?, ?)}";
            try (Connection conn = dbConnection.getConnection();
                 CallableStatement cs = conn.prepareCall(sql)) {
                cs.setString(1, "D");
                cs.setString(2, revista.getCodigo());

                cs.setNull(3, Types.VARCHAR);
                cs.setNull(4, Types.VARCHAR);
                cs.setString(5, revista.getISSN());
                cs.setNull(6, Types.VARCHAR);

                cs.registerOutParameter(7, Types.VARCHAR);
                cs.execute();

                String saida = cs.getString(7);
                cs.close();
                return saida;
            }
    }

     private String callExemplar(Revista revista, CallableStatement cs) throws SQLException {
        cs.setString(2, revista.getCodigo());
        cs.setString(3, revista.getNome());
        cs.setInt(4, revista.getQtPaginas());
        cs.setString(5, revista.getISSN());
        cs.setNull(6, Types.VARCHAR);

        cs.registerOutParameter(7, Types.VARCHAR);
        cs.execute();
        return cs.getString(7);
    }
}
