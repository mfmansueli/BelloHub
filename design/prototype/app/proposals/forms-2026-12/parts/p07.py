# -*- coding: utf-8 -*-
from kit import *
from p05 import *

# ---------- 7 ----------
path(7, 'p7', 'Lembrar sempre uma resposta', 'O cliente respondeu algo que vale para sempre. Um toque leva para Sobre Marina, com o antes e o depois.')
def rrow(t, s, on=False, tp=False, c='', warn='', to='toggle'): return f'<div class="{cls("row",c,"tp" if tp else "")}"{D(to) if c != "no" else ""}><span class="rad {"on" if on else ""}"></span><div class="rt"><b>{t}</b><span>{s}</span>{warn}</div></div>'
def gs(*c, b='Lembrar sempre', tp=True, off=False, extra='', to='campo_ok'):
    return phone(ST, sheet(nav(W['sempre'], 'x', '', sub='Sobre Marina'), body(*c, style='gap:10px'), bot(btn(b, 'off' if off else 'pri', tp=tp and not off, to='' if off else to))), extra, sheet_bg=True)
ANS = lambda q='4. ' + Q4, a='Quase nunca': sec('Resposta') + card(row('', a, q, end='<i class="al" data-to="@resposta">Trocar</i>'))
NEWF = add(to='campo_novo')
def escolha(*rows): return ANS() + sec('Onde guardar') + card(*rows, NEWF)
MUDA = ba('Sabonete suave e protetor solar todo dia', 'Sabonete suave; protetor solar quase nunca', 'Agora', 'Depois', 'neu')
ORIG = card(row('', 'De onde veio', SKIN + ' · hoje, 09:12', to='resposta'))
SKY = [rrow('Rotina em casa', 'Texto livre', True), rrow('Observação', 'Texto livre'), rrow('Sensibilidades', 'Várias opções')]
S(7, 'campo', 'Escolher e conferir', 'proposta', gs(escolha(*SKY), MUDA, ORIG), 'O texto novo já vem pronto e dá para mudar. Nada muda antes do botão.')
S(7, 'campo_0', 'Ainda sem campo', 'nova', gs(ANS(), sec('Onde guardar'),
    note_card('note', 'Você ainda não tem um campo para isto', 'Crie um agora. Você volta para esta resposta.', 'p'), btn('Criar campo', 'sec2', 'plus', tp=True, to='campo_novo'), off=True), 'Hoje o app manda ir até Mais e o caminho acaba ali.', st=('Ainda sem campo', 'campo'))
KINDS = ['Texto livre', 'Uma opção', 'Várias opções', 'Número', 'Sim ou não']
def opts_(*o): return '<div><div class="lab">Opções</div>' + card(*[row('', x, end='') for x in o]) + '</div>'
S(7, 'campo_novo', 'Criar o campo aqui mesmo', 'nova', phone(ST, sheet(nav('Novo campo', 'x', 'Adicionar', sub=W['aba_info'], rtp=True, to='campo'), body(
    line('pin', 'Vai aparecer em Sobre, na ficha de cada cliente.'),
    fld('Uso do protetor solar', 'Nome'), chips(KINDS, 1, 'Tipo de resposta'),
    opts_('Todo dia', 'Algumas vezes', 'Quase nunca'),
    f('O nome e as opções vieram da pergunta. Mude o que quiser.', 'padding:0 4px'),
    line('undo', 'Depois de adicionar, você volta para a resposta de Marina.'))), sheet_bg=True), 'Já vem com as opções da pergunta.')
S(7, 'campo_tipo', 'O tipo não combina', 'nova', gs(escolha(SKY[0], rrow('Tipo de pele', 'Uma opção', c='no', warn='<em class="wr">Só aceita Normal, Oleosa, Seca ou Mista.</em>'), SKY[1]), MUDA, ORIG), 'O campo fica cinza, com o motivo. Outro continua escolhido.', st=('Tipo que não combina', 'campo'))
S(7, 'campo_ok', 'Guardado', 'proposta', phone(ST, nav('Resposta', 'left', ''), body(rhead(),
    f'<div class="nc g">{ic("check",20,2.3)}<div><b>Agora está em Sobre Marina</b><span class="nt">Rotina em casa: Sabonete suave; protetor solar quase nunca</span><b class="na" data-to="@campo_info">Ver em Sobre Marina</b></div></div>',
    sec('Sua anotação'), '<div class="fld">Bochechas mais secas que em outubro. Reforçar o protetor.</div>', btn('Lembrar mais uma', 'link', 'plus', to='campo')), bot(btn('Concluir revisão', tp=True, to='revisada'))), 'Você continua na resposta, com o atalho para conferir.')
ROT2 = 'Sabonete suave; protetor solar quase nunca'
S(7, 'campo_info', 'Onde aparece: Sobre Marina', 'proposta', None, 'A linha diz de onde veio e desde quando.')
S(7, 'campo_hist', 'Onde aparece: Histórico', 'proposta', phone(ST, nav('Marina Costa', 'left', 'more'), body(secs(0),
    '<div class="chips nw"><span class="ck on">Tudo</span><span class="ck">Atendimentos</span><span class="ck">Respostas</span><span class="ck">Check-ins</span></div>',
    card(row(tile('user', 'p'), 'Sobre Marina mudou', 'Rotina em casa, de “Sabonete suave e protetor solar todo dia” para “Sabonete suave; protetor solar quase nunca” · resposta de hoje', to='campo_info|replace'),
         row(tile('doc', 'n'), 'Resposta · hoje', SKIN + ' · Pontuação média', chip('Revisada'), to='revisada'), row(tile('cal', 'g'), '12 de nov. · Atendimento', 'Limpeza de pele profunda', to='d_ant'))), tabs(1)), 'A mudança fica no Histórico, com a origem.')
S(7, 'campo_falha', 'Não deu para guardar', 'proposta', gs(escolha(*SKY), MUDA,
    note_card('alert', 'Não foi possível guardar', 'Nada mudou em Sobre Marina. Sua escolha continua aqui.', 'a'), b='Tentar de novo'), 'Guarda tudo ou nada. Hoje pode mudar o campo e dizer que falhou.', st=('Não salvou', 'campo'))
chain(7, 'anotar', 'campo', 'campo_ok', 'campo_info')
branch(7, 'campo', ('sem campo ainda', 'campo_0'), ('criar campo', 'campo_novo'), ('tipo não combina', 'campo_tipo'), ('falhou', 'campo_falha'))
branch(7, 'campo_ok', ('também no Histórico', 'campo_hist'))

# ---------- 8 ----------
path(8, 'p8', 'Quase nunca: ' + W['personalizar'], 'Os campos já vêm prontos para a sua profissão. Só venha aqui se quiser mudar o que o app pergunta.', name='Quase nunca')
def edges(*x): return ((16, 58, 46, 46, 'back'),) + x
S(8, 'rec_hoje', 'Ficha e atendimento', 'hoje', 'IMG:record-client', 'Não dá para saber qual aba é de sempre e qual é do dia.', st=('Como é hoje', 'pers_info'), hs=edges((16, 220, 370, 60, 'edit_hoje')))
def fr(t, s, off=False, tp=False, to='edit_campo'): return f'<div class="{cls("row","tp" if tp else "")}"{D(to)}>{ic("grip",18,1.9,"color:var(--i3)")}<div class="rt"><b>{t}</b><span>{s}</span></div>{CH}</div>'
PTABS = ('pers_info|replace', 'pers_reg|replace')
DUR = 'Durante a sessão'
CLIF = [('Tipo de pele', 'Uma opção · 4 opções'), ('Rotina em casa', 'Texto livre')]
REGF = [('Procedimento', 'Várias opções · necessário'), ('Produtos e ativos', 'Várias opções · necessário'), ('Condição da pele', 'Várias opções · 7 opções'), ('Áreas', 'Várias opções · 6 opções'), ('Resultado', 'Texto livre'), ('Sensação relatada', 'Uma opção · criado por você')]
def pers(on=0, extra='', tpi=True, plus=None):
    if on == 0:
        rows = CLIF + ([plus] if plus else [])
        c = [sec('Seus campos'), card(*[fr(*x) for x in rows], add(to='novo_info', tp=tpi)),
             f('Alergias, sensibilidades, preferências, pedidos e observação já vêm prontos.', 'padding:0 4px'), sec('Antes do primeiro atendimento'), card(row('', 'Histórico de saúde', end=tg(True)), row('', 'Consentimentos', end=tg(True)), row('', 'Registro de teste de alergia', end=tg(False)))]
    else:
        rows = REGF + ([plus] if plus else [])
        c = [sec('Em uso'), card(*[fr(*x) for x in rows], add(to='novo_reg', tp=tpi))]
        if not plus: c += [sec('Desligados'), card(row('', 'Fototipo', 'Uma opção · 6 opções', to='edit_campo'))]
    return phone(ST, nav(W['personalizar'], 'left', ''), body(seg([W['aba_info'], W['aba_reg']], on, PTABS), f(W['aba_info_linha'] if on == 0 else W['aba_reg_linha'], 'text-align:center;margin-top:-6px!important'), *c, style='gap:12px'), extra)
S(8, 'pers_info', 'Aba Sobre o cliente', 'proposta', pers(0), 'A linha sob as abas diz quando você preenche e onde aparece.')
S(8, 'pers_reg', 'Aba Em cada atendimento', 'proposta', pers(1), 'O que o app pergunta a cada vez que você registra.')
S(8, 'edit_hoje', 'Novo campo', 'hoje', 'IMG:field-editor', 'O campo não diz onde vai aparecer.', st=('Como é hoje', 'novo_info'), hs=((16, 58, 46, 46, 'dismiss'),))
def onde(i, a, b): return f'<div class="nc p">{ic(i,20,1.9)}<div><b>{a}</b><span class="nt">{b}</span></div></div>'
PL_INFO = ('user', 'Sobre o cliente', 'Vale sempre. Aparece em Sobre, na ficha de cada cliente.')
PL_REG = ('cal', 'Em cada atendimento', 'Você preenche em cada dia. Aparece ao registrar e no Histórico.')
def novo(place, nome, op, vis, to, ph=False, right='Adicionar'):
    return phone(ST, sheet(nav('Novo campo', 'x', right, rtp=True, to=to), body(onde(*place), fld(nome, 'Nome', ph=ph), chips(KINDS, 1, 'Tipo de resposta'),
        opts_(*op), more(btn('Adicionar opção', 'link', 'plus', to='toggle'), novo_campo()), card(*vis))), sheet_bg=True)
V_IMP = [row('', 'Mostrar em Importante saber', 'No topo da ficha e antes de atender', end=tg(False))]
V_NEC = [row('', 'Necessário para finalizar', 'O rascunho é salvo mesmo sem ele', end=tg(False))]
S(8, 'novo_info', 'Novo campo, sobre o cliente', 'proposta', novo(PL_INFO, DUR, ['Prefere conversar', 'Prefere silêncio', 'Tanto faz'], V_IMP, 'pers_info2'), 'A mesma tela, por qualquer porta. O lugar já vem escolhido pela porta.')
S(8, 'novo_reg', 'Novo campo, em cada atendimento', 'proposta', novo(PL_REG, 'Tipo de extração', ['Manual', 'Espátula ultrassônica'], V_NEC + [row('', 'Aparece em', 'Todos os serviços', to='aparece')], 'pers_reg2'), 'O mesmo, com o lugar do dia. O app não pergunta nada.')
S(8, 'edit_campo', 'Editar um campo', 'proposta', phone(ST, sheet(nav('Editar campo', 'x', 'Salvar', rtp=True, to='pers_info'), body(onde(*PL_INFO), fld('Tipo de pele', 'Nome'), fld('Uma opção', 'Tipo de resposta', c='dis'), f('O tipo não muda depois de criado.', 'padding:0 4px;margin-top:-8px!important'),
    card(row('', 'Opções', 'Normal, Oleosa, Seca, Mista', to='op_edit')),
    card(row('', 'Em uso', 'Desligar guarda o que já foi escrito', end='<span class="tg" data-to="@desligar"></span>'), V_IMP[0]),
    btn('Excluir campo', 'des', to='exc_campo'))), sheet_bg=True), 'A mesma tela para as duas abas. "Em uso" é novo nos campos sobre o cliente.')
S(8, 'ordenar_c', 'Mudar a ordem', 'proposta', pers(0, dim() + menu([('Mover para cima', 'up', 'tp', '', 'pers_info'), ('Mover para baixo', 'down', '', '', 'pers_info'), '-', ('Desligar', 'off', '', '', 'desligar'), ('Excluir campo', 'trash', 'des', '', 'exc_campo')], 'right:34px;top:310px;width:250px'), tpi=False), 'Arraste pela alça, ou segure e use o menu. Já funciona assim.', st=('Segurar um campo', 'pers_info'))
S(8, 'desligar', 'Desligar um campo', 'nova', phone(ST, nav(W['personalizar'], 'left', ''), body(seg([W['aba_info'], W['aba_reg']], 0, PTABS), f(W['aba_info_linha'], 'text-align:center;margin-top:-6px!important'),
    sec('Seus campos'), card(fr(*CLIF[1]), add(to='novo_info')),
    sec('Desligados'), card(row('', 'Tipo de pele', 'Uma opção · 4 opções', to='edit_campo')), f('O app para de perguntar. O que já foi escrito continua na ficha.', 'padding:0 4px'),
    card(row(tile('user', 'p'), 'Ver na ficha de Marina', 'Tipo de pele: Mista', to='des_ficha'))), toast('Campo desligado', 'off', 46)), 'Hoje, nos campos sobre o cliente, só dá para excluir. Precisa do seu sim (escolha 5).')
S(8, 'op_hoje', 'Respostas salvas', 'hoje', 'IMG:saved-answers', 'A palavra "respostas" confunde com as dos clientes.', st=('Como é hoje', 'op'), hs=edges())
S(8, 'op', 'Opções salvas', 'proposta', phone(ST, nav(W['opcoes'], 'left', ''), body(m('As palavras prontas que aparecem quando você anota.'), sec(W['aba_info']), card(row(tile('user', 'p'), 'Tipo de pele', '4 opções', to='op_edit')),
    sec(W['aba_reg']), card(row(tile('cal', 'g'), 'Condição da pele', '7 opções', tp=True, to='op_edit'), row(tile('cal', 'g'), 'Produtos e ativos', '4 opções', to='op_edit'), row(tile('cal', 'g'), 'Cuidados pós', '3 opções', to='op_edit')), sec('Outras listas'), card(row(tile('box', 'r'), 'Produtos', '', to='MA-51')))), 'Os mesmos dois grupos de O que anotar.')
S(8, 'op_edit', 'Mudar uma opção', 'não muda', phone(ST, sheet(nav('Editar opção', 'x', ''), body(fld('Poros dilatados', 'Condição da pele'), ba('Poros abertos', 'Poros dilatados'), f('Usada em 14 atendimentos. Eles mantêm as palavras antigas.', 'padding:0 4px')), bot(btn('Salvar', to='op'))), sheet_bg=True), 'Trocar uma palavra não mexe no que já foi escrito.')
S(8, 'pers_info2', 'Campo novo, sobre o cliente', 'proposta', pers(0, toast('Campo adicionado', b=46), tpi=False, plus=(DUR, 'Uma opção · 3 opções')), 'Entra no fim da lista e já aparece em Sobre, na ficha de cada cliente.')
S(8, 'pers_reg2', 'Campo novo, em cada atendimento', 'proposta', pers(1, toast('Campo adicionado', b=22), tpi=False, plus=('Tipo de extração', 'Uma opção · criado por você')), 'Já aparece no próximo atendimento que você registrar.')
S(8, 'exc_campo', 'Excluir: confirmar', 'proposta', pers(0, dim() + ask('Excluir “Tipo de pele”?', 'O que já foi escrito continua na ficha. Para só pausar, desligue o campo.', [('Excluir campo', 'des', 'pers_info'), ('Desligar', '', 'desligar'), ('Cancelar', '', 'dismiss')], 'left:40px;top:300px;width:322px'), tpi=False), 'Pergunta antes, e oferece desligar, que é mais leve.')
S(8, 'des_ficha', 'Campo desligado, na ficha', 'nova', None, 'O valor antigo continua, marcado. Só não aparece mais para preencher.')
chain(8, 'mais', 'pers_info', 'novo_info', 'pers_info2', label='Mudar o que o app pergunta sobre o cliente')
chain(8, 'pers_info', 'pers_reg', 'novo_reg', 'pers_reg2', label='Mudar o que o app pergunta em cada atendimento')
chain(8, 'edit_campo', 'desligar', 'des_ficha', label='Desligar')
chain(8, 'op', 'op_edit', label='Opções salvas')
branch(8, 'mais', ('hoje', 'rec_hoje'))
branch(8, 'op', ('hoje', 'op_hoje'))
branch(8, 'pers_info', ('mudar ordem', 'ordenar_c'))
branch(8, 'novo_info', ('hoje', 'edit_hoje'))
branch(8, 'edit_campo', ('excluir', 'exc_campo'))
S(8, 'aparece', 'Em quais serviços aparece', 'proposta', phone(ST, sheet(nav('Aparece em', 'x', 'OK', to='novo_reg|replace'), body(card(row('', 'Todos os serviços', end=tg()), row('', 'Limpeza de pele profunda', end=tg()), row('', 'Hidratação facial', end=tg()), row('', 'Glow Facial', end=tg())), f('Desligue os serviços em que o campo não deve aparecer.', 'padding:0 4px'))), sheet_bg=True), 'Ligue e desligue num toque. Já existe em cada campo do atendimento.')
branch(8, 'novo_reg', ('escolher serviços', 'aparece'))
