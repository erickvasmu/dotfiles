import re, sys
path, repo = sys.argv[1], sys.argv[2]
has_develop = sys.argv[3] == '1' if len(sys.argv) > 3 else True
REMOVE = ("Skills a invocar", "Plugins de Claude Code", "Flujo dev + review", "Promover", "Nota para sesiones remotas")
FLOW = """## Git y flujo dev + review

@@BRANCHES@@- Push y `gh pr create` siempre piden confirmación humana (regla `ask` del usuario). El PR lleva `Closes #<n>` o `Refs #<n>` si viene de un issue.
- Cambios no triviales (feature, refactor, cambio de API o de datos), sin esperar prompts entre pasos salvo donde se indica:
  1. Spec en `specs/<slug>.md`: qué y por qué, criterios de aceptación numerados (AC1, AC2…), fuera de alcance. Esperar aprobación humana. Cambio pequeño: 3–5 líneas.
  2. Trabajar en un worktree aislado, nunca sobre `main`/`develop`.
  3. Implementar con tests, cada AC con al menos uno. Correr `bash scripts/check.sh` y pegar el resultado real.
  4. Correr el agente `code-reviewer-strict`. Con CAMBIOS REQUERIDOS, corregir y volver a correrlo. Tope 3 rondas; sin APROBADO a la tercera, detenerse y reportar al humano (llegar al tope no es aprobación).
  5. Con APROBADO: actualizar README/docs/CHANGELOG, push de la rama y `gh pr create` contra @@TARGET@@.
- Si la spec cambia durante la implementación, actualizarla en el mismo PR.
"""
EXTRA = {
 "ys-gym-erp": """- Si el humano pide expresamente "hacé el merge a main", se abre el PR de la rama de trabajo contra `main` y se mergea, sin pasar por `develop`.
- Todo PR que agregue una migración de Prisma avisa en su descripción que hay que aplicarla antes o junto con el deploy, y lista las variables de entorno nuevas.
""",
}
lines = open(path).read().split("\n")
out, skip = [], False
for ln in lines:
    m = re.match(r"^(#{2,3}) (.*)", ln)
    if m:
        lvl, title = len(m.group(1)), m.group(2)
        if title.startswith(REMOVE):
            skip = True; continue
        if skip and lvl == 2:
            skip = False
        elif skip and lvl == 3 and not title.startswith(("Decisiones", "Promover", "Nota")):
            skip = False
    elif skip and re.match(r"^# |^<!--", ln):
        skip = False
    if skip and re.match(r"^### Decisiones", ln): continue
    if not skip: out.append(ln)
# drop the "### Decisiones..." subsection (it is under the removed flow section)
text = "\n".join(out)
text = re.sub(r"\n### Decisiones del dueño del repo[^\n]*\n(?:(?!\n#{1,3} |\n<!--).*\n?)*", "\n", text)
if has_develop:
    br = "- `develop` es la rama de integración y `main` es producción. Los PR de ramas de trabajo apuntan a `develop`, nunca a `main`.\n- Promover `develop` → `main` (merge o PR) solo cuando el humano lo pide explícitamente, nunca como efecto de cerrar una tarea.\n"
    tgt = "`develop`"
else:
    br = "- `main` es producción. Los PR de ramas de trabajo apuntan a `main`.\n"
    tgt = "`main`"
block = FLOW.replace("@@BRANCHES@@", br).replace("@@TARGET@@", tgt) + EXTRA.get(repo, "")
if "## Git y flujo dev + review" in text:
    block = ""
if "\n## Checks" in text:
    text = text.replace("\n## Checks", "\n" + block + "\n## Checks", 1)
else:
    text = text.rstrip("\n") + "\n\n" + block
text = re.sub(r"\n{3,}", "\n\n", text).rstrip("\n") + "\n"
open(path, "w").write(text)
