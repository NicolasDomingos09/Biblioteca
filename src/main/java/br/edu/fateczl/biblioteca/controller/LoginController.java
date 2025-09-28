package br.edu.fateczl.biblioteca.controller;

import br.edu.fateczl.biblioteca.model.Aluno;
import br.edu.fateczl.biblioteca.persistence.AlunoDAO;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;

import java.sql.SQLException;
import java.util.Map;


/*
    Aplicacao do SOLID
    SRP (Singles Responsibility Principle) - Classe responsavel pelo controle de login
    DIP (Dependency Inversion Principle)
 */

@Controller
public class LoginController {
    //DIP - Inversao de dependencia/injecao de dependencia
    @Autowired
    AlunoDAO alunoDAO;

    @RequestMapping(name = "login", value = "/login", method = RequestMethod.GET)
    public ModelAndView loginGet(@RequestParam Map<String, String> params, ModelMap model) {
        return new ModelAndView("login");
    }

    @RequestMapping(name = "login", value = "/login", method = RequestMethod.POST)
    public ModelAndView loginPost(@RequestParam Map<String, String> params, ModelMap model) {
        String email = params.get("email");
        String senha = params.get("senha");
        Aluno aluno = new Aluno();

        String erro = "";
        String saida = "";
        try {
            aluno.setEmail(email);
            aluno.setSenha(senha);

            saida = alunoDAO.login(aluno);

        } catch (SQLException | ClassNotFoundException e) {
            erro = e.getMessage();
        } finally {
            model.addAttribute("saida", saida);
            model.addAttribute("erro", erro);
            model.addAttribute("aluno", aluno);
        }

        if (erro.isEmpty() && saida.contains("Login aprovado")) {
            return new ModelAndView("exemplar");
        }

        return new ModelAndView("login");
    }

}
