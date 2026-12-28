# Autor: Guilherme Maciel | https://github.com/Maciel-hub
# Copyright (c) 2026 Guilherme Maciel
# SPDX-License-Identifier: MIT (este aviso deve ser mantido em todas as cópias)
"""Cria um banco SQLite em memória com dados fictícios e mostra as consultas."""
import argparse
import sqlite3
from datetime import date
from pathlib import Path

SQL = Path(__file__).parent / "sql"
MOEDA = {"entradas", "saidas", "saldo", "previsto", "realizado", "diferenca", "em_aberto"}


def banco(com_dados=True):
    db = sqlite3.connect(":memory:")
    db.row_factory = sqlite3.Row
    db.execute("PRAGMA foreign_keys = ON")
    for arquivo in ["01_esquema.sql"] + ["02_dados.sql"] * com_dados:
        db.executescript((SQL / arquivo).read_text(encoding="utf-8"))
    return db


def consultar(db, nome, **parametros):
    return db.execute((SQL / f"{nome}.sql").read_text(encoding="utf-8"), parametros).fetchall()


def formatar(coluna, v):
    if v is None:
        return "-"
    if coluna in MOEDA:
        return f"{v / 100:,.2f}".translate(str.maketrans(",.", ".,"))
    return str(v)


def imprimir(titulo, linhas):
    print(f"\n{titulo}")
    if not linhas:
        print("(nada a mostrar)")
        return
    colunas = linhas[0].keys()
    tabela = [list(colunas)] + [[formatar(c, l[c]) for c in colunas] for l in linhas]
    larguras = [max(map(len, col)) for col in zip(*tabela)]
    for l in tabela:
        print("  ".join(t.rjust(w) for t, w in zip(l, larguras)).rstrip())


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--hoje", default="2026-03-10", type=date.fromisoformat, help="AAAA-MM-DD")
    p.add_argument("--dias", default=7, type=int)
    a = p.parse_args()
    if a.dias < 1:
        p.error("--dias deve ser maior que zero")
    hoje, db = a.hoje.isoformat(), banco()
    imprimir("SALDO PROJETADO", consultar(db, "saldo_diario", hoje=hoje, dias=a.dias))
    imprimir("PREVISTO X REALIZADO", consultar(db, "previsto_realizado"))
    imprimir("VENCIDOS EM ABERTO", consultar(db, "vencidos", hoje=hoje))
    print("\nfluxo-caixa-sql, por Guilherme Maciel (github.com/Maciel-hub)")


if __name__ == "__main__":
    main()
