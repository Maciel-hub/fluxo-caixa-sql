<div align="center">

<img width="100%" src="assets/banner.svg" alt="Fluxo de caixa em SQL, por Guilherme Maciel" />

<br/>

<a href="https://github.com/Maciel-hub/fluxo-caixa-sql/actions/workflows/testes.yml"><img src="https://github.com/Maciel-hub/fluxo-caixa-sql/actions/workflows/testes.yml/badge.svg" alt="testes" /></a>
<img src="https://img.shields.io/badge/SQL-171321?style=flat-square&logo=sqlite&logoColor=6EE7FF" alt="SQL" />
<img src="https://img.shields.io/badge/Python-171321?style=flat-square&logo=python&logoColor=9B7BFF" alt="Python" />
<img src="https://img.shields.io/badge/Licença%20MIT-171321?style=flat-square&logo=opensourceinitiative&logoColor=FF4D9D" alt="Licença MIT" />

</div>

# Fluxo de caixa em SQL

Consultas SQL que respondem três perguntas do financeiro: **quanto vou ter em caixa**, **o previsto aconteceu?** e **o que está vencido?**

*SQL queries for daily cash projection, forecast vs. actuals and overdue bills, with partial payments.*

## Consultas

| Arquivo | O que mostra |
|---|---|
| [`saldo_diario.sql`](sql/saldo_diario.sql) | Saldo projetado dia a dia, com alerta de dia negativo |
| [`previsto_realizado.sql`](sql/previsto_realizado.sql) | Receitas e despesas previstas e realizadas por mês |
| [`vencidos.sql`](sql/vencidos.sql) | Títulos vencidos, dias de atraso e valor em aberto |

Usa CTE recursiva para gerar o calendário, função de janela para o saldo acumulado, `LEFT JOIN` com `HAVING` para baixas parciais e valores em centavos inteiros.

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

Troque `--hoje` e `--dias` para ver outros períodos.

## Modelo de dados

```mermaid
erDiagram
    CONTA ||--o{ BAIXA : recebe
    TITULO ||--o{ BAIXA : "é quitado por"
    CONTA { int id text nome int saldo_inicial }
    TITULO { int id text tipo text descricao text vencimento int valor }
    BAIXA { int id int titulo_id int conta_id text data int valor }
```

`tipo` é `R` (receber) ou `P` (pagar), e os valores ficam em centavos.

## Decisões

- **Baixas até a data de referência:** pagamentos posteriores a `:hoje` continuam na projeção, na data do vencimento.
- **Vencidos fora da projeção:** não há como saber quando serão pagos, então aparecem em consulta própria.
- **Dias sem movimento aparecem:** o calendário é gerado pela consulta, sem buracos no período.

## Estrutura

```text
sql/01_esquema.sql           tabelas e índices
sql/02_dados.sql             dados fictícios
sql/saldo_diario.sql         projeção diária
sql/previsto_realizado.sql   comparação mensal
sql/vencidos.sql             títulos em atraso
relatorio.py                 executa as consultas e imprime
tests/                       testes automáticos
```

## Testes

```bash
python -m unittest discover -s tests -v
```

## Limites

As consultas usam funções de data do SQLite e precisam de ajuste em outros bancos. Todos os dados são fictícios.

## Histórico

As mudanças de cada versão estão no [CHANGELOG](CHANGELOG.md).

## Autoria

Criado por **[Guilherme Maciel](https://github.com/Maciel-hub)**. Licença [MIT](LICENSE): você pode usar, modificar e distribuir, desde que mantenha o aviso de copyright e a licença nas cópias.

---

<div align="center">

<a href="https://github.com/Maciel-hub"><img src="https://img.shields.io/badge/Feito%20por-Guilherme%20Maciel-171321?style=for-the-badge&logo=github&logoColor=FFFFFF&labelColor=171321&color=9B7BFF" alt="Feito por Guilherme Maciel" /></a>

</div>
