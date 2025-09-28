package br.edu.fateczl.biblioteca.controller;

import br.edu.fateczl.biblioteca.model.Exemplar;
import br.edu.fateczl.biblioteca.model.Livro;
import br.edu.fateczl.biblioteca.model.Revista;
import br.edu.fateczl.biblioteca.persistence.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/*
    Aplicacao do SOLID
    DIP (Dependency Inversion Principle)
    LSP (Liskov Substitution Principle)
 */
@Controller
public class ExemplarController {
    //DIP - Inversao de dependencia/injecao de dependencia
    @Autowired
    private LivroDAO livroDAO;

    //DIP - Inversao de dependencia/injecao de dependencia
    @Autowired
    private RevistaDAO revistaDAO;

    @RequestMapping(name = "exemplar", value = "/exemplar", method = RequestMethod.GET)
    public ModelAndView exemplarGet(@RequestParam Map<String, String> params, ModelMap model) {
        String acao = params.get("acao");
        String codigo = params.get("codigo");
        String saida = "";
        String identificacao = params.get("identificacao");

        String erro = "";
        //LSP - Substitui pela mae e ainda funciona da mesma forma
        List<Exemplar> exemplares = new ArrayList<>();

        Exemplar exemplar = null;
        IExemplarDAO dao = null;

        try {
            if (acao != null) {
                //identificar classe correta
                if (identificacao != null && identificacao.length() == 13) {
                    Livro livro = new Livro();
                    livro.setCodigo(codigo);
                    livro.setISBN(identificacao);
                    exemplar = livro;
                    dao = livroDAO;
                } else if (identificacao != null && identificacao.length() == 8) {
                    Revista revista = new Revista();
                    revista.setCodigo(codigo);
                    revista.setISSN(identificacao);
                    exemplar = revista;
                    dao = revistaDAO;
                }

                if (acao.equalsIgnoreCase("excluir")) {
                    exemplar = buscarExemplar(codigo);
                    if(exemplar.getClass().getSimpleName().equals("Livro")) {
                        dao = livroDAO;
                    } else {
                        dao = revistaDAO;
                    }
                    saida = dao.deletar(exemplar);
                    IListarExemplares<Exemplar> listar = getListarExemplares();
                    exemplares = listar.listarExemplares();
                    exemplar = null;
                } else {
                    exemplar = buscarExemplar(codigo);
                    exemplares = null;
                }
            }
        } catch (SQLException | ClassNotFoundException e) {
            erro = e.getMessage();
        } finally {
            model.addAttribute("erro", erro);
            model.addAttribute("saida", saida);
            model.addAttribute("exemplares", exemplares);
            model.addAttribute("exemplar", exemplar);
        }
        return new ModelAndView("exemplar");
    }

    @RequestMapping(name = "exemplar", value = "/exemplar", method = RequestMethod.POST)
    public ModelAndView exemplarPost(@RequestParam Map<String, String> params, ModelMap model) {
        String saida = "";
        String erro = "";

        String botaoInserir = "";
        String botaoAtualizar = "";
        String botaoListar = "";
        String botaoBuscar = "";
        String botaoExcluir = "";


        List<Exemplar> exemplares = new ArrayList<>();

        Exemplar exemplar = null;
        IExemplarDAO dao = null;

        try {
            String codigo = params.get("codigo");
            String nome = params.get("nome");
            String paginas = params.get("paginas");
            String identificacao = params.get("identificacao");
            String edicao = params.get("edicao");

            botaoInserir = params.get("botaoInserir");
            botaoAtualizar = params.get("botaoAtualizar");
            botaoBuscar = params.get("botaoBuscar");
            botaoListar = params.get("botaoListar");
            botaoExcluir = params.get("botaoExcluir");

            if (identificacao != null && identificacao.length() == 13) {
                Livro livro = new Livro();
                livro.setCodigo(codigo);
                livro.setNome(nome);
                livro.setQtPaginas(Integer.parseInt(paginas));
                livro.setISBN(identificacao);
                livro.setEdicao(edicao != null && !edicao.isEmpty() ? Integer.parseInt(edicao) : 0);
                exemplar = livro;
                dao = livroDAO;
            } else if (identificacao != null && identificacao.length() == 8) {
                Revista revista = new Revista();
                revista.setCodigo(codigo);
                revista.setNome(nome);
                revista.setQtPaginas(Integer.parseInt(paginas));
                revista.setISSN(identificacao);
                exemplar = revista;
                dao = revistaDAO;
            }

            if (botaoInserir != null) {
                saida = dao.inserir(exemplar);
            }

            if (botaoAtualizar != null) {
                saida = dao.atualizar(exemplar);
            }

            //Tratativas especiais para NPE do dao
            if (botaoBuscar != null) {
                exemplar = buscarExemplar(codigo);
            }

            if (botaoListar != null) {
                //Essa e a tal da programacao que tanto falam
                //Em algum pais do mundo isso deve ser proibido
                IListarExemplares<Exemplar> listar = getListarExemplares();

                exemplares = listar.listarExemplares();
            }

            if (botaoExcluir != null) {
                saida = dao.deletar(exemplar);
                exemplares = dao.listar();

                exemplar = null;
            }

        } catch (SQLException | ClassNotFoundException e) {
            erro = e.getMessage();
            if (erro.contains("input string")) {
                erro = "Preencha os campos corretamente";
            }
        } finally {
            if (botaoBuscar == null)
                exemplar = null;

            if (botaoListar == null)
                exemplares = null;

            model.addAttribute("erro", erro);
            model.addAttribute("saida", saida);
            model.addAttribute("exemplar", exemplar);
            model.addAttribute("exemplares", exemplares);
        }
        return new ModelAndView("exemplar");
    }

    private IListarExemplares<Exemplar> getListarExemplares() {
        return () -> {
            DBConnection dbConnection = new DBConnection();
            String sql = "SELECT * FROM v_exemplares";
            try (Connection conn = dbConnection.getConnection();
                 PreparedStatement stmt = conn.prepareStatement(sql);
                 ResultSet rs = stmt.executeQuery()) {
                List<Exemplar> lista = new ArrayList<>();

                while (rs.next()) {
                    if (rs.getString("tipo").equals("Livro")) {
                        Livro livro = new Livro();

                        livro.setCodigo(rs.getString("codigo"));
                        livro.setNome(rs.getString("nome"));
                        livro.setQtPaginas(rs.getInt("páginas"));
                        livro.setISBN(rs.getString("identificacao"));
                        livro.setEdicao(rs.getInt("edicao"));

                        lista.add(livro);

                    } else {
                        Revista revista = new Revista();

                        revista.setCodigo(rs.getString("codigo"));
                        revista.setNome(rs.getString("nome"));
                        revista.setQtPaginas(rs.getInt("páginas"));
                        revista.setISSN(rs.getString("identificacao"));

                        lista.add(revista);
                    }
                }
                return lista;
            }
        };
    }

    private Exemplar buscarExemplar(String codigo) throws SQLException, ClassNotFoundException {
        Livro livro = new Livro();
        livro.setCodigo(codigo);
        Exemplar exemplar = livro;
        IExemplarDAO dao = livroDAO;

        if (dao.buscar(exemplar).getNome() == null) {
            dao = revistaDAO;
            livro = null;
            Revista revista = new Revista();
            revista.setCodigo(codigo);
            exemplar = revista;
        }
        return exemplar = dao.buscar(exemplar);
    }
}
