# Fluxo de caixa em SQL

![testes](https://github.com/Maciel-hub/fluxo-caixa-sql/actions/workflows/testes.yml/badge.svg)

Consultas SQL que respondem três perguntas do financeiro: **quanto vou ter em caixa**, **o previsto aconteceu?** e **o que está vencido?**

*SQL queries for daily cash projection, forecast vs. actuals and overdue bills, with partial payments.*

## Consultas

| Arquivo | O que mostra |
|---|---|
| [`saldo_diario.sql`](sql/saldo_diario.sql) | Saldo projetado dia a dia, com alerta de dia negativo |
| [`previsto_realizado.sql`](sql/previsto_realizado.sql) | Receitas e despesas previstas e realizadas por mês |
| [`vencidos.sql`](sql/vencidos.sql) | Títulos vencidos, dias de atraso e valor em aberto |

Usa CTE recursiva para gerar o calendário, função de janela para o saldo acumulado, *view* para baixas parciais e valores em centavos inteiros.

## Como usar

Requer Python 3.10 ou mais recente, sem dependências. O banco SQLite é criado em memória.

```bash
python relatorio.py --hoje 2026-03-10 --dias 7
```

```text
SALDO PROJETADO
      data  entradas    saidas     saldo  alerta
2026-03-10      0,00      0,00  3.300,00
2026-03-11      0,00      0,00  3.300,00
2026-03-12      0,00  2.800,00    500,00
...
```

## Testes

```bash
python -m unittest discover -s tests -v
```

## Limites

Títulos vencidos não entram na projeção, porque não há como saber quando serão pagos; eles aparecem em consulta própria. As consultas usam funções de data do SQLite e precisam de ajuste em outros bancos. Todos os dados são fictícios.
