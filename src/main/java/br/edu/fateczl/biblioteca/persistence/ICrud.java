package br.edu.fateczl.biblioteca.persistence;

import java.sql.SQLException;
import java.util.List;

/*
    Aplicacao do SOLID
    SRP (Singles Responsibility Principle)
    ISP (Interface Segregation Principle)
 */
public interface ICrud<T> {
    public T buscar(T t) throws SQLException, ClassNotFoundException;
    public List<T> listar() throws SQLException, ClassNotFoundException;
    public String inserir(T t) throws SQLException, ClassNotFoundException;
    public String atualizar(T t) throws SQLException, ClassNotFoundException;
}
