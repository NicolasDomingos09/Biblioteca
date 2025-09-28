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
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Controller
public class AlunoController {

    @Autowired
    private AlunoDAO alunoDAO;

    //Neste padrao, tudo que eh por link {href} eh um get enquanto tudo que eh por submit e um post
    @RequestMapping(name = "aluno", value = "/aluno", method = RequestMethod.GET)
    public ModelAndView alunoGet(@RequestParam Map<String, String> params, ModelMap model) {
        String acao = params.get("acao");
        String cpf = params.get("CPF");

        Aluno a = new Aluno();
        String erro = "";
        List<Aluno> alunos = new ArrayList<>();

        try {
            if (acao != null) {
                a.setCPF(cpf);

                a = alunoDAO.buscar(a);
                alunos = null;
            }

        } catch (SQLException | ClassNotFoundException e) {
            erro = e.getMessage();
        } finally {
            model.addAttribute("erro", erro);
            model.addAttribute("aluno", a);
            model.addAttribute("alunos", alunos);
        }
        return new ModelAndView("aluno");
    }

    @RequestMapping(name = "aluno", value = "/aluno", method = RequestMethod.POST)
    public ModelAndView alunoPost(@RequestParam Map<String, String> params, ModelMap model) {
        String saida = "";
        String erro = "";
        Aluno a = new Aluno();
        List<Aluno> alunos = new ArrayList<>();
        String botaoInserir = "";
        String botaoAtualizar = "";
        String botaoBuscar = "";
        String botaoListar = "";

        try {
            String cpf = params.get("CPF");
            String ra = params.get("RA");
            String nome = params.get("nome");
            String sobrenome = params.get("sobrenome");
            String senha = params.get("senha");
            String confirmSenha = params.get("confirmSenha");

            botaoInserir = params.get("botaoInserir");
            botaoAtualizar = params.get("botaoAtualizar");
            botaoBuscar = params.get("botaoBuscar");
            botaoListar = params.get("botaoListar");

            if (botaoListar == null)
                a.setCPF(cpf);

            if (botaoInserir != null || botaoAtualizar != null) {
                if (senha.equals(confirmSenha)) {
                    a.setRA(ra);
                    a.setNome(nome);
                    a.setSobrenome(sobrenome);
                    a.setSenha(senha);
                } else {
                    erro = "As senhas nao condizem";
                }
            }

            if (botaoInserir != null) {
                saida = alunoDAO.inserir(a);
            }

            if (botaoAtualizar != null) {
                saida = alunoDAO.atualizar(a);
            }

            if (botaoBuscar != null) {
                a = alunoDAO.buscar(a);
            }

            if (botaoListar != null) {
                alunos = alunoDAO.listar();
            }
        } catch (SQLException | ClassNotFoundException e) {
            erro = e.getMessage();
            if (erro.contains("input string")) {
                erro = "Preencha os campos corretamente";
            }
        } finally {
            if (botaoBuscar == null)
                a = null;

            if (botaoListar == null)
                alunos = null;

            model.addAttribute("erro", erro);
            model.addAttribute("saida", saida);
            model.addAttribute("aluno", a);
            model.addAttribute("alunos", alunos);
        }
        return new ModelAndView("aluno");
    }
}
