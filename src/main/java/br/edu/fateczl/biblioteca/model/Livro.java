package br.edu.fateczl.biblioteca.model;


import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.EqualsAndHashCode;
import lombok.NoArgsConstructor;

/*
    Aplicacao do SOLID
    SRP (Single Responsibility Principle) - Classe so conhece a si mesma
    OCP (Open Closed Principle) - Passivel de expansao
 */

@EqualsAndHashCode(callSuper = true)
@Data
@AllArgsConstructor
@NoArgsConstructor
public class Livro extends Exemplar {
    private String ISBN;
    private int edicao;
}
