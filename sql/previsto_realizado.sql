-- Autor: Guilherme Maciel | https://github.com/Maciel-hub
-- Copyright (c) 2026 Guilherme Maciel
-- SPDX-License-Identifier: MIT (este aviso deve ser mantido em todas as cópias)
-- Previsto (pelo vencimento) x realizado (pela data da baixa), por mês.
WITH movimento AS (
    SELECT substr(vencimento, 1, 7) AS mes, tipo, valor AS previsto, 0 AS realizado
    FROM titulo
    UNION ALL
    SELECT substr(b.data, 1, 7), t.tipo, 0, b.valor
    FROM baixa b JOIN titulo t ON t.id = b.titulo_id
)
SELECT mes,
       CASE tipo WHEN 'R' THEN 'Receitas' ELSE 'Despesas' END AS tipo,
       SUM(previsto)  AS previsto,
       SUM(realizado) AS realizado,
       SUM(realizado) - SUM(previsto) AS diferenca,
       ROUND(100.0 * SUM(realizado) / NULLIF(SUM(previsto), 0), 1) AS percentual
FROM movimento
GROUP BY mes, movimento.tipo
ORDER BY mes, movimento.tipo DESC;
