"""Simula a triagem do TriaChamados e gera as planilhas de carga (dados fictícios)."""
from datetime import datetime, timedelta
from pathlib import Path
import openpyxl

AQUI = Path(__file__).parent
CAT = {1: "Hardware", 2: "Rede", 3: "Sistema", 4: "Acesso", 5: "Outros"}
PRI = {1: ("Crítica", 4), 2: ("Alta", 8), 3: ("Média", 24), 4: ("Baixa", 72)}
# termo (sem acento, minúsculo), categoria (None = só urgência), pontos categoria, pontos urgência
REGRAS = [
    ("notebook", 1, 2, 0), ("computador", 1, 2, 0), ("impressora", 1, 3, 0), ("monitor", 1, 2, 0),
    ("mouse", 1, 2, 0), ("teclado", 1, 2, 0), ("nao liga", 1, 3, 2),
    ("internet", 2, 3, 1), ("wi fi", 2, 3, 0), ("wifi", 2, 3, 0), ("rede", 2, 2, 1), ("vpn", 2, 3, 1),
    ("sistema", 3, 2, 0), ("erro", 3, 2, 1), ("lento", 3, 1, 0), ("travando", 3, 1, 1), ("fora do ar", 3, 3, 3),
    ("senha", 4, 3, 1), ("login", 4, 3, 1), ("acesso", 4, 2, 0), ("bloqueado", 4, 2, 1),
    ("urgente", None, 0, 2), ("parado", None, 0, 3), ("parada", None, 0, 3), ("ninguem", None, 0, 3),
    ("todos", None, 0, 2), ("cliente", None, 0, 1), ("hoje", None, 0, 1),
]
def normalizar(t):
    t = t.lower()
    for de, para in zip("áàãâéêíóôõúç", "aaaaeeiooouc"): t = t.replace(de, para)
    for p in ".,;:!?-/\n": t = t.replace(p, " ")
    return " " + t + " "
def classificar(titulo, descricao):
    t = normalizar(titulo + " " + descricao)
    melhor, cat, cat_atual, pts, urg, termos = 0, 5, None, 0, 0, []
    for termo, c, pc, pu in sorted(REGRAS, key=lambda r: r[1] or 0):
        if c != cat_atual: cat_atual, pts = c, 0
        if f" {termo} " in t:
            termos.append(termo); urg += pu; pts += pc
            if c is not None and pts > melhor: melhor, cat = pts, c
    pri = 1 if urg >= 5 else 2 if urg >= 3 else 3 if urg >= 1 else 4
    return cat, pri, urg, termos
TESTES = [
    ("Internet caiu no setor", "Ninguém consegue trabalhar, está tudo parado."),
    ("Impressora não imprime", "A impressora do financeiro não puxa o papel."),
    ("Esqueci minha senha", "Meu login foi bloqueado depois de três tentativas."),
    ("Sistema fora do ar", "Todos sem emitir nota, cliente esperando."),
    ("Mouse novo", "Gostaria de trocar o mouse quando possível."),
    ("Notebook não liga", "Preciso dele hoje para uma apresentação."),
    ("Dúvida sobre crachá", "Como peço a segunda via?"),
    ("Pintura da parede", "A parede da sala está descascando."),
]
CARGA = [ # titulo, descricao, solicitante, setor, criado, status, responsavel, resolvido, solucao, categoria corrigida
    ("VPN não conecta", "Trabalho remoto parado desde cedo.", "Ana (fictícia)", "Vendas", "2026-12-28 09:00", 3, "Téc. Bruno", "2026-12-28 11:30", "Certificado da VPN renovado.", None),
    ("Impressora com falha", "A impressora mancha o papel.", "Carlos (fictício)", "Financeiro", "2026-12-28 10:15", 3, "Téc. Lia", "2026-12-29 09:00", "Cartucho substituído.", None),
    ("Erro ao emitir relatório", "O sistema mostra erro ao exportar.", "Diana (fictícia)", "Controladoria", "2026-12-29 08:40", 2, "Téc. Bruno", None, "", None),
    ("Sem acesso à pasta", "Preciso de acesso à pasta do projeto.", "Enzo (fictício)", "Projetos", "2026-12-29 14:00", 1, "", None, "", None),
    ("Login bloqueado", "Senha expirou e preciso entrar hoje.", "Flávia (fictícia)", "RH", "2026-12-30 08:10", 3, "Téc. Lia", "2026-12-30 09:00", "Senha redefinida pelo suporte.", None),
    ("Internet lenta", "Rede oscila em reunião com cliente.", "Gustavo (fictício)", "Vendas", "2026-12-30 10:00", 1, "", None, "", None),
    ("Computador travando", "Fica lento ao abrir o sistema.", "Helena (fictícia)", "Compras", "2026-12-30 15:20", 2, "Téc. Bruno", None, "", 1),
    ("Troca de teclado", "Algumas teclas do teclado falham.", "Igor (fictício)", "RH", "2026-12-31 09:30", 1, "", None, "", None),
]
def salvar(nome, cab, linhas):
    wb = openpyxl.Workbook(); ws = wb.active; ws.title = nome; ws.append(cab)
    for l in linhas: ws.append(l)
    wb.save(AQUI / f"{nome}.xlsx")
if __name__ == "__main__":
    print("| Título | Descrição | Categoria | Prioridade | Pontos de urgência |\n|---|---|---|---|---|")
    for t, d in TESTES:
        c, p, u, _ = classificar(t, d); print(f"| {t} | {d} | {CAT[c]} | {PRI[p][0]} | {u} |")
    salvar("RegraTriagem", ["Termo", "CategoriaId", "PontosCategoria", "PontosUrgencia", "IsAtivo"], [(*r, True) for r in REGRAS])
    linhas = []
    print()
    for t, d, sol, setor, cr, st, resp, res, solu, corr in CARGA:
        c, p, u, termos = classificar(t, d); cr = datetime.fromisoformat(cr); prazo = cr + timedelta(hours=PRI[p][1])
        res = datetime.fromisoformat(res) if res else None
        linhas.append((t, d, sol, setor, corr or c, c, p, st, resp, cr, prazo, res, "Termos: " + ", ".join(termos), solu, False))
        print(t, "|", CAT[c], "->", CAT[corr or c], "|", PRI[p][0], "| prazo", prazo, "| status", st)
    salvar("Chamado", ["Titulo", "Descricao", "SolicitanteNome", "Setor", "CategoriaId", "CategoriaSugeridaId", "PrioridadeId", "StatusId", "ResponsavelNome", "CriadoEm", "PrazoEm", "ResolvidoEm", "ExplicacaoTriagem", "Solucao", "IsEscalado"], linhas)
