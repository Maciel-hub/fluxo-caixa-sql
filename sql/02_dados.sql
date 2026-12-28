-- Autor: Guilherme Maciel | https://github.com/Maciel-hub
-- Copyright (c) 2026 Guilherme Maciel
-- SPDX-License-Identifier: MIT (este aviso deve ser mantido em todas as cópias)
-- Dados fictícios. Data de referência do exemplo: 2026-03-10
INSERT INTO conta VALUES (1, 'Caixa', 50000), (2, 'Banco', 200000);

INSERT INTO titulo VALUES
    (1, 'R', 'Venda 1001',       '2026-02-20', 180000),
    (2, 'P', 'Aluguel fev',      '2026-02-25', 150000),
    (3, 'R', 'Venda 1002',       '2026-03-05', 120000),
    (4, 'P', 'Fornecedor A',     '2026-03-08',  60000),
    (5, 'P', 'Folha',            '2026-03-12', 280000),
    (6, 'R', 'Venda 1003',       '2026-03-14', 220000),
    (7, 'P', 'Aluguel mar',      '2026-03-15', 150000);

INSERT INTO baixa VALUES
    (1, 1, 2, '2026-02-20', 180000),
    (2, 2, 2, '2026-02-26', 150000),
    (3, 3, 1, '2026-03-06',  50000);
