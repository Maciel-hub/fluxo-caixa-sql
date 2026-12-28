-- Autor: Guilherme Maciel | https://github.com/Maciel-hub
-- Copyright (c) 2026 Guilherme Maciel
-- SPDX-License-Identifier: MIT (este aviso deve ser mantido em todas as cópias)
-- Títulos vencidos e ainda em aberto. Parâmetro: :hoje
SELECT descricao,
       CASE tipo WHEN 'R' THEN 'Receber' ELSE 'Pagar' END AS tipo,
       vencimento,
       CAST(julianday(:hoje) - julianday(vencimento) AS INTEGER) AS dias_atraso,
       em_aberto
FROM titulo_aberto
WHERE vencimento < :hoje
ORDER BY vencimento, id;
