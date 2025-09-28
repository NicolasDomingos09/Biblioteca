<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html data-bs-theme="dark">
<head>
    <meta charset="UTF-8">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.7/dist/css/bootstrap.min.css" rel="stylesheet"
          integrity="sha384-LN+7fdVzj6u52u30Kp6M/trliBMCMKTyK833zpbD+pXdCLuTusPj697FH4R/5mcr" crossorigin="anonymous">
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.7/dist/js/bootstrap.bundle.min.js"
            integrity="sha384-ndDqU0Gzau9qJ1lfW4pNLlhNTkCfHzAVBReH9diLvGRem5+R9g2FzA8ZGN954O5Q" crossorigin="anonymous"></script>
    <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.7.1/jquery.min.js"></script>
    <title>Controle de Exemplares</title>
</head>
<body>
<div align="center">
    <jsp:include page="menu.jsp"/>
</div>
<div align="center" class="container">
    <h1 class="my-3">Controle de Exemplares</h1>
    <h5 class="my-3"> Biblioteca Institucional</h5>


    <form action="exemplar" method="post" class="w-50">
        <input type="submit" id="botaoListar" name="botaoListar" value="Exibir Lista de Exemplares"
               class="btn my-3 w-100" style="--bs-btn-bg: #765a7c; --bs-btn-hover-bg: #917b96">

        <%--Codigo Input--%>
        <div class="input-group mb-2">
            <span class="input-group-text" id="addon1">#</span>
            <input type="text" class="form-control" id="codigo" name="codigo"
                   value='<c:out value="${exemplar.codigo}"/>'
                   placeholder="Codigo do Exemplar">
            <input type="submit" value="Buscar" id="botaoBuscar" name="botaoBuscar"  class="btn btn-outline-secondary">
        </div>

        <%--Nome Input--%>
        <div class="input-group mb-2">
            <span class="input-group-text" id="addon2">Nome</span>
            <input type="text" class="form-control" id="nome" name="nome"
                   value='<c:out value="${exemplar.nome}"/>'
                   placeholder="Nome do Exemplar">
        </div>

        <%--Paginas Input--%>
        <div class="input-group mb-2">
            <span class="input-group-text" id="addon3">Páginas</span>
            <input type="text" class="form-control" id="paginas" name="paginas"
                   value='<c:out value="${exemplar.qtPaginas}"/>'
                   placeholder="Número de páginas do Exemplar">
        </div>

        <%--Identificacao Input--%>
        <div class="input-group mb-2">
            <span class="input-group-text" id="addon4">Identificação</span>
            <input type="text" id="identificacao" name="identificacao"
                   value="<c:if test='${exemplar.getClass().getSimpleName() == "Livro"}'><c:out value='${exemplar.ISBN}'/></c:if><c:if test='${exemplar.getClass().getSimpleName() == "Revista"}'><c:out value='${exemplar.ISSN}'/></c:if>"
                   class="form-control" placeholder="ISBN ou ISSN">
        </div>

        <%--Edicao Input (começa escondido)--%>
        <div class="input-group mb-2" id="campoEdicao" style="display:none;">
            <span class="input-group-text" id="addon5">Edição</span>
            <input type="text" class="form-control" id="edicao" name="edicao"
                   value='<c:if test="${exemplar.getClass().getSimpleName() == 'Livro'}"><c:out value="${exemplar.edicao}"/></c:if>'
                   placeholder="Edição do Livro">
        </div>

        <%--Botoes--%>
        <div class="row my-5">
            <div class="col">
                <input type="submit" id="botaoInserir" name="botaoInserir"
                       value="Cadastrar Exemplar" class="btn w-100" style="--bs-btn-bg: #713c7c; --bs-btn-hover-bg: #8d6396">
            </div>

            <div class="col">
                <input type="submit" id="botaoAtualizar" name="botaoAtualizar"
                       value="Atualizar Dados" class="btn w-100" style="--bs-btn-bg: #593261; --bs-btn-hover-bg: #7a5b81">
            </div>

            <div class="col">
                <input type="submit" id="botaoExcluir" name="botaoExcluir"
                       value="Excluir Exemplar" class="btn w-100" style="--bs-btn-bg: #61323f; --bs-btn-hover-bg: #815b65">
            </div>
        </div>

        <%--Erros e saídas--%>
        <div class="conteiner" align="center">
            <c:if test="${not empty saida }">
                <h4 style="color: #63d269;"><c:out value="${saida }"/></h4>
            </c:if>
        </div>
        <div class="conteiner" align="center">
            <c:if test="${not empty erro }">
                <h4 style="color: #fc3c3c;"><c:out value="${erro }"/></h4>
            </c:if>
        </div>
    </form>

    <%--Tabela do banco--%>
    <div class="container" align="center">
        <c:if test="${not empty exemplares}">
            <table class="table table-dark table-striped">
                <thead>
                <tr>
                    <th>Codigo</th>
                    <th>Nome</th>
                    <th>Páginas</th>
                    <th>ISBN/ISSN</th>
                    <th>Edição (Livro)</th>
                    <th></th>
                    <th></th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="e" items="${exemplares}">
                    <tr>
                        <td>${e.codigo}</td>
                        <td>${e.nome}</td>
                        <td>${e.qtPaginas}</td>
                        <td>
                            <c:choose>
                                <c:when test="${e.getClass().getSimpleName() == 'Livro'}">ISBN: ${e.ISBN}</c:when>
                                <c:otherwise>ISSN: ${e.ISSN}</c:otherwise>
                            </c:choose>
                        </td>
                        <td><c:choose>
                                <c:when test="${e.getClass().getSimpleName() == 'Livro'}">${e.edicao}</c:when>
                                <c:otherwise>Não possui</c:otherwise>
                            </c:choose></td>

                        <td><a href="exemplar?acao=editar&codigo=${e.codigo}">EDITAR</a></td>
                        <td><a href="exemplar?acao=excluir&codigo=${e.codigo}">EXCLUIR</a></td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </c:if>
    </div>


    <%--Script para alterar visibilidade do campo edicao do livro--%>
    <script>
        const identificacaoInput = document.getElementById("identificacao");
        const campoEdicao = document.getElementById("campoEdicao");

        identificacaoInput.addEventListener("input", () => {
            if (identificacaoInput.value.length === 13) {
                campoEdicao.style.display = "flex";
            } else {
                campoEdicao.style.display = "none";
            }
        });
    </script>
</body>
</html>
