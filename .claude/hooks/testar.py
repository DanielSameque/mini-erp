#!/usr/bin/env python3
# Hook de parada: se src/ mudou, roda os testes de caracterização e impede encerrar se falharem.
# Mac/Linux: bash testes/rodar.sh. Windows: o rodar.sh é só para macOS (lazbuild em ~/lazarus, cthreads),
# então monta uma cópia do runner sem cthreads numa pasta temporária, sem tocar em testes/.
import json, os, re, shutil, subprocess, sys, tempfile

e = json.load(sys.stdin)
raiz = os.path.abspath(os.environ.get("CLAUDE_PROJECT_DIR", "."))
testes = os.path.join(raiz, "testes")
rodar = os.path.join(testes, "rodar.sh")
mudou = subprocess.run(["git", "-C", raiz, "status", "--porcelain", "src"], capture_output=True, text=True).stdout.strip()
if e.get("stop_hook_active") or not mudou or not os.path.exists(rodar):
    sys.exit(0)


def aviso(msg):
    # não bloqueia: só informa por que os testes não rodaram
    print(json.dumps({"systemMessage": "Testes de caracterização não rodaram: " + msg}))
    sys.exit(0)


def texto(dados):
    # o runner mistura UTF-8 (textos do .lpr) com a página do console (cp850): decodifica linha a linha
    linhas = []
    for l in dados.split(b"\n"):
        try:
            linhas.append(l.decode("utf-8"))
        except UnicodeDecodeError:
            linhas.append(l.decode("cp850", errors="replace"))
    return "\n".join(linhas)


def rodar_windows():
    lazbuild = r"C:\lazarus\lazbuild.exe"
    esperado = os.path.join(testes, "esperado.txt")
    if not os.path.exists(lazbuild):
        aviso("lazbuild não encontrado em C:\\lazarus.")
    if not os.path.exists(esperado):
        aviso("não há testes/esperado.txt para comparar (congele no Mac com testes/rodar.sh).")
    pasta = tempfile.mkdtemp(prefix="mini-erp-testes-")
    try:
        lpr = open(os.path.join(testes, "testes.lpr"), encoding="utf-8").read()
        open(os.path.join(pasta, "testes.lpr"), "w", encoding="utf-8").write(
            re.sub(r"\bcthreads,\s*cwstring,\s*", "", lpr, count=1))
        lpi = open(os.path.join(testes, "testes.lpi"), encoding="utf-8").read()
        lpi = lpi.replace("../src/", raiz.replace("\\", "/") + "/src/")
        lpi = re.sub(r'<CustomOptions Value="[^"]*"/>', '<CustomOptions Value=""/>', lpi)
        open(os.path.join(pasta, "testes.lpi"), "w", encoding="utf-8").write(lpi)
        for nome in ("casos.inc", "esperado.txt"):
            shutil.copy(os.path.join(testes, nome), pasta)
        b = subprocess.run([lazbuild, "testes.lpi"], cwd=pasta, capture_output=True, text=True,
                           encoding="utf-8", errors="replace", timeout=200)
        if b.returncode:
            erros = [l for l in b.stdout.splitlines() if "Error" in l or "Fatal" in l][:12]
            return subprocess.CompletedProcess([], 1, "NAO COMPILOU:\n" + "\n".join(erros), "")
        x = subprocess.run([os.path.join(pasta, "testes.exe")], cwd=pasta, capture_output=True, timeout=60)
        return subprocess.CompletedProcess([], x.returncode, texto(x.stdout), texto(x.stderr))
    finally:
        shutil.rmtree(pasta, ignore_errors=True)


if os.name == "nt":
    r = rodar_windows()
else:
    r = subprocess.run(["bash", rodar], capture_output=True, text=True, timeout=240)
if r.returncode:
    print("Você não pode encerrar: os testes falharam.\n" + (r.stdout + r.stderr)[-1800:], file=sys.stderr)
    sys.exit(2)
