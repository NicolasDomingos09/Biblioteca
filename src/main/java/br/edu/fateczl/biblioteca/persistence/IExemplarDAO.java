package br.edu.fateczl.biblioteca.persistence;

import br.edu.fateczl.biblioteca.model.Exemplar;

import java.sql.SQLException;
import java.util.List;

/*
    Aplicacao do SOLID
    SRP (Singles Responsibility Principle)
    ISP (Interface Segregation Principle)
    LSP (Liskov Substitution Principle) - Recebe exemplares sem alterar comportamento(classe abstrata mae)
 */
public interface IExemplarDAO <T extends Exemplar> {
    public T buscar(T t) throws SQLException, ClassNotFoundException;
    public List<T> listar() throws SQLException, ClassNotFoundException;
    public String inserir(T t) throws SQLException, ClassNotFoundException;
    public String atualizar(T t) throws SQLException, ClassNotFoundException;
    public String deletar(T t) throws SQLException, ClassNotFoundException;
}
