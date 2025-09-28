package br.edu.fateczl.biblioteca.model;


import lombok.*;

/*
    Aplicacao do SOLID
    SRP (Single Responsibility Principle) - Classe so conhece a si mesma
    OCP (Open Closed Principle) - Passivel de expansao
 */

@Data
@AllArgsConstructor
@NoArgsConstructor
public abstract class Exemplar {
    private String codigo;
    private String nome;
    private int qtPaginas;
}
