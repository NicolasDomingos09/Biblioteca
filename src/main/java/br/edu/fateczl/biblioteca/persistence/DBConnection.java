package br.edu.fateczl.biblioteca.persistence;

import org.springframework.stereotype.Repository;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/*
    Aplicacao do SOLID
    SRP (Single Responsibility Principle) - Classe responsavel apenas por conectar ao banco de dados
    OCP (Open Closed Principle) - Passivel de expansao sem modificar codigo original
 */

@Repository
public class DBConnection {

    public Connection getConnection() throws ClassNotFoundException, SQLException {
        String databaseName = "biblioteca";
        String user = "user";
        String password = "Database123!";
        String host = "localhost";
        int port = 1433;

        Class.forName("net.sourceforge.jtds.jdbc.Driver");

        try {
            return DriverManager.getConnection(String.format("jdbc:jtds:sqlserver://%s:%d;databaseName=%s;user=%s;password=%s;", host, port, databaseName, user, password));
        } catch (SQLException e) {
            if (e.getMessage().contains("Connection refused")) {
                port = 14333;
                return DriverManager.getConnection(String.format("jdbc:jtds:sqlserver://%s:%d;databaseName=%s;user=%s;password=%s;", host, port, databaseName, user, password));
            }
        }
        return null;
    }
}
