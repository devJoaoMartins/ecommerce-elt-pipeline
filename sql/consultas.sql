SELECT id_produto, nome_produto, categoria FROM produtos

-- Ordenando CLientes em nomes de A a Z
SELECT * FROM clientes
ORDER BY nome_cliente
-- Ordenando por data_cadastro
SELECT * FROM clientes
ORDER BY data_cadastro      
-- Ordenando por data_cadastro
SELECT * FROM clientes
ORDER BY data_cadastro desc

-- Mostrando coluna "valor" na tabela venda
SELECT *, 
(quantidade *preco_unitario) as valor_total
FROM venda
-- Ordenando por valor_total
-- "asc" para cresecente
-- "desc" para decrecente 
SELECT *,
(quantidade * preco_unitario) as valor_total
FROM venda
ORDER BY valor_total 

-- WHERE mostrando vendas por ecommerce
SELECT *
FROM venda
WHERE canal_venda = 'ecommerce'

-- WHERE mostrando vendas por qtd
SELECT *
FROM venda
WHERE quantidade <> 1
-------------------------------
SELECT *
FROM venda
WHERE quantidade in (2, 5) and canal_venda = 'ecommerce'

-- Funções de agregação (Maximo, Minino, Media etc)
SELECT 
  max(preco_unitario),
  min(preco_unitario),
  avg(preco_unitario)
FROM venda
-- Quantidade de linhas
SELECT COUNT(*) AS total_vendas 
FROM venda

-- Retorna as categorias "de forma distinta"
SELECT 
  DISTINCT(categoria)
FROM produtos
-- Retorna aa qtd de categoria distinta
SELECT 
  COUNT(DISTINCT(categoria))
FROM produtos


-- METRICAS
SELECT 
  COUNT(*) AS total_vendas,
  COUNT(DISTINCT id_cliente) AS clientes_unicos,
  COUNT(DISTINCT id_produto) AS produtos_vendidos,
  SUM(quantidade) AS quantidade_total,
  SUM(quantidade * preco_unitario) AS receita_total,
  AVG(quantidade * preco_unitario) AS ticket_medio,
  MAX(quantidade * preco_unitario) AS maior_venda,
  MIN(quantidade * preco_unitario) AS menor_venda
FROM venda


-- Metricas por categoria 
--- Qual a receita por canal
SELECT 
  canal_venda,
  SUM(quantidade * preco_unitario) AS total
FROM venda
GROUP BY canal_venda
--- Por mês
SELECT 
  EXTRACT(MONTH FROM data_venda::timestamp) AS mes,
  SUM(quantidade * preco_unitario) AS total
FROM venda
GROUP BY mes
--- Em quais meses passamos de 100.000 
SELECT 
  EXTRACT(MONTH FROM data_venda::timestamp) AS mes,
  SUM(quantidade * preco_unitario) AS total
FROM venda
GROUP BY mes
HAVING SUM(quantidade * preco_unitario) > 100000

-- Juntando as tabelas
--- Receita por categoria
SELECT
  p.categoria,
  SUM(v.quantidade * v.preco_unitario) AS total
FROM venda AS v
JOIN produtos AS p
 ON (v.id_produto = p.id_produto)
GROUP BY p.categoria

-- "SE, ENTÃO, QUANDO" Classificando as coisas
SELECT *,
  CASE 
    WHEN preco_atual > 500 THEN 'CARO'
    WHEN preco_atual > 300 THEN 'MAIS OU MENOS'
    ELSE 'Barato'
  END AS classificacao_produto
FROM produtos

SELECT
  id_venda,
  quantidade,
  preco_unitario,
  quantidade * preco_unitario AS receita_total,
  CASE
    WHEN quantidade * preco_unitario > 5000 THEN 'GRANDE'
    WHEN quantidade * preco_unitario > 1000 THEN 'MEDIA'
    ELSE 'PEQUENA'
  END AS tamanho_venda
FROM venda
ORDER BY receita_total desc
