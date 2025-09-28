package br.edu.fateczl.biblioteca.persistence;

import java.sql.SQLException;
import java.util.List;

/*
    Aplicacao do SOLID
    SRP (Singles Responsibility Principle)
    ISP (Interface Segregation Principle)
 */
public interface IListarExemplares<Exemplar> {
    public List<Exemplar> listarExemplares() throws SQLException, ClassNotFoundException;
}
