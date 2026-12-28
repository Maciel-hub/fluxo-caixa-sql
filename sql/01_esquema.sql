-- Autor: Guilherme Maciel | https://github.com/Maciel-hub
-- Copyright (c) 2026 Guilherme Maciel
-- SPDX-License-Identifier: MIT (este aviso deve ser mantido em todas as cópias)
-- Valores em centavos (INTEGER) para evitar erro de arredondamento.
CREATE TABLE conta (
    id            INTEGER PRIMARY KEY,
    nome          TEXT    NOT NULL,
    saldo_inicial INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE titulo (
    id         INTEGER PRIMARY KEY,
    tipo       TEXT    NOT NULL CHECK (tipo IN ('R', 'P')),  -- receber / pagar
    descricao  TEXT    NOT NULL,
    vencimento TEXT    NOT NULL CHECK (vencimento IS date(vencimento)),
    valor      INTEGER NOT NULL CHECK (valor > 0)
);

-- Um título pode ter várias baixas (pagamento parcial).
CREATE TABLE baixa (
    id        INTEGER PRIMARY KEY,
    titulo_id INTEGER NOT NULL REFERENCES titulo (id),
    conta_id  INTEGER NOT NULL REFERENCES conta (id),
    data      TEXT    NOT NULL CHECK (data IS date(data)),
    valor     INTEGER NOT NULL CHECK (valor > 0)
);

CREATE INDEX idx_titulo_vencimento ON titulo (vencimento);
CREATE INDEX idx_baixa_titulo ON baixa (titulo_id);

CREATE VIEW titulo_aberto AS
SELECT t.*, t.valor - COALESCE(SUM(b.valor), 0) AS em_aberto
FROM titulo t
LEFT JOIN baixa b ON b.titulo_id = t.id
GROUP BY t.id
HAVING em_aberto > 0;
