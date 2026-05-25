-- =====================================================
-- BANCO DE DADOS - EMBALA BRASIL
-- SISTEMA DE MONITORAMENTO INDUSTRIAL E ESTOQUE
-- =====================================================

-- =========================================
-- CRIAÇÃO DO BANCO DE DADOS
-- =========================================

CREATE DATABASE embala_brasil;

USE embala_brasil;

-- =========================================
-- TABELA DE PRODUTOS
-- =========================================

CREATE TABLE produtos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome_produto VARCHAR(120) NOT NULL,
    categoria VARCHAR(80),
    quantidade_estoque INT NOT NULL,
    estoque_minimo INT NOT NULL,
    valor_unitario DECIMAL(10,2),
    fornecedor VARCHAR(120),
    data_entrada DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =========================================
-- TABELA DE PRODUÇÃO
-- =========================================

CREATE TABLE producao (
    id INT PRIMARY KEY AUTO_INCREMENT,
    maquina VARCHAR(50),
    turno VARCHAR(30),
    pecas_produzidas INT,
    economia DECIMAL(10,2),
    data_producao DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =========================================
-- TABELA DE MOVIMENTAÇÃO DE ESTOQUE
-- =========================================

CREATE TABLE movimentacao_estoque (
    id INT PRIMARY KEY AUTO_INCREMENT,
    id_produto INT,
    tipo_movimentacao VARCHAR(20),
    quantidade INT,
    responsavel VARCHAR(100),
    data_movimentacao DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (id_produto)
    REFERENCES produtos(id)
);

-- =========================================
-- INSERÇÃO DE DADOS EXEMPLO
-- =========================================

INSERT INTO produtos
(nome_produto, categoria, quantidade_estoque, estoque_minimo, valor_unitario, fornecedor)
VALUES
('Bobina Industrial', 'Matéria-Prima', 850, 200, 129.90, 'Fornecedor Alpha'),
('Caixa Papelão G', 'Embalagens', 1200, 300, 8.50, 'Fornecedor Beta'),
('Filme Stretch', 'Embalagens', 450, 100, 34.90, 'Fornecedor Gamma'),
('Etiqueta Térmica', 'Identificação', 1500, 400, 0.80, 'Fornecedor Delta');

INSERT INTO producao
(maquina, turno, pecas_produzidas, economia)
VALUES
('EMB-01', 'Manhã', 2500, 1200.50),
('EMB-02', 'Tarde', 1980, 980.00),
('EMB-03', 'Noite', 3100, 1560.90);

-- =========================================
-- CONSULTAS DE ESTOQUE
-- =========================================

-- Listar todos os produtos
SELECT * FROM produtos;

-- Produtos abaixo do estoque mínimo
SELECT
    nome_produto,
    quantidade_estoque,
    estoque_minimo
FROM produtos
WHERE quantidade_estoque <= estoque_minimo;

-- Valor total do estoque
SELECT
    SUM(quantidade_estoque * valor_unitario) AS valor_total_estoque
FROM produtos;

-- Produtos com maior quantidade em estoque
SELECT
    nome_produto,
    quantidade_estoque
FROM produtos
ORDER BY quantidade_estoque DESC;

-- Média de estoque por categoria
SELECT
    categoria,
    AVG(quantidade_estoque) AS media_estoque
FROM produtos
GROUP BY categoria;

-- =========================================
-- CONSULTAS DE PRODUÇÃO
-- =========================================

-- Produção total por turno
SELECT
    turno,
    SUM(pecas_produzidas) AS total_pecas
FROM producao
GROUP BY turno;

-- Economia total gerada
SELECT
    SUM(economia) AS economia_total
FROM producao;

-- Máquina com maior produção
SELECT
    maquina,
    pecas_produzidas
FROM producao
ORDER BY pecas_produzidas DESC
LIMIT 1;

-- =========================================
-- MOVIMENTAÇÃO DE ESTOQUE
-- =========================================

-- Registrar entrada de estoque
INSERT INTO movimentacao_estoque
(id_produto, tipo_movimentacao, quantidade, responsavel)
VALUES
(1, 'ENTRADA', 200, 'Carlos Silva');

-- Registrar saída de estoque
INSERT INTO movimentacao_estoque
(id_produto, tipo_movimentacao, quantidade, responsavel)
VALUES
(2, 'SAIDA', 150, 'Ana Souza');

-- Histórico completo de movimentações
SELECT
    m.id,
    p.nome_produto,
    m.tipo_movimentacao,
    m.quantidade,
    m.responsavel,
    m.data_movimentacao
FROM movimentacao_estoque m
INNER JOIN produtos p
ON m.id_produto = p.id
ORDER BY m.data_movimentacao DESC;

-- =========================================
-- PROCEDURE PARA ATUALIZAÇÃO DE ESTOQUE
-- =========================================

DELIMITER $$

CREATE PROCEDURE atualizar_estoque(
    IN produto_id INT,
    IN quantidade_saida INT
)
BEGIN
    UPDATE produtos
    SET quantidade_estoque = quantidade_estoque - quantidade_saida
    WHERE id = produto_id;
END $$

DELIMITER ;

-- Exemplo de uso:
CALL atualizar_estoque(1, 50);

-- =========================================
-- SCRIPT PYTHON PARA EXECUTAR CONSULTAS SQL
-- =========================================

/*

import mysql.connector

conexao = mysql.connector.connect(
    host='localhost',
    user='root',
    password='123456',
    database='embala_brasil'
)

cursor = conexao.cursor()

query = """
SELECT
    nome_produto,
    quantidade_estoque
FROM produtos
WHERE quantidade_estoque <= estoque_minimo
"""

cursor.execute(query)

resultado = cursor.fetchall()

print('\nPRODUTOS COM ESTOQUE BAIXO:\n')

for produto in resultado:
    print(f'Produto: {produto[0]} | Quantidade: {produto[1]}')

cursor.close()
conexao.close()

*/

-- =========================================
-- FIM DO ARQUIVO
-- =========================================