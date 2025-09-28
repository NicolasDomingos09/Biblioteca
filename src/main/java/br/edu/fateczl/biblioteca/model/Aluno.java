package br.edu.fateczl.biblioteca.model;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/*
    Aplicacao do SOLID
    SRP (Single Responsibility Principle) - Classe so conhece a si mesma
    OCP (Open Closed Principle) - Passivel de expansao
 */

@Data
@AllArgsConstructor
@NoArgsConstructor
public class Aluno {
    private String RA;
    private String CPF;
    private String nome;
    private String sobrenome;
    private String email;
    private String senha;
}
