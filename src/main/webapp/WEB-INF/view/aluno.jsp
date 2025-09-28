<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html data-bs-theme="dark">
<head>
    <meta charset="UTF-8">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.7/dist/css/bootstrap.min.css" rel="stylesheet"
          integrity="sha384-LN+7fdVzj6u52u30Kp6M/trliBMCMKTyK833zpbD+pXdCLuTusPj697FH4R/5mcr" crossorigin="anonymous">
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.7/dist/js/bootstrap.bundle.min.js"
            integrity="sha384-ndDqU0Gzau9qJ1lfW4pNLlhNTkCfHzAVBReH9diLvGRem5+R9g2FzA8ZGN954O5Q" crossorigin="anonymous"></script>
    <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.7.1/jquery.min.js"></script>
    <title>Controle de Alunos</title>
</head>
<body>
<div align="center">
    <jsp:include page="menu.jsp"/>
</div>

<%--Form de cadastro--%>
<div align="center" class="container">
    <h1 class="my-3">Controle de Alunos</h1>
    <h5 class="my-3"> Biblioteca Institucional</h5>


    <form action="aluno" method="post" class="w-50">

        <input type="submit" id="botaoListar" name="botaoListar" value="Exibir Lista de Alunos"
               class="btn my-3 w-100" style="--bs-btn-bg: #765a7c; --bs-btn-hover-bg: #917b96">

        <%--CPF Input--%>
        <div class="input-group mb-2">
            <span class="input-group-text" id="addon1">CPF</span>
            <input type="text" class="form-control" placeholder="CPF do Aluno" id="CPF" name="CPF" value='<c:out value="${aluno.CPF}"/>'/>
            <input type="submit" value="Buscar" id="botaoBuscar" name="botaoBuscar" class="btn btn-outline-secondary">
        </div>

        <%--RA Input
            Readonly porque o RA é carregado no banco de acordo com a regra de negocio
        --%>
        <div class="input-group mb-2">
            <span class="input-group-text" id="addon2">RA</span>
            <input type="text" class="form-control" id="RA" name="RA" value='<c:out value="${aluno.RA}"/>' placeholder="RA do Aluno" readonly>
        </div>

        <%--Nome Input--%>
        <div class="input-group mb-2">
            <span class="input-group-text" id="addon3">Nome</span>
            <input type="text" class="form-control" placeholder="Nome do aluno"
                   id="nome" name="nome" value='<c:out value="${aluno.nome}"/>'>
        </div>

        <%--Sobrenome Input--%>
        <div class="input-group mb-2">
            <span class="input-group-text" id="addon4">Sobrenome</span>
            <input type="text" class="form-control" placeholder="Sobrenome do aluno" id="sobrenome" name="sobrenome"
                   value='<c:out value="${aluno.sobrenome}"/>'>
        </div>

        <%--Email Input
            Readonly porque o email é criado no banco tambem pela regra de negocio
        --%>
        <div class="input-group mb-2">
            <span class="input-group-text" id="addon5">e-mail</span>
            <input type="text" class="form-control" placeholder="Email do aluno" readonly
                   id="email" name="email" value='<c:out value="${aluno.email}"/>'>
        </div>

        <%--Senha Input--%>
        <div class="input-group mb-2">
            <span class="input-group-text">Senha</span>
            <input type="password" id="senha" name="senha" value='<c:out value="${aluno.senha}"/>'
                   class="form-control" placeholder="Senha do aluno">
            <button class="btn btn-outline-secondary" type="button" onclick="toggleSenha('senha', this)">
                <i class="bi bi-eye"></i>
            </button>
        </div>

        <%--Confirmacao Senha Input--%>
        <div class="input-group mb-5">
            <span class="input-group-text">Confirmação da Senha</span>
            <input type="password" id="confirmSenha" name="confirmSenha" class="form-control" placeholder="Senha do aluno">
            <button class="btn btn-outline-secondary" type="button" onclick="toggleSenha('confirmSenha', this)">
                <i class="bi bi-eye"></i>
            </button>
        </div>

        <%--Mensagem de erro para senhas diferentes--%>
        <div id="erro" class="text-danger"></div>

        <%--Botoes--%>
        <div class="row">
            <div class="col">
                <input type="submit" id="botaoInserir" name="botaoInserir"
                       value="Cadastrar Aluno" class="btn w-100" style="--bs-btn-bg: #713c7c; --bs-btn-hover-bg: #8d6396">
            </div>
            <div class="col">
                <input type="submit" id="botaoAtualizar" name="botaoAtualizar"
                       value="Atualizar Dados" class="btn w-100" style="--bs-btn-bg: #593261; --bs-btn-hover-bg: #7a5b81">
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

    <div class="container" align="center">
        <c:if test="${not empty alunos}">
            <table class="table table-dark table-striped">
                <thead>
                <tr>
                    <th>CPF</th>
                    <th>RA</th>
                    <th>Nome</th>
                    <th>Sobrenome</th>
                    <th>E-Mail</th>
                    <th></th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="a" items="${alunos}">
                    <tr>
                        <td>${a.CPF}</td>
                        <td>${a.RA}</td>
                        <td>${a.nome}</td>
                        <td>${a.sobrenome}</td>
                        <td>${a.email}</td>
                        <td><a href="aluno?acao=editar&CPF=${a.CPF}">EDITAR</a></td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </c:if>
    </div>

    <%--Script para visualizar a senha--%>
    <script>
        function toggleSenha(id, btn) {
            const input = document.getElementById(id);
            const icon = btn.querySelector("i");

            if (input.type === "password") {
                input.type = "text";
                icon.classList.remove("bi-eye");
                icon.classList.add("bi-eye-slash");
            } else {
                input.type = "password";
                icon.classList.remove("bi-eye-slash");
                icon.classList.add("bi-eye");
            }
        }
    </script>

    <%--Script para validar senhas iguais--%>
    <script>
        const senha = document.getElementById("senha");
        const confirm = document.getElementById("confirmSenha");
        const erro = document.getElementById("erro");

        function validarSenhas() {
            if (senha.value && confirm.value) {
                if (senha.value !== confirm.value) {
                    erro.textContent = "As senhas não coincidem!";
                } else {
                    erro.textContent = "";
                }
            } else {
                erro.textContent = "";
            }
        }

        senha.addEventListener("input", validarSenhas);
        confirm.addEventListener("input", validarSenhas);
    </script>
</div>

</body>
</html>
