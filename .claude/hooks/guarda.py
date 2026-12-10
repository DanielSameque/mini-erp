#!/usr/bin/env python3
import json, re, sys
e = json.load(sys.stdin)
t = e.get("tool_input", {})
def barra(motivo):
    print("BLOQUEADO pelo guardião: " + motivo, file=sys.stderr)
    sys.exit(2)
caminho = t.get("file_path", "")
for padrao, motivo in [(r"src/comum/uConfig\.pas$", "arquivo com segredos"), (r"testes/esperado\.txt$", "comportamento congelado não se edita à mão"),
                       (r"(^|/)dados/", "banco de dados")]:
    if re.search(padrao, caminho):
        barra(motivo)
cmd = t.get("command", "")
for padrao, motivo in [(r"build\.sh\s+reset", "apaga o banco"), (r"\brm\b.*(dados|esperado|\.db)", "apagar dados ou o comportamento congelado"),
                       (r"git\s+push", "publicar é decisão humana"), (r"(sed\s+-i|\btee\b|>|python)[^|]*uConfig\.pas", "arquivo com segredos"), (r"\b(drop\s+table|delete\s+from)\b.*erp\.db|sqlite3\s.*erp\.db", "mexer direto no banco")]:
    if re.search(padrao, cmd, re.I):
        barra(motivo)
