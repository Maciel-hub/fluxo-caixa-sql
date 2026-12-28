-- Autor: Guilherme Maciel | https://github.com/Maciel-hub
-- Copyright (c) 2026 Guilherme Maciel
-- SPDX-License-Identifier: MIT (este aviso deve ser mantido em todas as cópias)
-- Títulos vencidos e ainda em aberto. Parâmetro: :hoje
WITH titulo_aberto AS (
    -- Só contam as baixas feitas até :hoje, igual ao saldo inicial.
    SELECT t.*, t.valor - COALESCE(SUM(b.valor), 0) AS em_aberto
    FROM titulo t
    LEFT JOIN baixa b ON b.titulo_id = t.id AND b.data <= :hoje
    GROUP BY t.id
    HAVING em_aberto > 0
)
SELECT descricao,
       CASE tipo WHEN 'R' THEN 'Receber' ELSE 'Pagar' END AS tipo,
       vencimento,
       CAST(julianday(:hoje) - julianday(vencimento) AS INTEGER) AS dias_atraso,
       em_aberto
FROM titulo_aberto
WHERE vencimento < :hoje
ORDER BY vencimento, id;
