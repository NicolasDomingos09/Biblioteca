package br.edu.fateczl.biblioteca.persistence;

import br.edu.fateczl.biblioteca.model.Aluno;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/*
    Aplicacao do SOLID
    SRP (Singles Responsibility Principle) - Responsavel somente pela persistencia do aluno
    OCP (Open Closed Principle) - Aberta para expansao sem modificacao do codigo original
    DIP (Dependency Inversion Principle) - Dependencias injetadas
 */

@Repository
public class AlunoDAO implements ICrud<Aluno> {
    // DIP - Inversao de dependencia/injecao de dependencia
    @Autowired
    private DBConnection dbConnection;

    @Override
    public Aluno buscar(Aluno aluno) throws SQLException, ClassNotFoundException {
        String sql = "SELECT * FROM Aluno WHERE CPF = ?";
        try (Connection conn = dbConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);) {
            stmt.setString(1, aluno.getCPF());

            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                aluno.setRA(rs.getString("RA"));
                aluno.setNome(rs.getString("nome"));
                aluno.setSobrenome(rs.getString("sobrenome"));
                aluno.setEmail(rs.getString("email"));
                aluno.setSenha(rs.getString("senha"));
            }
            rs.close();
        }
        return aluno;
    }

    @Override
    public List<Aluno> listar() throws SQLException, ClassNotFoundException {
        String sql = "SELECT * FROM Aluno";
        List<Aluno> alunos = new ArrayList<>();
        try (Connection conn = dbConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                Aluno a = new Aluno();
                a.setCPF(rs.getString("CPF"));
                a.setRA(rs.getString("RA"));
                a.setNome(rs.getString("nome"));
                a.setSobrenome(rs.getString("sobrenome"));
                a.setEmail(rs.getString("email"));
                a.setSenha(rs.getString("senha"));

                alunos.add(a);
            }
        }
        return alunos;
    }

    @Override
    public String inserir(Aluno aluno) throws SQLException, ClassNotFoundException {
        String sql = "{CALL sp_aluno(?, ?, ?, ?, ?, ?, ?)}";
        try (Connection conn = dbConnection.getConnection();
             CallableStatement cs = conn.prepareCall(sql)) {

            cs.setString(1, "I");
            return callAluno(aluno, cs);
        }
    }

    @Override
    public String atualizar(Aluno aluno) throws SQLException, ClassNotFoundException {
        String sql = "{CALL sp_aluno(?, ?, ?, ?, ?, ?, ?)}";
        try (Connection conn = dbConnection.getConnection();
             CallableStatement cs = conn.prepareCall(sql)) {

            cs.setString(1, "A");
            return callAluno(aluno, cs);
        }
    }

    public String login(Aluno aluno) throws SQLException, ClassNotFoundException {
        String sql = "{CALL sp_login (?, ?, ?)}";
        try (Connection conn = dbConnection.getConnection();
             CallableStatement cs = conn.prepareCall(sql)) {

            cs.setString(1, aluno.getEmail());
            cs.setString(2, aluno.getSenha());
            cs.registerOutParameter(3, Types.VARCHAR);
            cs.execute();

            String saida = cs.getString(3);
            cs.close();
            return saida;
        }
    }

    private String callAluno(Aluno aluno, CallableStatement cs) throws SQLException {
        cs.setString(2, aluno.getRA());
        cs.setString(3, aluno.getCPF());
        cs.setString(4, aluno.getNome());
        cs.setString(5, aluno.getSobrenome());
        cs.setString(6, aluno.getSenha());
        cs.registerOutParameter(7, Types.VARCHAR);

        cs.execute();

        String saida = cs.getString(7);
        cs.close();
        return saida;
    }
}
