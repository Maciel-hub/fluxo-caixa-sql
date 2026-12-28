# Autor: Guilherme Maciel | https://github.com/Maciel-hub
# Copyright (c) 2026 Guilherme Maciel
# SPDX-License-Identifier: MIT (este aviso deve ser mantido em todas as cópias)
import sqlite3
import subprocess
import sys
import unittest
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(RAIZ))
from relatorio import banco, consultar

HOJE = "2026-03-10"


class Testes(unittest.TestCase):
    def setUp(self):
        self.db = banco()
        self.addCleanup(self.db.close)

    def test_saldo_diario(self):
        linhas = consultar(self.db, "saldo_diario", hoje=HOJE, dias=7)
        saldo = {l["data"]: l["saldo"] for l in linhas}
        self.assertEqual(len(linhas), 7)
        # 250.000 iniciais + 180.000 - 150.000 + 50.000 já realizados
        self.assertEqual(saldo["2026-03-10"], 330000)
        self.assertEqual(saldo["2026-03-12"], 50000)
        self.assertEqual(saldo["2026-03-16"], 120000)

    def test_dia_negativo(self):
        self.db.execute("INSERT INTO titulo VALUES (8, 'P', 'Imposto', '2026-03-13', 90000)")
        linhas = consultar(self.db, "saldo_diario", hoje=HOJE, dias=7)
        self.assertEqual([l["data"] for l in linhas if l["alerta"]], ["2026-03-13"])

    def test_previsto_realizado(self):
        r = {(l["mes"], l["tipo"]): (l["previsto"], l["realizado"]) for l in consultar(self.db, "previsto_realizado")}
        self.assertEqual(r["2026-02", "Receitas"], (180000, 180000))
        self.assertEqual(r["2026-03", "Receitas"], (340000, 50000))
        self.assertEqual(r["2026-03", "Despesas"], (490000, 0))

    def test_vencidos_com_baixa_parcial(self):
        r = [(l["descricao"], l["dias_atraso"], l["em_aberto"]) for l in consultar(self.db, "vencidos", hoje=HOJE)]
        self.assertEqual(r, [("Venda 1002", 5, 70000), ("Fornecedor A", 2, 60000)])

    def test_baixa_futura_nao_some_da_projecao(self):
        self.db.execute("INSERT INTO baixa VALUES (4, 6, 2, '2026-03-14', 220000)")
        linhas = consultar(self.db, "saldo_diario", hoje=HOJE, dias=7)
        self.assertEqual(linhas[-1]["saldo"], 120000)

    def test_relatorio_completo(self):
        r = subprocess.run([sys.executable, "relatorio.py"], cwd=RAIZ, capture_output=True, text=True, encoding="utf-8")
        self.assertEqual(r.returncode, 0, r.stderr)
        for titulo in ("SALDO PROJETADO", "PREVISTO X REALIZADO", "VENCIDOS EM ABERTO"):
            self.assertIn(titulo, r.stdout)

    def test_banco_vazio_e_data_invalida(self):
        db = banco(com_dados=False)
        self.addCleanup(db.close)
        self.assertEqual([l["saldo"] for l in consultar(db, "saldo_diario", hoje=HOJE, dias=2)], [0, 0])
        with self.assertRaises(sqlite3.IntegrityError):
            db.execute("INSERT INTO titulo VALUES (1, 'R', 'x', '10/03/2026', 1)")


if __name__ == "__main__":
    unittest.main()
