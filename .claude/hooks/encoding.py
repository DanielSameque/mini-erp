#!/usr/bin/env python3
import json, os, subprocess, sys
e = json.load(sys.stdin)
p = e.get("tool_input", {}).get("file_path", "")
raiz = os.environ.get("CLAUDE_PROJECT_DIR", ".")
if not p.endswith(".pas") or not os.path.exists(p):
    sys.exit(0)
def utf8(b):
    try:
        b.decode("utf-8")
        return True
    except UnicodeDecodeError:
        return False
antes = subprocess.run(["git", "-C", raiz, "show", "HEAD:" + os.path.relpath(p, raiz)], capture_output=True)
agora = open(p, "rb").read()
if antes.returncode == 0 and not utf8(antes.stdout) and utf8(agora) and any(c > 127 for c in agora):
    print("BLOQUEADO: %s é Windows-1252 e foi regravado em UTF-8. Restaure com git e edite preservando a codificação (python: open(..., encoding='cp1252', newline=''))." % os.path.basename(p), file=sys.stderr)
    sys.exit(2)
