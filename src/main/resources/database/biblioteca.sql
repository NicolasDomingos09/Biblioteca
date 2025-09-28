USE MASTER;
DROP DATABASE biblioteca
CREATE DATABASE biblioteca;
USE biblioteca;

CREATE TABLE Aluno
(

    RA                 CHAR(10)     NOT NULL,
    CPF                CHAR(11)     NOT NULL,
    nome               VARCHAR(100) NOT NULL,
    sobrenome          VARCHAR(150),
    email              VARCHAR(100),
    senha              CHAR(8),
    instituicao_codigo CHAR(3),

    PRIMARY KEY (RA)

);

CREATE TABLE Exemplar
(

    codigo     CHAR(10)     NOT NULL,
    nome       VARCHAR(255) NOT NULL,
    qt_paginas INT          NOT NULL,

    PRIMARY KEY (codigo)

);

CREATE TABLE Livro
(

    ISBN            CHAR(13) NOT NULL,
    edicao          INT,
    exemplar_codigo CHAR(10) NOT NULL,

    PRIMARY KEY (exemplar_codigo),
    FOREIGN KEY (exemplar_codigo) REFERENCES Exemplar (codigo)

);

CREATE TABLE Revista
(

    ISSN            CHAR(8) NOT NULL,
    exemplar_codigo CHAR(10) NOT NULL,

    PRIMARY KEY (exemplar_codigo),
    FOREIGN KEY (exemplar_codigo) REFERENCES Exemplar (codigo)

);

CREATE TABLE Locacao
(

    aluno_RA        CHAR(10) NOT NULL,
    exemplar_codigo CHAR(10) NOT NULL,
    data_locacao    DATE     NOT NULL,
    qt_dias         INT      NOT NULL,

    PRIMARY KEY (aluno_RA, exemplar_codigo),
    FOREIGN KEY (aluno_RA) REFERENCES Aluno (RA),
    FOREIGN KEY (exemplar_codigo) REFERENCES Exemplar (codigo)

);

-- Procedures Aluno
---- Validacao de CPF ----

CREATE PROCEDURE sp_validarCPF(@CPF CHAR(11), @valido BIT OUTPUT)
AS
BEGIN
    DECLARE @i INT = 1
    DECLARE @soma1 INT = 0
    DECLARE @soma2 INT = 0
    DECLARE @digito1 INT
    DECLARE @digito2 INT

    IF @CPF IN (
                '00000000000', '11111111111', '22222222222', '33333333333',
                '44444444444', '55555555555', '66666666666', '77777777777',
                '88888888888', '99999999999'
        )
        BEGIN
            SET @valido = 0
            RETURN
        END

    WHILE @i <= 9
        BEGIN
            SET @soma1 = @soma1 + CAST(SUBSTRING(@CPF, @i, 1) AS INT) * (11 - @i)
            SET @i = @i + 1
        END

    SET @digito1 = CASE WHEN (@soma1 * 10) % 11 = 10 THEN 0 ELSE (@soma1 * 10) % 11 END

    SET @i = 1
    WHILE @i <= 10
        BEGIN
            SET @soma2 = @soma2 + CAST(SUBSTRING(@CPF, @i, 1) AS INT) * (12 - @i)
            SET @i = @i + 1
        END

    SET @digito2 = CASE WHEN (@soma2 * 10) % 11 = 10 THEN 0 ELSE (@soma2 * 10) % 11 END

    IF @digito1 = CAST(SUBSTRING(@CPF, 10, 1) AS INT) AND
       @digito2 = CAST(SUBSTRING(@CPF, 11, 1) AS INT)
        SET @valido = 1
    ELSE
        SET @valido = 0
END;


---- Atribuir RA ----

CREATE PROCEDURE sp_gerarRA(
    @RA CHAR(10) OUTPUT
)
AS
BEGIN
    DECLARE @Instituicao CHAR(3) = '222'

    ---- dois ultimos digitos do ano corrente ----
    DECLARE @Ano CHAR(2) = RIGHT(CAST(YEAR(GETDATE()) AS CHAR(4)), 2)

    ---- meses 1-6 = 1 / 7-12 = 2 ----
    DECLARE @Semestre CHAR(1) = CASE WHEN MONTH(GETDATE()) <= 6 THEN '1' ELSE '2' END

    ---- tres digitos aleatorios ----
    DECLARE @Aleatorio CHAR(3) = RIGHT('000' + CAST(CAST(RAND() * 1000 AS INT) AS VARCHAR(3)), 3)

    DECLARE @RABase VARCHAR(9) = @Instituicao + @Ano + @Semestre + @Aleatorio

    DECLARE @Produto BIGINT = 1
    DECLARE @i INT = 1
    WHILE @i <= LEN(@RABase)
        BEGIN
            SET @Produto = @Produto * CAST(SUBSTRING(@RABase, @i, 1) AS INT)
            SET @i = @i + 1
        END

    DECLARE @DV INT = @Produto / 4

    ---- se >= 10, substitui por 0 ----
    IF @DV >= 10
        SET @DV = 0

    ---- RA final ----
    SET @RA = @RABase + CAST(@DV AS CHAR(1))
END;


---- Atribuir Email ----

CREATE PROCEDURE sp_gerarEmail(
    @Nome VARCHAR(100),
    @Sobrenome VARCHAR(150),
    @EmailFinal VARCHAR(200) OUTPUT
)
AS
BEGIN
    -- Remove espaços do nome e sobrenome
    DECLARE @NomeLimpo VARCHAR(100) = REPLACE(@Nome, ' ', '');
    DECLARE @SobrenomeLimpo VARCHAR(150) = REPLACE(@Sobrenome, ' ', '');

    DECLARE @BaseEmail VARCHAR(200) = LOWER(@NomeLimpo + '.' + @SobrenomeLimpo);
    SET @EmailFinal = @BaseEmail;

    DECLARE @Contador INT = 1;

    WHILE EXISTS (SELECT 1 FROM Aluno WHERE Email = @EmailFinal)
    BEGIN
        SET @EmailFinal = @BaseEmail + CAST(@Contador AS VARCHAR(10));
        SET @Contador = @Contador + 1;
    END
END;

---- Inserir aluno ----
CREATE PROCEDURE sp_inserirAluno
    @CPF CHAR(11),
    @Nome VARCHAR(100),
    @Sobrenome VARCHAR(150),
    @Senha VARCHAR(50),
    @Mensagem NVARCHAR(255) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Valido BIT, @RA CHAR(10), @Email VARCHAR(100);

    -- Validar CPF
    EXEC sp_validarCPF @CPF, @Valido OUTPUT;
    IF @Valido = 0
        BEGIN
            SET @Mensagem = 'CPF inválido.';
            RETURN;
        END

    -- Verificar se ja existe
    IF EXISTS(SELECT 1 FROM Aluno WHERE CPF = @CPF)
        BEGIN
            SET @Mensagem = 'Aluno já cadastrado.';
            RETURN;
        END

    -- Validar senha
    IF LEN(@Senha) < 8 OR @Senha NOT LIKE '%[0-9]%'
        BEGIN
            SET @Mensagem = 'Senha inválida. Deve ter ao menos 8 caracteres e 1 número.';
            RETURN;
        END

    -- Gerar RA
    EXEC sp_gerarRA @RA OUTPUT;

    -- Gerar e-mail único
    EXEC sp_gerarEmail @Nome, @Sobrenome, @Email OUTPUT;

    -- Inserir aluno
    INSERT INTO Aluno (RA, CPF, Nome, Sobrenome, Email, Senha)
    VALUES (@RA, @CPF, @Nome, @Sobrenome, @Email, @Senha);

    SET @Mensagem = 'Aluno inserido com sucesso';
END;

---- Atualizar aluno ----
-- Possivel atualizar somente CPF (por algum motivo) e senha
CREATE PROCEDURE sp_atualizarAluno(
    @RA CHAR(10),
    @CPF CHAR(11),
    @Senha VARCHAR(50),
    @Mensagem NVARCHAR(255) OUTPUT
)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Aluno WHERE RA = @RA)
        BEGIN
            RAISERROR ('Aluno nao cadastrado',16,1)
        END
    ELSE
        BEGIN
            UPDATE Aluno
            SET CPF = @CPF,
                senha = @Senha
            WHERE RA = @RA

            SET @Mensagem = 'Aluno de RA: ' + CAST(@RA as CHAR(10)) + ' atualizado com sucesso'
        END
END

CREATE PROCEDURE sp_aluno(
    @op CHAR(1),
    @RA CHAR(10),
    @CPF CHAR(11),
    @nome VARCHAR(100),
    @sobrenome VARCHAR(150),
    @senha CHAR(8),
    @Mensagem NVARCHAR(255) OUTPUT
)
AS
BEGIN
    IF @CPF IS NULL
        BEGIN
            RAISERROR (N'CPF é obrigatório', 16, 1)
        END

    IF UPPER(@op) = 'I'
        BEGIN
            EXEC sp_inserirAluno @CPF, @nome, @sobrenome, @senha, @Mensagem OUTPUT
        END

    ELSE
        IF UPPER(@op) = 'A'
            BEGIN
                IF @RA IS NULL
                    BEGIN
                        RAISERROR (N'RA é obrigatório para atualizar dados', 16, 1)
                    END
                EXEC sp_atualizarAluno @RA, @CPF, @senha, @Mensagem OUTPUT
            END
        ELSE
            BEGIN
                RAISERROR (N'Operação inválida. Use I (inserir) ou A (atualizar)', 16, 1)
            END
END;


-- Testes SP Aluno
DECLARE @out VARCHAR(100)
EXEC sp_aluno 'I', NULL, 87254384095, João, Silva, 'teste123', @out OUTPUT

DECLARE @out1 VARCHAR(100)
EXEC sp_aluno 'A', 2222521350, 87254384095, João, Silva, 'teste122', @out1 OUTPUT
PRINT (@out1)

-- Procedures Exemplar
--- Inserir livros e revistas + exemplar ---
CREATE PROCEDURE sp_inserirExemplar(
    @codigo CHAR(10),
    @nome VARCHAR(255),
    @qt_paginas INT,
    @identificacao CHAR(13),
    @edicao INT,
    @Mensagem VARCHAR(255) OUTPUT
)
AS
BEGIN
    DECLARE @tabela VARCHAR(MAX)
    DECLARE @erro VARCHAR(MAX)
    DECLARE @query VARCHAR(MAX)

    IF LEN(@identificacao) = 8
        BEGIN
            SET @tabela = 'Revista'
            SET @query = 'INSERT INTO ' + @tabela + ' VALUES (''' + CAST(@identificacao AS CHAR(8)) + ''', ''' + @codigo + ''')'
            PRINT @query
        END
    ELSE IF LEN(@identificacao) = 13
        BEGIN
            IF @edicao IS NOT NULL
                BEGIN
                    SET @tabela = 'Livro'
                    SET @query = 'INSERT INTO ' + @tabela + ' VALUES (''' + CAST(@identificacao AS CHAR(13)) + ''', ' + CAST(@edicao AS VARCHAR(2)) + ', ''' + @codigo + ''')'
                    PRINT @query
                END
            ELSE
                BEGIN
                    RAISERROR (N'Edição é obrigatória para inserção de livros', 16, 1)
                END
        END
    ELSE
        BEGIN
            RAISERROR (N'ISBN para livros deve possuir 13 dígitos e ISSN para revistas deve possuir 8 dígitos', 16, 1)
        END

    BEGIN TRY

        INSERT INTO Exemplar VALUES (@codigo, @nome, @qt_paginas)
        EXEC (@query)
        SET @Mensagem = UPPER(@tabela) + ' Inserido(a) com sucesso'

    END TRY

    BEGIN CATCH

        SET @erro = ERROR_MESSAGE()
        IF(@erro LIKE '%PRIMARY%')
            BEGIN
               RAISERROR (N'Código já existente!', 16, 1)
            END
        ELSE
		BEGIN
			RAISERROR('Falha no processamento', 16, 1)
		END

    END CATCH
END;

--- Atualizar exemplar ---
CREATE PROCEDURE sp_atualizarExemplar(
    @codigo CHAR(10),
    @nome VARCHAR(255),
    @qt_paginas INT,
    @identificacao CHAR(13),
    @edicao INT,
    @Mensagem VARCHAR(255) OUTPUT
)
AS
    BEGIN
        DECLARE @tabela VARCHAR(MAX)

        IF NOT EXISTS (SELECT 1 FROM Exemplar WHERE codigo = @codigo)
            BEGIN
               RAISERROR (N'Exemplar não cadastrado', 16, 1)
            END
        ELSE
            BEGIN
                IF @identificacao IS NULL
                    BEGIN
                        RAISERROR (N'ISBN ou ISSN é obrigatório', 16, 1)
                    END
                ELSE
                    BEGIN
                        IF LEN(@identificacao) = 13
                            BEGIN
                                IF @edicao IS NOT NULL
                                    BEGIN
                                        -- update de um livro
                                        SET @tabela = 'Livro'
                                        UPDATE Livro SET edicao = @edicao WHERE ISBN = @identificacao
                                    END
                            END
                        ELSE IF(@identificacao = 8)
                            BEGIN
                               SET @tabela = 'Revista'
                            END
                        ELSE
                            BEGIN
                               RAISERROR (N'ISBN para livros deve possuir 13 dígitos e ISSN para revistas deve possuir 8 dígitos', 16, 1)
                            END
                        UPDATE Exemplar SET nome = @nome, qt_paginas = @qt_paginas WHERE codigo = @codigo
                        SET @Mensagem = '' + UPPER(@tabela) + ' Atualizado(a) com sucesso'
                    END
            END
    END

--- Deletar Exemplar ---
CREATE PROCEDURE sp_deletarExemplar(
    @codigo CHAR(10),
    @identificacao CHAR(13),
    @Mensagem VARCHAR(255) OUTPUT
)
AS
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM Exemplar WHERE codigo = @codigo)
            BEGIN
               RAISERROR (N'Exemplar não cadastrado', 16, 1)
            END
        ELSE
            BEGIN
                IF @identificacao IS NULL
                    BEGIN
                        RAISERROR (N'ISBN ou ISSN é obrigatório', 16, 1)
                    END
                ELSE
                    BEGIN
                        IF LEN(@identificacao) = 13
                            BEGIN
                                DELETE FROM Livro WHERE exemplar_codigo = @codigo
                                DELETE FROM Exemplar WHERE codigo = @codigo
                                SET @Mensagem = 'Exemplar ' + @codigo + N' excluído com sucesso'
                            END
                        ELSE IF LEN(@identificacao) = 8
                            BEGIN
                                DELETE FROM Revista WHERE exemplar_codigo = @codigo
                                DELETE FROM Exemplar WHERE codigo = @codigo
                                SET @Mensagem = 'Exemplar ' + @codigo + N' excluído com sucesso'
                            END
                        ELSE
                            BEGIN
                                RAISERROR (N'ISBN para livros deve possuir 13 dígitos e ISSN para revistas deve possuir 8 dígitos', 16, 1)
                            END
                    END
            END
    END

CREATE PROCEDURE sp_exemplar(
    @op CHAR(1),
    @codigo CHAR(10),
    @nome VARCHAR(255),
    @qt_paginas INT,
    @identificacao CHAR(13),
    @edicao INT,
    @Mensagem VARCHAR(MAX) OUTPUT
)
AS
    BEGIN
        IF @codigo IS NULL
            BEGIN
               RAISERROR (N'Código é obrigatório', 16, 1)
            END
        ELSE
            BEGIN
               IF UPPER(@op) = 'I'
                    BEGIN
                        EXEC sp_inserirExemplar @codigo, @nome, @qt_paginas, @identificacao, @edicao, @Mensagem OUTPUT
                    END
               ELSE IF UPPER(@op) = 'A'
                    BEGIN
                        EXEC sp_atualizarExemplar @codigo, @nome, @qt_paginas, @identificacao, @edicao, @Mensagem OUTPUT
                    END
               ELSE IF UPPER(@op) = 'D'
                    BEGIN
                        EXEC sp_deletarExemplar @codigo, @identificacao, @Mensagem OUTPUT
                    END
               ELSE
                    BEGIN
                        RAISERROR (N'Operação inválida. Use I (inserir), A (atualizar) ou D (deletar).', 16, 1)
                    END
            END
    END

-- Testes
-- EXEC sp_inserirExemplar 12, 'testando sp', 210, 9638527414563, 2, @out OUTPUT

EXEC sp_exemplar 'I', 12, 'testando sp', 210, 9638527414563, 2, @out OUTPUT
DECLARE @out VARCHAR(MAX)
EXEC sp_exemplar 'I', 13, 'testando sp Revista', 82, 96385241, NULL, @out OUTPUT
-- EXEC sp_exemplar 'A', 12, 'testando sp atualizar', 210, 9638527414563, 2, @out OUTPUT

-- DECLARE @out VARCHAR(MAX)
-- EXEC sp_exemplar 'D', 13, NULL, NULL, 96385241, NULL, @out OUTPUT

-- Procedure validacao de Login
CREATE PROCEDURE sp_login (
    @login VARCHAR(MAX),
    @senha VARCHAR(MAX),
    @Mensagem VARCHAR(MAX) OUTPUT
)
AS
    BEGIN
        DECLARE @loginBanco VARCHAR(MAX)
        DECLARE @senhaBanco VARCHAR(MAX)

        IF @login IS NULL OR @senha IS NULL
            BEGIN
               RAISERROR (N'Login e senha são obrigatórios', 16, 1)
            END


        SELECT @loginBanco = email from Aluno WHERE email = @login
        SELECT @senhaBanco = senha from Aluno WHERE email = @login

        IF @loginBanco = @login
            BEGIN
               IF @senhaBanco = @senha
                    BEGIN
                       SET @Mensagem = 'Login aprovado'
                    END
               ELSE
                    BEGIN
                       SET @Mensagem = 'Senha Incorreta. Tente novamente'
                    END
            END
        ELSE
            BEGIN
               SET @Mensagem = N'Usuário não encontrado'
            END
    END

-- DECLARE @out VARCHAR(MAX)
-- EXEC sp_login 'joão.silvaa', 'teste13', @out OUTPUT
-- PRINT @out

-- Views Livro e Revista

CREATE VIEW v_livro
AS
    SELECT e.codigo, e.nome, e.qt_paginas,
           l.isbn, l.edicao
    FROM exemplar e, livro l
    WHERE e.codigo = l.exemplar_codigo


CREATE VIEW v_revista
AS
    SELECT e.codigo, e.nome, e.qt_paginas,
           r.ISSN
    FROM exemplar e, revista r
    WHERE e.codigo = r.exemplar_codigo


SELECT * FROM v_livro
SELECT * FROM v_revista

CREATE VIEW v_exemplares
AS
    SELECT e.codigo AS codigo,
           e.nome AS nome,
           e.qt_paginas AS páginas,
           r.ISSN AS identificacao,
           NULL AS edicao,
           'Revista' AS tipo
    FROM exemplar e, revista r
    WHERE e.codigo = r.exemplar_codigo
    UNION
    SELECT e.codigo AS codigo,
           e.nome AS nome,
           e.qt_paginas AS páginas,
           l.isbn AS identificacao,
           l.edicao AS edicao,
           'Livro' AS tipo
    FROM exemplar e, livro l
    WHERE e.codigo = l.exemplar_codigo

SELECT * FROM v_exemplares;

SELECT * FROM v_livro
