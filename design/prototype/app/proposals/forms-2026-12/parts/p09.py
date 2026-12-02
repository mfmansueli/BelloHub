# -*- coding: utf-8 -*-
from kit import *
from p07 import *

# ---------- 9 ----------
path(9, 'p9', 'Antes de atender: 10 segundos', 'Só ler. O mesmo resumo abre pelo Início, pela Agenda e pela ficha. Nada para preencher.', name='Antes')
def P35(*a, **k): return at(phone(*a, **k), '15:35')
def vrow(i, n, t, s, ch='', to=''): return f'<div class="row"{D(to)}>{av(i)}<div class="rt"><b>{n}</b><span>{s}</span>{f"<div class=rc>{ch}</div>" if ch else ""}</div><span class="tm">{t}</span></div>'
RESTO = (vrow('JM', 'Júlia Mendes', '17:30', 'Glow Facial', '', 'a_nada'), vrow('RA', 'Renata Alves', '18:30', 'Limpeza de pele profunda', chip('Primeira visita', 'p'), 'a_primeira'))
# The rest of today's Home, below what the proposal changes.
def CASA(): return (lo(btn('Novo agendamento', 'sec2', 'cal', to='AD-01|sheet'), btn(W['registrar'], 'sec2', 'pen', to='IN-05|sheet'), sec('Hoje'),
    card(row(tile('chat', 'g'), 'Lembretes prontos para enviar', '2', to='IN-14')), sec('Para acompanhar'), card(row(av('BL'), 'Bia Lima', 'Registro pendente, Glow Facial, 24 de nov.', to='RA-18|cover')),
    sp('IN-20', sec('Para contatar')), card(row(av('EP'), 'Eva Prado', 'Último atendimento há 60 dias, e nada agendado.', to='CL-32'), row('', 'Ver todos', '3', to='IN-24')),
    card(row(tile('cal', 'g'), 'Esta semana', 'Horários livres: 14', to='AG-07'))),)
def home(dark=False, extra='', foco=None):
    h_ = (f'<div class="hm"><div><h3>Boa tarde, Luana</h3><p class="m mz">quarta-feira, 2 de dezembro</p></div><span class="av"{D("IN-04")}>LR</span></div>')
    lead = (f'<div class="hero hl"><div class="hlt"><span>A seguir · em 25 min</span><b>16:00</b></div><div class="hlc"{D("f_topo")}><span class="hav">MC</span><div><b>Marina Costa</b><span>Limpeza de pele profunda · 75 min</span></div></div>'
            f'<div class="hls"{D("a_visita")}>{ic("alert",19,2)}<div><p>Alergias: Fragrância</p><p>Sensibilidades: Ácidos acima de 20%</p><p class="q">Última vez: leve ardência</p></div></div>'
            f'<div class="btn hb tp"{D("a_visita")}>Abrir</div><div class="hlk"{D("AD-18|sheet")}>Vai atrasar? Avise Marina</div></div>')
    return at(phone(ST, body(h_, foco or '', lead, sp('IN-02', sec('O resto do dia', '2 restantes')), card(*RESTO), *CASA(), style='top:64px;gap:13px'), tabs(0), extra, dark=dark), '15:35')
HOME_W = {'2 restantes': 'a_agenda'}
S(9, 'a_home', 'Início', 'proposta', home(), 'O cartão de hoje ganha três linhas: o que é importante e como foi a última vez. Hoje ele não mostra nada disso.')
wire('a_home', HOME_W)
def blk(top, hgt, n, s, ch='', to='', cl=''): return f'<div class="ab0 {cl}" style="top:{top}px;height:{hgt}px"{D(to)}><b>{n}</b><span>{s}</span>{ch}</div>'
def agenda():
    days = ''.join(f'<span class="{"on" if n == 2 else ""}"{D("one" if n == 2 else "AG-15|replace" if n == 29 else "AG-14|replace")}><small>{d}</small>{n}</span>' for d, n in zip(['dom.', 'seg.', 'ter.', 'qua.', 'qui.', 'sex.', 'sáb.'], [29, 30, 1, 2, 3, 4, 5]))
    hrs = ''.join(f'<i class="hr" style="top:{(h_ - 15) * 112}px"><em>{h_}:00</em></i>' for h_ in (15, 16, 17, 18, 19))
    return at(phone(ST, f'<div class="agt"><h3>Agenda</h3><span class="agb"><i{D("AG-03|menu")}>{ic("more",20,2)}</i><i{D("AD-01|sheet")}>{ic("plus",20,2)}</i></span></div>',
        body(seg(['Dia', 'Semana'], 0, ('', 'AG-05|replace')), f'<div class="wk">{days}</div>', '<div class="tl">' + hrs +
        blk(112, 138, 'Marina Costa', '16:00 · Limpeza de pele profunda', '<div class="rc">' + chip('Para lembrar', 'a', 'user') + chip('Confirmado', 'g') + '</div>', 'a_visita', 'tp') + blk(282, 100, 'Júlia Mendes', '17:30 · Glow Facial', '', 'a_nada') + blk(394, 100, 'Renata Alves', '18:30 · Limpeza de pele profunda', '', 'a_primeira') + '</div>', style='top:112px;gap:12px'), tabs(2)), '15:35')
S(9, 'a_agenda', 'Agenda', 'não muda', agenda(), 'A visita já mostra "Para lembrar" quando há algo. Tocar abre o resumo.')
def ACOES(card_):   # the actions of today's screen, below
    return (sp('AD-11', card(row(tile('shield', 'g'), 'Saúde e consentimentos', to='FC-34'))),
        card(row(tile('chat', 'g'), 'Mensagem', to='IN-17|sheet'), row(tile('clock'), 'Em atraso', to='AD-18|sheet'), row(tile('cal', 'r'), 'Remarcar', to='AD-19|sheet')), btn('Cancelar agendamento', 'des', to='AD-15|menu'))
def visita(top, card_, *more, btns=None, dark=False, extra='', reg=None):
    b = btn(W['registrar'], 'pri', 'pen', tp=True, to=(reg or 'r_topo') + '|cover')
    return at(phone(ST, nav(W['agendamento'], 'left', '<span class="tb"' + D('AD-14|sheet') + '>Editar</span>'), body(top, card_, *more, lo(*ACOES(card_)), style='gap:12px'), bot(btns if btns is not None else b), extra, dark=dark), '15:35')
VTOP = card(row(av('MC'), 'Marina Costa', 'Hoje, 16:00 · Limpeza de pele profunda', chip('Confirmado', 'g'), to='f_topo'))
def visita_m(dark=False): return visita(VTOP, antes(ato='f_sobre'), sec('Antes de começar'), card(row(tile('shield', 'g'), 'Consentimento assinado', '3 de mar. de 2025', to='FC-34')), dark=dark)
S(9, 'a_visita', 'Agendamento, com o resumo', 'proposta', visita_m(), 'O resumo fica no topo, em ordem: alergias, o que lembrar, última vez. Hoje essas partes ficam espalhadas pela tela.')
S(9, 'a_muito', 'Muita coisa para lembrar', 'proposta', visita(VTOP, antes(alert=('<b>Alergias:</b> Fragrância, Látex', MAR[1], MAR[2]), lem=('Extração só na zona T', 'Prefere fim da tarde'), more='Ver mais 3 em Sobre Marina', ato='f_sobre')), 'Alergias aparecem sempre inteiras. O resto mostra as duas primeiras linhas e quantas faltam.', st=('Muita coisa para lembrar', 'a_visita'))
S(9, 'a_primeira', 'Primeira vez', 'proposta', visita(card(row(av('RA'), 'Renata Alves', 'Hoje, 18:30 · Limpeza de pele profunda', chip('Primeira visita', 'p'), to='f_vazia')),
    f'<div class="card bf"><div class="bfl"{D("f_vazia")}>{ic("user",20,1.9)}<div><b class="bt1">Primeira vez com você</b><p class="q">Ainda não há nada anotado sobre Renata.</p></div></div></div>',
    btn('Enviar formulário de saúde', 'sec2', 'doc', to='IN-17|sheet'), f('As respostas de Renata aparecem aqui.', 'text-align:center'), reg='RA-18'), 'Sem histórico, a tela diz isso e oferece um passo só.')
S(9, 'a_nada', 'Nada anotado na última vez', 'proposta', visita(card(row(av('JM'), 'Júlia Mendes', 'Hoje, 17:30 · Glow Facial', chip('Confirmado', 'g'), to='CL-09')),
    f'<div class="card bf"><div class="bfl"{D("FC-22")}>{ic("cal",20,1.9)}<div><b class="bt1">{W["ultima"]} · 5 de out.</b><p>Glow Facial</p><p class="q">Nada anotado nesse dia.</p></div></div></div>',
    btn('Anotar aquele dia agora', 'sec2', 'pen', to='RA-18|cover'), reg='RA-18'), 'Não inventa nada. Dá para anotar aquele dia, se ainda lembrar.')
S(9, 'a_bloq', 'App bloqueado', 'não muda', at(phone(ST, f'<div class="ok" style="margin-top:250px"><span class="okc" style="background:var(--pw);color:var(--pt)">{ic("lock",34,2)}</span>{h("O Bello Hub está bloqueado", "As informações dos clientes estão protegidas.")}</div>', bot(btn('Desbloquear com Face ID', 'pri', 'face', to='SY-07|menu'), btn('Não consegue abrir?', 'link', to='EN-18'))), '15:35'), 'Nenhum nome e nenhuma alergia aparecem antes de desbloquear.', st=('App bloqueado', 'a_home'))
chain(9, 'a_home', 'a_visita', 'r_topo', label='Pelo Início')
chain(9, 'a_agenda', 'a_visita', label='Pela Agenda')
chain(9, 'f_topo', 'a_visita', label='Pela ficha')
branch(9, 'a_home', ('app bloqueado', 'a_bloq'))
branch(9, 'a_visita', ('muita coisa', 'a_muito'), ('primeira vez', 'a_primeira'), ('nada anotado', 'a_nada'))

# ---------- 10 ----------
path(10, 'p10', 'Depois de atender: 30 segundos', 'Um lugar só para anotar: Registrar atendimento. Fale ou toque, finalize, e o app guarda no dia certo.', name='Depois')
def P17(*a, t='17:18', **k): return at(phone(*a, **k), t)
TAB5 = ((26, 794, 70, 60, 'tab:0'),)
S(10, 'v_hoje', 'Registrar atendimento', 'hoje', 'IMG:visit-1', 'O cliente aparece só com o nome e, se houver, o aviso de alergia.', st=('Como é hoje', 'r_topo'), hs=((16, 72, 46, 46, 'v_sair'), (20, 130, 362, 78, 'RA-07'), (310, 235, 70, 70, 'RA-08'), (18, 405, 100, 125, 'FT-01'), (18, 770, 366, 60, 'RA-04')))
RN = lambda sub='Rascunho salvo às 17:18': nav(W['registrar'], 'x', '', sub=sub, lto='v_sair|menu')
PROC, PROD = ['Limpeza de pele profunda', 'Extração', 'LED'], ['Ácido mandélico', 'Niacinamida', 'Vitamina C', 'Ácido hialurônico']
PELE, AREA = ['Mista', 'Oleosa', 'Seca', 'Desidratada', 'Sensível'], ['Rosto todo', 'Zona T', 'Bochechas', 'Testa']
SENS, CUID = ['Confortável', 'Leve ardência', 'Incômodo'], ['Use FPS 50 todo dia', 'Não use ativos por 3 dias', 'Use sabonete suave']
def strip(): return f'<div class="card bf str"{D("r_sobre|sheet")}><div class="bfl">{ic("user",20,1.9)}<div><b class="bt1">{W["sobre_m"]}</b><p class="al1">{ic("alert",16,2)} Alergias: Fragrância</p><p>Sensibilidades: Ácidos acima de 20%</p><p class="q">Extração só na zona T</p></div>{CH}</div></div>'
SVC = card(row(tile('cut', 'r'), 'Limpeza de pele profunda', 'Hoje · agendamento das 16:00', end=f'<i class="al"{D("RA-08|sheet")}>Trocar</i>'))
NOVA = 'RA-09|sheet'
ANAM = fld('Anamnese do dia', 'Anamnese do dia', True, to='r_campos|replace')
BFIN = lambda to='r_salvo|replace', tp=True: bot(btn('Finalizar', tp=tp, to=to))
CIMA = lambda: (strip(), SVC, btn('Usar como base', 'sec2', 'copy', to='r_base|sheet'),
    sec('Fotos'), f'<div class="pht"><span{D("FT-01|cover")}>{ic("cam",24)}Tirar foto</span><span{D("SY-02|sheet")}>{ic("photo",24)}Galeria</span></div>')
ANAM2 = fld('Anamnese do dia', 'Anamnese do dia', True, to='toggle')
NOVO = lambda: card(add('Novo campo', 'Faltou algum campo? Crie aqui', to='r_novo|sheet'))
def VAZIO(): return (chips(PROC, (), 'Procedimento', NOVA), chips(PROD, (), 'Produtos e ativos', NOVA), chips(PELE, (), 'Condição da pele', NOVA), chips(AREA, (), 'Áreas', NOVA))
def FIM0(): return (sp('RA-02', sec('Como foi')), fld('Resultado', 'Resultado', True, to='toggle'), chips(SENS, (), 'Sensação relatada'), chips(CUID, (), 'Cuidados pós'), fld(W['proxima'], W['proxima'], True, to='toggle'), NOVO())
def r_topo_(dark=False): return P17(ST, RN('Salva sozinho'), body(*CIMA(), sec('O que foi feito'), ANAM, lo(*VAZIO()), lo(*FIM0())), BFIN('r_falta|replace', False), dark=dark)
S(10, 'r_topo', 'Registrar atendimento', 'proposta', r_topo_(), 'No topo, Sobre Marina é só para ler. Embaixo, só o que é de hoje. Usar como base já existe.')
CAMP = lambda: (chips(PROC, (0, 1), 'Procedimento', NOVA), chips(PROD, (0, 1), 'Produtos e ativos', NOVA), chips(PELE, (0,), 'Condição da pele', NOVA), chips(AREA, (1,), 'Áreas', NOVA))
def fimf(novo_=''):
    return (fld('Pele mais calma', 'Resultado'), chips(SENS, 1, 'Sensação relatada'), novo_, chips(CUID, (0, 1), 'Cuidados pós'),
        fld('Testar LED azul', W['proxima']))
# The whole form around the fields a board draws: what is above them and what comes after.
def ACIMA(): return lo(*CIMA())
def ABAIXO(novo_=''): return cv(fld('Resultado', 'Resultado', True, to='r_fim|replace')) + lo(sp('10D RA-02', sec('Como foi')), *[x for x in fimf(novo_) if x], NOVO())
S(10, 'r_campos', 'Os campos do dia', 'não muda', P17(ST, RN(), body(ACIMA(), sec('O que foi feito'), lo(ANAM2), *CAMP(), ABAIXO()), BFIN()), 'Opções prontas, um toque cada. Vêm da sua profissão e do que você já usou.', st=('Rolando a tela', 'r_topo'))
S(10, 'r_fim', 'O fim do formulário', 'proposta', P17(ST, RN(), body(sec('Como foi'), *fimf(), NOVO()), BFIN()), '"Lembrar na próxima vez" vale uma vez e já existe. "Novo campo" aqui é novo: hoje só em Mais.', st=('Rolando até o fim', 'r_topo'), part='r_campos')
S(10, 'r_base', 'Usar como base', 'não muda', P17(ST, sheet(nav('Usar como base', 'x', ''), body(m('Escolha o que copiar de 12 de nov. Só os campos vazios recebem.'), card(row('', 'Procedimento', 'Limpeza de pele profunda, Extração, LED', end=tg()), row('', 'Produtos e ativos', 'Ácido mandélico, Niacinamida', end=tg()), row('', 'Áreas', 'Zona T, Bochechas', end=tg()), row('', 'Sensação relatada', 'Leve ardência', end=tg(False))),
    f('Fotos, resultado e reação nunca são copiados.', 'padding:0 4px')), bot(btn('Usar', tp=True, to='r_campos|replace'))), sheet_bg=True), 'Copia do último atendimento do mesmo serviço. Você confere antes de finalizar.')
S(10, 'r_sobre', 'Ler Sobre Marina sem sair', 'proposta', P17(ST, sheet(nav('Sobre Marina', 'x', '', sub='Só para ler'), body(antes(lem=('Extração só na zona T', 'Prefere fim da tarde'), to='d_ant'), card(qa('Tipo de pele', 'Mista'), qa('Rotina em casa', 'Sabonete suave e protetor solar todo dia')), btn('Abrir a ficha', 'link', to='f_topo'))), sheet_bg=True), 'Abre por cima. O rascunho fica onde está.')
S(10, 'r_novo', 'Novo campo, aqui mesmo', 'nova', at(novo(PL_REG, 'Tipo de extração', ['Manual', 'Espátula ultrassônica'], V_NEC, 'r_novo_ok'), '17:18'), 'A mesma tela de O que anotar. Criado aqui, vale para este e para os próximos atendimentos.')
S(10, 'r_novo_ok', 'O campo novo no formulário', 'nova', P17(ST, RN(), body(ACIMA(), lo(sec('O que foi feito'), ANAM2, *CAMP()), sec('Como foi'), *fimf('<div class="hlb">' + chips(['Manual', 'Espátula ultrassônica'], (), 'Tipo de extração') + '</div>'), lo(NOVO())), BFIN(), toast('Campo adicionado', b=112)), 'Aparece onde fez falta e continua nos próximos. Nada do que você escreveu se perde.')
S(10, 'r_falta', 'Falta um campo necessário', 'não muda', P17(ST, RN(), body(ACIMA(), line('alert', 'Falta preencher: Procedimento e Produtos e ativos. Seu rascunho está salvo.', 'a'), sec('O que foi feito'), lo(ANAM2), chips(['Limpeza de pele profunda', 'Extração', 'LED'], (), 'Procedimento · necessário', NOVA), chips(['Ácido mandélico', 'Niacinamida', 'Vitamina C'], (), 'Produtos e ativos · necessário', NOVA), chips(['Mista', 'Oleosa', 'Seca', 'Desidratada'], (), 'Condição da pele'), lo(chips(AREA, (), 'Áreas', NOVA), *FIM0())), bot(more(btn('Finalizar', to='toggle'), line('alert', 'Ainda falta o que está marcado em cima.', 'a')))).replace('<span class="ck" data-toggle="">', '<span class="ck"' + D('r_campos|replace') + '>'), 'O app leva até o que falta. Só o que você marcou como necessário trava.')
S(10, 'v_sair', 'Sair no meio', 'não muda', 'IMG:visit-4', 'O rascunho fica salvo. Dá para terminar depois.', hs=((0, 60, 402, 690, 'dismiss'), (30, 212, 206, 46, 'r_rasc'), (30, 268, 206, 46, 'RA-06'), (30, 324, 206, 46, 'r_campos'), (18, 770, 366, 60, 'r_salvo')))
RASC = card(row(tile('pen', 'r'), 'Marina Costa', 'Rascunho · Limpeza de pele profunda · Hoje', to='r_volta|cover'))
S(10, 'r_rasc', 'Voltar depois', 'não muda', at(phone(ST, body(f'<div class="hm"><div><h3>Boa tarde, Luana</h3><p class="m mz">quarta-feira, 2 de dezembro</p></div><span class="av"{D("IN-04")}>LR</span></div>', f'<div class="hero hl"><div class="hlt"><span>A seguir · em 8 min</span><b>17:30</b></div><div class="hlc"{D("CL-09")}><span class="hav">JM</span><div><b>Júlia Mendes</b><span>Glow Facial · 60 min</span></div></div><div class="btn hb"{D("a_nada")}>Abrir</div><div class="hlk"{D("AD-18|sheet")}>Vai atrasar? Avise Júlia</div></div>', sec('Para acompanhar'), RASC, sec('O resto do dia'), card(RESTO[1]), style='top:64px;gap:13px'), tabs(0)), '17:22'), 'Ligação, outro cliente, bateria: o rascunho espera no Início e na ficha.')
S(10, 'r_volta', 'De onde parou', 'não muda', P17(ST, RN('Rascunho salvo'), body(ACIMA(), sec('O que foi feito'), lo(ANAM2), *CAMP()[:3], lo(chips(AREA, (), 'Áreas', NOVA)), ABAIXO()), BFIN(), t='17:40'), 'Tudo como você deixou, mesmo se o app fechou.')
S(10, 'r_off', 'Sem internet', 'não muda', P17(ST, RN('Rascunho salvo às 17:19'), body(ACIMA(), sec('O que foi feito'), lo(ANAM2), *CAMP(), lo(*FIM0())), BFIN()).replace('<i></i><b></b>', ic('wifi', 17, 2) + '<b></b>', 1), 'Sem internet nada muda: tudo é salvo neste iPhone.', st=('Sem internet', 'r_topo'))
S(10, 'r_erro', 'Não deu para salvar', 'não muda', P17(ST, RN('Não salvo'), body(f'<p class="line c mz">{ic("alert",17,1.9)}<span>Ainda não foi salvo. O que você escreveu continua aqui. <b class="na1"{D("r_campos|replace")}>Tentar de novo</b></span></p>', sec('O que foi feito'), lo(ANAM2), *CAMP(), lo(*FIM0())), BFIN('r_salvo|replace', False)), 'O app tenta de novo e não fecha sem avisar.', st=('Não salvou', 'r_campos'))
def lem(on='', foot='', ch=None):
    L = ch or ['Leve ardência', 'Pele mais calma', 'Ácido mandélico', 'Niacinamida', 'Zona T']
    cs = ''.join(f'<span class="{cls("ck", "on" if x == on else "")}"{D("r_desfeito|replace" if x == on else "toggle" if on else "r_lembrado|replace")}>{ic("check",14,3) if x == on else ""}{x}</span>' for x in L) + f'<span class="ck new"{D("r_escrever|sheet")}>+ Escrever</span>'
    return f'<div class="card lem"><div class="lemh">{ic("user",20,1.9)}<b>Lembrar sempre sobre Marina?</b></div><p class="f mz">Opcional. Toque no que vale para toda vez.</p><div class="chips">{cs}</div>{foot}</div>'
HOJE = [('Procedimento', 'Limpeza de pele profunda, Extração'), ('Produtos e ativos', 'Ácido mandélico, Niacinamida'), ('Condição da pele', 'Mista'), ('Áreas', 'Zona T'), ('Resultado', 'Pele mais calma'), ('Sensação relatada', 'Leve ardência')]
def salvo(lem_, extra='', dark=False):
    return P17(ST, body(f('Marina Costa · Hoje · 16:00'), h('Atendimento salvo'), f'<div class="rc" style="margin-top:-6px">{chip("Finalizado", "g", "check")}{chip("Editável até amanhã às 17:20")}</div>', lem_,
        sec('Próximos passos'), card(row(tile('chat', 'g'), 'Enviar cuidados e check-in', 'Mensagem pronta', to='IN-17|sheet'), row(tile('cal', 'r'), 'Agendar retorno', 'Em 4 semanas · 30 de dez.', to='AD-01|sheet'), row(tile('check', 'g'), 'Marcar como concluído', 'Agendamento das 16:00', to='AD-25')),
        sec('Resumo', 'Abrir atendimento', 'd_det'), lo(card(*[qa(a, b) for a, b in HOJE]), card(row(tile('photo', 'g'), 'Criar post de antes e depois', 'Para Instagram e WhatsApp', to='FT-11|cover'))), style='top:70px;gap:12px'), bot(btn('Concluir', tp=not extra, to='f_hist')), extra, t='17:20', dark=dark)
S(10, 'r_salvo', 'Atendimento salvo', 'proposta', salvo(lem()), 'O cartão é novo e não atrapalha: nada vem marcado e Concluir está sempre ali. O que já está em Sobre Marina não é oferecido.')
LOK = lambda t: f'<p class="line mz" style="color:var(--gt)">{ic("check",17,2.4)}<span>{t} <b class="na1"{D("r_desfeito|replace")}>Desfazer</b> · <b class="na1"{D("f_sobre2")}>Ver</b></span></p>'
S(10, 'r_lembrado', 'Um toque, lembrado', 'proposta', salvo(lem('Leve ardência', LOK('Agora está em Sobre Marina.'))), 'Vira uma linha em Observação, que já aparece antes de todo atendimento. Novo: a data da linha.')
S(10, 'r_escrever', 'Escrever o que lembrar', 'nova', P17(ST, sheet(nav(W['sempre'], 'x', 'Salvar', rtp=True, to='r_lembrado', sub='Sobre Marina'), body(f'<div class="fld" style="min-height:104px">Ácido mandélico arde um pouco. Avisar antes.</div>', line('user', 'Aparece antes de todo atendimento de Marina. Só você vê.')), inset=58), sheet_bg=True, t='17:20'), 'Para quando nenhuma opção diz tudo. Uma frase basta.')
S(10, 'r_desfeito', 'Desfeito', 'nova', salvo(lem(), toast('Não vai mais lembrar', 'undo', 112)), 'Tocar de novo, ou em Desfazer, tira a linha de Sobre Marina.')
S(10, 'r_lemb_erro', 'Não deu para lembrar', 'nova', salvo(lem('', f'<p class="line c mz">{ic("alert",17,1.9)}<span>O atendimento está salvo. Esta linha não. <b class="na1"{D("r_lembrado|replace")}>Tentar de novo</b></span></p>')), 'Uma falha aqui não mexe no atendimento.', st=('Não salvou a linha', 'r_salvo'))
def DETF():   # the rest of today's screen
    return (sp('FC-18', sec('Fotos deste atendimento')), f'<div class="pht"><span{D("FC-12|cover")}>{ic("photo",24)}Antes</span><span{D("FC-12|cover")}>{ic("photo",24)}Depois</span></div>', btn('Comparar antes e depois', 'sec2', 'copy', to='FC-13'), btn('Criar post', 'sec2', 'share', to='FT-11|cover'), f('Só você vê cada foto até decidir compartilhar.', 'padding:0 4px'),
        sp('FC-64', sec('Orientações e próximos passos')), card(qa('Cuidados pós', 'Use FPS 50 todo dia, Não use ativos por 3 dias')), sec('Depois do atendimento'), btn('Anotar uma reação', 'sec2', 'alert', to='FC-26'),
        btn('Usar como base para novo atendimento', 'sec2', to='FC-20'), f('Registros bloqueados nunca são sobrescritos: as mudanças viram correções, com o motivo.', 'padding:0 4px'), btn('Histórico de alterações', 'link', 'hist', to='FC-23'))
def det(d, quando, chs, feito, menu_='d_menu', dark=False, extra='', edit='r_campos|cover'):
    return P17(ST, nav(W['atend'] + ' · ' + d, 'left', f'<span class="cb"{D(menu_ + "|menu")}>{ic("more",20,2.1)}</span>', sub='Marina Costa'), body(f'<div class="card res"><span class="f">{quando}</span><b class="big" style="font-size:23px">Limpeza de pele profunda</b><div class="rc">{chs}</div></div>', sec('O que foi feito'), card(*[qa(a, b) for a, b in feito[:4]]), sec('Resultado e reação'), card(*[qa(a, b) for a, b in feito[4:]]), btn('Complementar ou corrigir', 'sec2', to=edit), lo(*DETF()), style='gap:12px'), extra, t='17:21', dark=dark)
CHOJE = chip('Finalizado', 'g', 'check') + chip('Editável até amanhã às 17:20')
S(10, 'd_det', 'Detalhes do atendimento', 'proposta', det('2 de dez.', 'Hoje, 16:00', CHOJE, HOJE, 'd_dmenu'), 'O título diz o dia. Hoje é só "Atendimento".')
def vmenu(): return dim() + menu([('Lembrar sempre', 'user', 'tp', '', 'd_lembrar|sheet'), '-', ('Anotar uma reação', 'alert', '', '', 'FC-26'), ('Adicionar correção', 'pen', '', '', 'd_corr|sheet')], 'right:16px;top:108px;width:250px')
S(10, 'd_dmenu', 'Menu dos detalhes', 'proposta', det('2 de dez.', 'Hoje, 16:00', CHOJE, HOJE, 'd_dmenu', extra=vmenu()), 'Uma linha nova no menu que já existe, para quem só lembrou depois.')
chain(10, 'r_topo', 'r_campos', 'r_fim', 'r_salvo', 'r_lembrado', 'f_sobre2', label='Anotar e finalizar')
chain(10, 'v_sair', 'r_rasc', 'r_volta', label='Parou no meio (ligação, outro cliente)')
chain(10, 'd_det', 'd_dmenu', 'd_lembrar', label='Depois, pelos detalhes')
branch(10, 'r_topo', ('hoje', 'v_hoje'), ('ler tudo', 'r_sobre'), ('usar como base', 'r_base'), ('sem internet', 'r_off'))
branch(10, 'r_campos', ('falta um campo', 'r_falta'), ('não salvou', 'r_erro'))
branch(10, 'r_fim', ('criar campo', 'r_novo'), ('campo criado', 'r_novo_ok'))
branch(10, 'r_lembrado', ('escrever', 'r_escrever'), ('desfazer', 'r_desfeito'), ('falhou', 'r_lemb_erro'))

# ---------- 14 ----------
path(14, 'p14', 'A ficha do cliente', 'A pasta com tudo. Histórico guarda os atendimentos, um por data. Sobre guarda o que vale sempre.', name='Ficha')
def ftopo(extra='', dark=False): return at(phone(ST, nav('', 'left', 'more', to='ficha_menu|menu'), body(hero(), antes(lem=(), ato='f_sobre'), nextstep(), secs(0), lo(sp('FC-02', HIST()[0]), HIST()[1]), style='gap:11px'), tabs(1), extra, dark=dark), '15:35')
S(14, 'f_topo', 'Ficha, o topo', 'proposta', ftopo(), 'O mesmo resumo do agendamento, menor. "Última vez" é novo aqui.')
S(14, 'f_hist', 'Histórico', 'proposta', P17(ST, nav('Marina Costa', 'left', 'more'), body(topo(), secs(0), FILT, card(hcard('2 de dez.', 'Limpeza de pele profunda', 'Ácido mandélico, Niacinamida · Leve ardência', 'd_det'), hcard('12 de nov.', 'Limpeza de pele profunda', 'Ácido mandélico, Niacinamida · Pele mais calma', 'd_ant'), hcard('15 de out.', 'Hidratação facial', 'Ácido hialurônico · Bem hidratada', 'FC-17'), hcard('17 de set.', 'Glow Facial', 'Vitamina C · Pele com viço', 'FC-17')), style='gap:12px'), tabs(1), t='17:22'), 'Ícone, data e a palavra Atendimento: dá para saber o que é cada linha.')
def kv(l, v, small='', to='', c=''): return f'<div class="{cls("qa kv",c)}"{D(to)}><span>{l}</span><div><b>{v}</b>{f"<small>{small}</small>" if small else ""}</div></div>'
PREENCH = '<i class="al">Preencher</i>'
OBS = 'Pele reage a calor. Começar com água morna.'
OBS2 = '<b>Sensação relatada: Leve ardência</b><small>Desde 2 de dez., do atendimento</small>'
def DADOS():   # the rest of today's piece
    return (sp('FC-04', sec('Dados', 'Editar', 'CL-11')), card(qa('Cliente desde', '3 de mar. de 2025'), qa('Próximo agendamento', 'Nada agendado', f'<i class="al"{D("AD-01|sheet")}>Agendar</i>')), sec('Planos de tratamento'), card(add('Novo plano de tratamento', to='FC-32|sheet')),
        sp('FC-59', sec('Hábitos')), card(qa('Atendimentos', '9'), qa('Cancelamentos', '0'), qa('Faltas sem aviso', '0'), qa('Cancelamentos tardios', '0'), qa('Costuma agendar', 'Tardes'), qa('Mais agendado', 'Limpeza de pele profunda'), qa('Origem', 'Adicionado por você')), f('Só você vê.', 'padding:0 4px'))
def sobre(obs2=False, rot='Sabonete suave e protetor solar todo dia', rots='', tipo=True, dur=None, extra='', hl='', off=False, t='17:22', dark=False, back='back'):
    rows = [kv('Alergias', 'Fragrância', to='FC-05'), kv('Sensibilidades', 'Ácidos acima de 20%', to='FC-05'), kv('Preferências', 'Prefere fim da tarde, Água morna na limpeza', to='FC-05'), kv('Pedidos', 'Extração só na zona T', to='FC-05'),
            kv('Observação', OBS + ('</b>' + OBS2.replace('</b><small>', '</b><small>') + '<b hidden>' if obs2 else ''), to='f_item|sheet', c='hl' if hl == 'obs' else '')]
    if tipo: rows.append(kv('Tipo de pele', 'Mista', to='i_enche|sheet') if not off else kv('Tipo de pele', 'Mista', 'Campo desligado', to='edit_campo|sheet', c='offk'))
    rows.append(kv('Rotina em casa', rot, rots, to='i_enche|sheet', c='hl' if hl == 'rot' else ''))
    if dur is not None: rows.append(kv(DUR, dur or PREENCH, to='i_enche|sheet', c='hl' if hl == 'dur' else ''))
    return P17(ST, nav('Marina Costa', 'left', 'more', to='ficha_menu|menu'), body(topo(), secs(2), f'<div class="sbh">{tile("user","p")}<div><b>{W["sobre_m"]}</b><span>O que vale sempre. Só você vê.</span></div></div>', card(*rows, add(to='f_novo|sheet')), lo(*DADOS())), tabs(1), extra, t=t, dark=dark)
S(14, 'f_sobre', 'Sobre Marina', 'proposta', sobre(t='15:36'), 'Proposta para a aba Informações de hoje. O ícone da pessoa marca o que vale sempre. Tocar numa linha corrige.')
S(14, 'f_sobre2', 'Depois de "Lembrar sempre"', 'proposta', sobre(obs2=True, hl='obs', extra=toast('Lembrado' + f' <b class="na1"{D("f_tirado|replace")}>Desfazer</b>', b=96)), 'A linha nova, com a data. Aparece em Importante saber no próximo atendimento.')
S(14, 'f_item', 'Corrigir ou tirar', 'proposta', P17(ST, sheet(nav('Observação', 'x', 'Salvar', sub=W['sobre_m'], rtp=True, to='f_sobre2|replace'), body(card(row('', OBS, '', to='toggle', end=f'<i class="tr"{D("f_tirado|replace")}>{ic("trash",19)}</i>'), row('', 'Sensação relatada: Leve ardência', 'Desde 2 de dez., do atendimento', to='toggle', end=f'<i class="tr"{D("f_tirado|replace")}>{ic("trash",19)}</i>')), btn('Escrever outra', 'link', 'plus', to='r_escrever|sheet'), f('Toque numa linha para corrigir. Ela mostra desde quando vale.', 'padding:0 4px'))), sheet_bg=True), 'Cada linha pode ser corrigida ou tirada. A data é nova: hoje a observação é um texto só.')
S(14, 'f_tirado', 'Tirado, com desfazer', 'nova', sobre(extra=toast('Tirado de Sobre Marina' + f' <b class="na1"{D("f_sobre2|replace")}>Desfazer</b>', 'trash', 96)), 'Sem pergunta antes: dá para desfazer. O atendimento daquele dia não muda.')
S(14, 'f_novo', 'Novo campo, dentro da ficha', 'nova', at(novo(PL_INFO, DUR, ['Prefere conversar', 'Prefere silêncio', 'Tanto faz'], V_IMP, 'f_novo_ok'), '17:22'), 'Criado aqui, vale sempre, para todos os clientes. A mesma tela das outras portas.')
S(14, 'f_novo_ok', 'O campo novo em Sobre', 'nova', sobre(dur='', hl='dur', extra=toast('Campo adicionado', b=96)), 'Já pronto para preencher.')
def enche(txt, right=None, extra='', cover=''):
    r = right or f'<span class="tb go"{D("i_ok|replace")}>Salvar</span>'
    return P17(ST, sheet(nav('Preencher', 'x', r, lto='i_sair|menu'), body(chips(['Prefere conversar', 'Prefere silêncio', 'Tanto faz'], txt, DUR), extra, f('Fica em Sobre Marina. Só você vê.', 'padding:0 4px'))), cover, sheet_bg=True)
S(14, 'i_enche', 'Preencher', 'não muda', enche(1), 'Um campo por vez.')
S(14, 'i_salva', 'Salvando', 'nova', enche(1, '<span class="tb go off"' + D('i_ok|replace') + '>Salvando…</span>'), 'A tela só fecha quando o dado estiver guardado.', st=('Salvando', 'i_enche'))
S(14, 'i_erro', 'Não deu para salvar', 'proposta', enche(1, extra=note_card('alert', 'Não foi possível salvar', 'Sua escolha continua aqui. Veja o espaço do iPhone e tente de novo.', 'a')), 'Hoje a tela fecha antes e o dado se perde.', st=('Não salvou', 'i_enche'))
S(14, 'i_sair', 'Sair sem salvar', 'nova', enche(1, cover=dim() + ask('Descartar as alterações?', '', [('Descartar', 'des', 'f_sobre'), ('Continuar editando', 'tp', 'i_enche')], 'left:16px;top:128px;width:250px')), 'A mesma pergunta do resto do app. Hoje o X fecha sem perguntar.')
S(14, 'i_ok', 'Guardado', 'proposta', sobre(dur='Prefere silêncio', hl='dur', extra=toast('Salvo em Sobre Marina', b=96)), 'Volta para o lugar onde você estava.')
S(14, 'f_vazia', 'Ficha nova, nada anotado', 'proposta', P17(ST, nav('Renata Alves', 'left', 'more'), body(secs(2), f'<div class="sbh">{tile("user","p")}<div><b>Sobre Renata</b><span>O que vale sempre. Só você vê.</span></div></div>', card(*[kv(x, '<i class="al">Adicionar</i>', to='FC-05') for x in ('Alergias', 'Sensibilidades', 'Preferências', 'Pedidos', 'Observação')], *[kv(x, PREENCH, to='i_enche|sheet') for x in ('Tipo de pele', 'Rotina em casa')], add(to='f_novo|sheet'))), tabs(1), t='15:36'), 'Os campos já vêm prontos. Preencha só o que souber.')
ANT = [('Procedimento', 'Limpeza de pele profunda, Extração, LED'), ('Produtos e ativos', 'Ácido mandélico, Niacinamida'), ('Condição da pele', 'Mista, Desidratada, Poros dilatados'), ('Áreas', 'Zona T, Bochechas'), ('Resultado', 'Pele mais calma'), ('Sensação relatada', 'Leve ardência'), ('Reação', 'Eritema leve')]
CANT = chip('Finalizado', 'g', 'check') + chip('Bloqueado', '', 'lock')
S(14, 'd_ant', 'Um atendimento antigo', 'proposta', det('12 de nov.', '12 de nov., 16:00', CANT, ANT, edit='d_corr|sheet'), 'Depois de 24 horas só muda por correção. Lembrar sempre continua livre.')
S(14, 'd_menu', 'Menu de um atendimento antigo', 'proposta', det('12 de nov.', '12 de nov., 16:00', CANT, ANT, extra=vmenu()), 'O mesmo menu, com Lembrar sempre no alto.')
S(14, 'd_lembrar', 'Lembrar sempre, depois', 'nova', P17(ST, sheet(nav(W['sempre'], 'x', '', sub=W['sobre_m']), body(m('Toque no que vale para toda vez.'), '<div class="chips">' + ''.join(f'<span class="ck"{D("f_sobre2")}>{x}</span>' for x in ['Leve ardência', 'Eritema leve', 'Ácido mandélico', 'Niacinamida', 'LED', 'Pele mais calma']) + f'<span class="ck new"{D("r_escrever|sheet")}>+ Escrever</span></div>', line('user', 'Aparece antes de todo atendimento de Marina.'))), sheet_bg=True), 'As opções são o que foi anotado naquele dia. O atendimento não muda.')
S(14, 'd_corr', 'Corrigir um atendimento bloqueado', 'não muda', P17(ST, sheet(f'<div class="ctitle"><h3>Adicionar correção</h3>{cb("x", to="dismiss")}</div>', body(
    m('É salva como uma nova entrada. O original não muda.'),
    chips(['Notas internas', 'Técnica', 'Produtos', 'Detalhes do resultado', 'Reação', 'Cuidados pós-atendimento', 'Próxima sessão', 'Lembrar na próxima vez'], 0, 'Campo'),
    fld('Pele um pouco sensível.', 'O que deve ser corrigido?', style='min-height:80px'), fld('Opcional: por que mudou', 'Motivo', True),
    chips(['Digitei errado', 'Esqueci de anotar', 'O cliente lembrou depois']), cl='cbody', style='gap:13px'), bot(btn('Salvar correção', to='d_ant'))), sheet_bg=True), 'O original não muda. A correção entra como nova linha.')
chain(14, 'f_topo', 'f_hist', 'd_ant', 'd_menu', 'd_lembrar', label='Atendimentos, um por data')
chain(14, 'f_sobre', 'f_item', 'f_tirado', label='Sobre Marina: corrigir e tirar')
chain(14, 'f_novo', 'f_novo_ok', 'i_enche', 'i_salva', 'i_ok', label='Criar e preencher um campo')
branch(14, 'f_sobre', ('lembrado', 'f_sobre2'), ('ficha nova', 'f_vazia'))
branch(14, 'd_ant', ('corrigir', 'd_corr'))
branch(14, 'i_enche', ('sair sem salvar', 'i_sair'), ('falhou', 'i_erro'))
# boards of 7, 8 and 10 that show the record or the form
SCREENS['campo_info']['html'] = sobre(rot=ROT2, rots='De uma resposta, desde 2 de dez.', hl='rot', t='09:30').replace('@f_hist', '@campo_hist')
SCREENS['campo_hist']['html'] = SCREENS['campo_hist']['html'].replace('@f_sobre', '@campo_info')
SCREENS['des_ficha']['html'] = sobre(off=True, t='09:30')
