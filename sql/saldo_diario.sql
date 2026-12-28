-- Autor: Guilherme Maciel | https://github.com/Maciel-hub
-- Copyright (c) 2026 Guilherme Maciel
-- SPDX-License-Identifier: MIT (este aviso deve ser mantido em todas as cópias)
-- Saldo projetado dia a dia. Parâmetros: :hoje e :dias
-- Títulos vencidos ficam fora da projeção e aparecem em vencidos.sql.
WITH RECURSIVE dia (data) AS (
    SELECT :hoje
    UNION ALL
    SELECT date(data, '+1 day') FROM dia WHERE data < date(:hoje, '+' || (:dias - 1) || ' day')
),
titulo_aberto AS (
    -- Só contam as baixas feitas até :hoje, igual ao saldo inicial.
    SELECT t.*, t.valor - COALESCE(SUM(b.valor), 0) AS em_aberto
    FROM titulo t
    LEFT JOIN baixa b ON b.titulo_id = t.id AND b.data <= :hoje
    GROUP BY t.id
    HAVING em_aberto > 0
),
saldo_hoje AS (
    SELECT (SELECT COALESCE(SUM(saldo_inicial), 0) FROM conta)
         + (SELECT COALESCE(SUM(CASE t.tipo WHEN 'R' THEN b.valor ELSE -b.valor END), 0)
            FROM baixa b JOIN titulo t ON t.id = b.titulo_id
            WHERE b.data <= :hoje) AS valor
),
previsto AS (
    SELECT d.data,
           COALESCE(SUM(CASE WHEN a.tipo = 'R' THEN a.em_aberto END), 0) AS entradas,
           COALESCE(SUM(CASE WHEN a.tipo = 'P' THEN a.em_aberto END), 0) AS saidas
    FROM dia d
    LEFT JOIN titulo_aberto a ON a.vencimento = d.data
    GROUP BY d.data
),
acumulado AS (
    SELECT p.*, s.valor + SUM(entradas - saidas) OVER (ORDER BY data) AS saldo
    FROM previsto p CROSS JOIN saldo_hoje s
)
SELECT data, entradas, saidas, saldo,
       CASE WHEN saldo < 0 THEN 'NEGATIVO' ELSE '' END AS alerta
FROM acumulado
ORDER BY data;
