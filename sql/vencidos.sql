-- Títulos vencidos e ainda em aberto. Parâmetro: :hoje
SELECT descricao,
       CASE tipo WHEN 'R' THEN 'Receber' ELSE 'Pagar' END AS tipo,
       vencimento,
       CAST(julianday(:hoje) - julianday(vencimento) AS INTEGER) AS dias_atraso,
       em_aberto
FROM titulo_aberto
WHERE vencimento < :hoje
ORDER BY vencimento, id;
