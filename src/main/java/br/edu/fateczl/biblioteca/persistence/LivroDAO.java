package br.edu.fateczl.biblioteca.persistence;

import br.edu.fateczl.biblioteca.model.Livro;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/*
    Aplicacao do SOLID
    SRP (Singles Responsibility Principle) - Responsavel somente pela persistencia dos livros
    OCP (Open Closed Principle) - Aberta para expansao sem modificacao do codigo original
    DIP (Dependency Inversion Principle) - Dependencias injetadas
 */

@Repository
public class LivroDAO implements IExemplarDAO<Livro> {

    //DIP - Inversao de dependencia/injecao de dependencia
    @Autowired
    private DBConnection dbConnection;

    @Override
    public Livro buscar(Livro livro) throws SQLException, ClassNotFoundException {
        String sql = "SELECT * FROM v_livro WHERE codigo = ?";
        try (Connection conn = dbConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);) {
            stmt.setString(1, livro.getCodigo());

            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                livro.setNome(rs.getString("nome"));
                livro.setQtPaginas(rs.getInt("qt_paginas"));
                livro.setISBN(rs.getString("isbn"));
                livro.setEdicao(rs.getInt("edicao"));
            }
            rs.close();
        }
        return livro;
    }

    @Override
    public List<Livro> listar() throws SQLException, ClassNotFoundException {
        String sql = "SELECT * FROM v_livro";
        try (Connection conn = dbConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            List<Livro> livros = new ArrayList<>();
            while (rs.next()) {
                Livro l = new Livro();
                l.setCodigo(rs.getString("codigo"));
                l.setNome(rs.getString("nome"));
                l.setQtPaginas(rs.getInt("qt_paginas"));
                l.setISBN(rs.getString("isbn"));
                l.setEdicao(rs.getInt("edicao"));

                livros.add(l);
            }
            rs.close();
            return livros;
        }
    }

    @Override
    public String inserir(Livro livro) throws SQLException, ClassNotFoundException {
            String sql = "{CALL sp_exemplar(?, ?, ?, ?, ?, ?, ?)}";
            try (Connection conn = dbConnection.getConnection();
                 CallableStatement cs = conn.prepareCall(sql)) {
                cs.setString(1, "I");
                return callExemplar(livro, cs);
            }
    }

    @Override
    public String atualizar(Livro livro) throws SQLException, ClassNotFoundException {
        String sql = "{CALL sp_exemplar(?, ?, ?, ?, ?, ?, ?)}";
            try (Connection conn = dbConnection.getConnection();
                 CallableStatement cs = conn.prepareCall(sql)) {
                cs.setString(1, "A");
                return callExemplar(livro, cs);
            }
    }


    @Override
    public String deletar(Livro livro) throws SQLException, ClassNotFoundException {
        String sql = "{CALL sp_exemplar(?, ?, ?, ?, ?, ?, ?)}";
            try (Connection conn = dbConnection.getConnection();
                 CallableStatement cs = conn.prepareCall(sql)) {
                cs.setString(1, "D");
                cs.setString(2, livro.getCodigo());

                cs.setNull(3, Types.VARCHAR);
                cs.setNull(4, Types.VARCHAR);
                cs.setString(5, livro.getISBN());
                cs.setNull(6, Types.VARCHAR);

                cs.registerOutParameter(7, Types.VARCHAR);
                cs.execute();

                String saida = cs.getString(7);
                cs.close();
                return saida;
            }
    }

    private String callExemplar(Livro livro, CallableStatement cs) throws SQLException {
        cs.setString(2, livro.getCodigo());
        cs.setString(3, livro.getNome());
        cs.setInt(4, livro.getQtPaginas());
        cs.setString(5, livro.getISBN());
        cs.setInt(6, livro.getEdicao());

        cs.registerOutParameter(7, Types.VARCHAR);
        cs.execute();
        return cs.getString(7);
    }
}
