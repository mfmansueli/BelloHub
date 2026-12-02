# -*- coding: utf-8 -*-
from kit import *
from p02 import *

# ---------- 5 ----------
path(5, 'p5', 'A resposta chega', 'Do aviso na tela bloqueada até a resposta aberta, por qualquer porta.')
S(5, 'lock', 'Tela bloqueada', 'não muda', f'<div class="phn lockb"><div class="ltime"><span>Quarta-feira, 2 de dezembro</span><b>09:12</b></div><div class="push tp" data-to="@toque"><i class="appi">b</i><div><span><b>Bello Hub</b><em>agora</em></span><p>Um cliente enviou algo novo</p></div></div></div>',
  'O texto continua genérico: sem nome, sem serviço, sem hora marcada.', st=('Aviso no iPhone', 'clientes'))
S(5, 'toque', 'Ficha: uma novidade', 'proposta', ficha(0, newsline=news('Nova resposta · hoje, 09:12', tp=True)),
  'O toque no aviso abre aqui. "Ver" abre a resposta. Hoje o toque abre Alertas, onde ela não está.')
S(5, 'clientes', 'Clientes', 'proposta', phone(ST, nav('Clientes', None, 'plus'), body(
    search('Buscar clientes', 'CL-03'),
    '<div class="chips nw"><span class="ck on" data-toggle="">Para ver 2</span><span class="ck" data-to="@clientes_todos" data-how="replace">Todos</span><span class="ck">Primeira visita</span><span class="ck">Para retorno</span></div>',
    card(row(av('MC'), 'Marina Costa', '12 de nov. · Limpeza de pele profunda', chip('Nova resposta', 'a'), tp=True, to='toque'), row(av('BL'), 'Bia Lima', '24 de nov. · Glow Facial', chip('Nova resposta', 'a'), to='cmp_0')),
    f('Respostas, formulários de saúde e check-ins que você ainda não abriu.', 'padding:0 4px')), tabs(1)),
  'O filtro hoje diz "Para revisar". Passa a dizer "Para ver", como no resto.')
TODOS = lambda: card(row(av('BL'), 'Bia Lima', '24 de nov. · Glow Facial', chip('Nova resposta', 'a'), to='cmp_0'), row(av('CS'), 'Carla Souza', '18 de nov. · Limpeza de pele profunda', to='CL-33'), row(av('DM'), 'Duda Melo', '12 de nov. · Hidratação facial', to='CL-34'),
    row(av('EP'), 'Eva Prado', '10 de out. · Glow Facial', to='CL-32'), row(av('GN'), 'Gabi Nunes', '4 de nov. · Limpeza de pele profunda', to='CL-33'), row(av('JM'), 'Júlia Mendes', 'Hoje, 17:30 · Glow Facial', to='CL-09'),
    row(av('MC'), 'Marina Costa', 'Hoje, 16:00 · Limpeza de pele profunda', chip('Nova resposta', 'a'), to='f_topo'), row(av('RA'), 'Renata Alves', 'Hoje, 18:30 · Limpeza de pele profunda', chip('Primeira visita', 'p'), to='f_vazia'))
S(5, 'varias', 'Ficha: várias novidades', 'proposta', phone(ST, nav('Marina Costa', 'left', 'more'), body(
    news('2 novidades · resposta e check-in'), secs(0),
    '<div class="chips nw"><span class="ck on">Tudo</span><span class="ck">Atendimentos</span><span class="ck">Respostas</span><span class="ck">Check-ins</span></div>',
    sec('Para ver'),
    card(row(tile('doc'), 'Resposta · hoje', SKIN + ' · versão 2', chip('Para ver', 'a'), tp=True), row(tile('chat', 'g'), 'Check-in · ontem', 'Pele: "Tudo normal"', chip('Para ver', 'a'))),
    sec('Antes'),
    card(row(tile('cal', 'g'), '12 de nov. · Atendimento', 'Limpeza de pele profunda', to='d_ant'), row(tile('doc', 'n'), 'Resposta · 14 de out.', SKIN + ' · versão 2', chip('Revisada'), to='revisada'))), tabs(1)),
  'Várias: abre o Histórico, com as novas no topo.')

def pagina(dark=False, tpw='resp', body_top='', rows=None):
    return phone(ST, nav('Formulário', 'left', 'more'), body(
        h(SKIN, '5 perguntas · soma pontos · versão 2'),
        body_top,
        btn('Enviar para um cliente'),
        sec('Para ver (2)', 'Todas (6)', 'respostas'),
        card(row(av('MC'), 'Marina Costa', 'Hoje, 09:12', chip('Para ver', 'a'), tp=tpw == 'resp'), row(av('BL'), 'Bia Lima', 'Ontem, 18:40', chip('Para ver', 'a'))),
        card(row(tile('clock'), 'Links', '2 esperando resposta', tp=tpw == 'links')),
        card(row(tile('play', 'g'), 'Testar', 'Responda como o cliente'), row(tile('pen'), 'Editar', 'Perguntas e pontos')),
    ), tabs(4), dark=dark)
S(5, 'pagina', 'Página do formulário', 'nova', pagina(), 'Enviar, ver, testar e editar num lugar só. No menu: duplicar e arquivar.')
S(5, 'respostas', 'Respostas do formulário', 'nova', phone(ST, nav('Respostas', 'left', '', sub=SKIN), body(
    '<div class="chips"><span class="ck">Para ver (2)</span><span class="ck on">Todas (6)</span></div>',
    card(row(av('MC'), 'Marina Costa', 'Hoje, 09:12 · 6 de 10 pontos', chip('Para ver', 'a'), tp=True), row(av('BL'), 'Bia Lima', 'Ontem, 18:40 · 3 de 10 pontos', chip('Para ver', 'a')),
         row(av('CS'), 'Carla Souza', '18 de nov. · 4 de 10 pontos', chip('Revisada')),
         row(av('DM'), 'Duda Melo', '12 de nov. · 5 de 10 pontos', chip('Revisada')), row(av('GN'), 'Gabi Nunes', '4 de nov. · 4 de 10 pontos', chip('Revisada')), row(av('MC'), 'Marina Costa', '14 de out. · 3 de 10 pontos', chip('Revisada'))),
), tabs(4)), 'Abrir a lista não marca nada como visto. É a mesma resposta da ficha do cliente.')
S(5, 'alertas', 'Alertas', 'não muda', phone(ST, nav('Alertas', None, ''), body(
    sec('Aguardando sua resposta'), card(row(av('FT'), 'Pedido de agendamento', 'Sex., 4 de dez., 15:00')),
    sec('Dos seus clientes'), card(row(tile('chat', 'g'), 'Check-in depois do atendimento', 'Pele: "Tudo normal"')),), tabs(3)),
  'Respostas de formulário não aparecem aqui, e continua assim. Elas ficam em Clientes, na ficha e no formulário.')
S(5, 'conta_falha', 'Não deu para contar', 'nova', phone(ST, nav(W['forms'], 'left', 'plus'), body(
    m('Você monta uma vez. O cliente responde pelo link.'),
    note_card('alert', 'Não deu para contar as respostas', 'Elas continuam guardadas.', 'a', 'Tentar de novo'),
    sec('Seus formulários'),
    card(row(tile('doc'), SKIN, '5 perguntas'), row(tile('doc'), 'Satisfação com o atendimento', '4 perguntas'), row(tile('pen', 'n'), 'Rotina de cuidados em casa', 'Parou na pergunta 3', chip('Rascunho'))),
    sec('Antes do primeiro atendimento'),
    card(row(tile('shield', 'g'), W['saude'], 'Grátis · versão 1')),
), tabs(4)), 'Hoje a falha é escondida e pode parecer que há zero respostas.', st=('Não deu para contar', 'lista'))
S(5, 'nao_abriu', 'Resposta que não abriu', 'proposta', phone(ST, nav('Alertas', None, ''), body(
    sec('Dos seus clientes'),
    note_card('alert', 'Não foi possível abrir uma resposta', 'Peça ao cliente para responder de novo. Você pode criar outro link.', 'a', 'Descartar aviso')), tabs(3)),
  'Hoje o app fala em formulário de saúde, mesmo quando era outro, e manda usar o link de agendamento.', st=('Resposta que não abriu', 'alertas'))
S(5, 'clientes_todos', 'Clientes, todos', 'proposta', phone(ST, nav('Clientes', None, 'plus'), body(
    search('Buscar clientes', 'CL-03'),
    '<div class="chips nw"><span class="ck" data-to="@clientes" data-how="replace">Para ver 2</span><span class="ck on" data-toggle="">Todos</span><span class="ck">Primeira visita</span><span class="ck">Para retorno</span></div>',
    f('8 clientes', 'padding:0 4px'), TODOS()), tabs(1)), 'A lista toda. Quem mandou algo novo tem a mesma etiqueta.', st=('Todos', 'clientes'))
chain(5, 'lock', 'toque', 'resposta', label='Pelo aviso')
chain(5, 'clientes', 'varias', 'resposta', label='Pelos clientes')
chain(5, 'mais', 'lista', 'pagina', 'respostas', 'resposta', label='Pelo formulário')
branch(5, 'lock', ('Alertas não mostra', 'alertas'), ('não deu para abrir', 'nao_abriu'))
branch(5, 'lista', ('não deu para contar', 'conta_falha'))
branch(5, 'clientes', ('todos', 'clientes_todos'))

# ---------- 6 ----------
path(6, 'p6', 'Revisar uma resposta', 'Ler, entender os pontos, comparar, anotar e concluir.')
def rhead(tag='Para ver'):
    ch = chip(tag, 'a') if tag == 'Para ver' else chip(tag, 'g', 'check')
    return f'<div><p class="m mz">Marina Costa · respondido hoje, 09:12</p><h3 style="font-size:25px;margin-top:4px">{SKIN}</h3><div class="rc" style="margin-top:9px">{ch}{chip("Versão 2")}</div></div>'
RES = '<div class="card res"><span class="f">Resultado pelas suas regras</span><b class="big">Pontuação média</b><span class="m">6 de 10 pontos</span><div class="bar"><i style="width:60%"></i></div><span class="f">Seu texto: conversar no próximo atendimento.</span></div>'
def RESTOQ(): return sp('FO-20', qa('3. ' + Q3, 'Um pouco')), qa('4. ' + Q4, 'Quase nunca'), qa('5. ' + Q5 + ' (opcional)', 'Sem resposta')
def NOTA(campo): return sec('Sua anotação'), campo, card(row(tile('user', 'n'), W['sempre'], 'Guarda uma resposta em Sobre Marina. Opcional.', to='campo')), line('lock', 'Só você vê.')
def LIDA(tag='Para ver'):   # what is above the note in the same answer
    return lo(rhead(tag), RES, card(row('', 'De onde vêm os pontos', '4 respostas contaram'), row('', 'Comparar com a anterior', '3 para 6 pontos')), sec('Perguntas e respostas'), card(qa('1. ' + Q1, 'Repuxa um pouco'), qa('2. ' + Q2 + ' (opcional)', 'Testa, Bochechas'), *RESTOQ()))
def resposta(dark=False, tag='Para ver'):
    return phone(ST, nav('Resposta', 'left', ''), body(rhead(tag), RES,
        card(row('', 'De onde vêm os pontos', '4 respostas contaram', tp=True), row('', 'Comparar com a anterior', '3 para 6 pontos')),
        sec('Perguntas e respostas'),
        card(qa('1. ' + Q1, 'Repuxa um pouco'), qa('2. ' + Q2 + ' (opcional)', 'Testa, Bochechas'), lo(*RESTOQ())),
        lo(*NOTA('<div class="fld ph" style="min-height:84px">Sua anotação</div>'))),
        bot(btn('Concluir revisão', 'pri')), dark=dark)
S(6, 'resposta', 'A resposta', 'proposta', resposta(), 'Resultado, detalhes e respostas, nessa ordem. A mesma cor para qualquer pontuação.')
S(6, 'pontos', 'De onde vêm os pontos', 'proposta', phone(ST, sheet(nav('Pontos', 'x', ''), body(
    RES, card(qa(Q1, 'Repuxa um pouco', '<i class="pl">+1</i>'), qa(Q2, 'Testa, Bochechas', '<i class="pl">+2</i>'), qa('Algum produto ardeu ou deixou a pele vermelha…', 'Um pouco', '<i class="pl">+1</i>'), qa(Q4, 'Quase nunca', '<i class="pl">+2</i>')),
    f('Suas faixas: baixa 0 a 3 · média 4 a 7 · alta 8 ou mais', 'padding:0 4px'), line('lock', 'Faixas que você criou, não diagnóstico. Só você vê.'))), sheet_bg=True), 'A conta inteira: 1 + 2 + 1 + 2 = 6.')
def cmp_(*c): return phone(ST, sheet(nav('Comparar', 'x', ''), body(*c)), sheet_bg=True)
def cr(q, a, b=None):
    return f'<div class="qa"><div><span>{q}</span>' + (f'<b>{a} {ic("arrow",15,2.2)} {b}</b>' if b else f'<b>Igual: {a}</b>') + '</div></div>'
S(6, 'cmp', 'Comparação completa', 'proposta', cmp_(m('Hoje e 14 de out. · as duas na versão 2'), ba('3 pontos<br>Pontuação baixa', '6 pontos<br>Pontuação média', '14 de out.', 'Hoje', 'neu'),
    sec('O que mudou (3)'), card(cr('Como sua pele tem ficado…', 'Confortável', 'Repuxa um pouco'), cr('Onde você sente a pele…', 'Bochechas', 'Testa, Bochechas'), cr('Com que frequência…', 'Algumas vezes', 'Quase nunca')),
    sec('Igual (2)'), card(cr('Algum produto ardeu…', 'Um pouco'), cr('Começou a usar algum…', 'Sem resposta'))), 'As mudanças primeiro. Antes 3 pontos, agora 6.')
S(6, 'cmp_p', 'Comparação parcial', 'proposta', cmp_(note_card('note', 'Só 3 de 5 perguntas', 'A anterior foi na versão 1. O resto não dá para comparar.', 'p'), ba('2 pontos', '4 pontos', '14 de out.', 'Hoje', 'neu'),
    sec('Perguntas das duas versões'), card(cr('Como sua pele tem ficado…', 'Confortável', 'Repuxa um pouco'), cr('Onde você sente a pele…', 'Bochechas', 'Testa, Bochechas'), cr('Algum produto ardeu…', 'Um pouco')),
    f('Com as perguntas novas da versão 2, o total de hoje é 6.', 'padding:0 4px')), 'Quando a versão mudou. Compara só o que existe nas duas.', st=('Versão diferente', 'cmp'))
S(6, 'cmp_0', 'Sem comparação', 'nova', phone(ST, nav('Resposta', 'left', ''), body(rhead().replace('Marina Costa · respondido hoje, 09:12', 'Bia Lima · respondido ontem, 18:40'), RES.replace('média', 'baixa').replace('6 de 10', '3 de 10').replace('60%', '30%').replace('conversar no próximo atendimento', 'manter a rotina'),
    card(row('', 'De onde vêm os pontos', '3 respostas contaram'), row('', 'Comparar com a anterior', 'Esta é a primeira resposta de Bia. A próxima já compara.', end='')),
    sec('Perguntas e respostas'), card(qa('1. ' + Q1, 'Repuxa um pouco'), lo(qa('2. ' + Q2 + ' (opcional)', 'Bochechas'), qa('3. ' + Q3, 'Não'), qa('4. ' + Q4, 'Algumas vezes'), qa('5. ' + Q5 + ' (opcional)', 'Sem resposta'))),
    lo(*NOTA('<div class="fld ph" style="min-height:84px">Sua anotação</div>')).replace('Sobre Marina', 'Sobre Bia')), bot(btn('Concluir revisão'))), 'Hoje essa parte some sem explicar.')
S(6, 'anotar', 'Sua anotação e concluir', 'proposta', phone(ST, nav('Resposta', 'left', ''), body(LIDA(),
    sec('Sua anotação'), '<div class="fld" style="min-height:84px">Bochechas mais secas que em outubro. Reforçar o protetor.</div>',
    card(row(tile('user', 'n'), W['sempre'], 'Guarda uma resposta em Sobre Marina. Opcional.', to='campo')),
    line('lock', 'Só você vê.')), bot(btn('Concluir revisão', tp=True))), 'Concluir marca como revisada. Nada é enviado ao cliente.')
S(6, 'revisada', 'Revisada', 'proposta', phone(ST, nav('Resposta', 'left', ''), body(rhead('Revisada'), RES, sec('Sua anotação'), '<div class="fld">Bochechas mais secas que em outubro. Reforçar o protetor.</div>',
    card(row(tile('user', 'n'), W['sempre'], 'Guarda uma resposta em Sobre Marina. Opcional.', to='campo'))), bot(more(btn('Salvar anotação', 'sec2', to='toggle'), line('check', 'Anotação salva.', 'g'))), toast('Revisão concluída', b=112)), 'Os "2 para ver" viram "1 para ver" em todos os lugares.')
S(6, 'rev_falha', 'Não deu para salvar', 'não muda', phone(ST, nav('Resposta', 'left', ''), body(rhead(), sec('Sua anotação'), '<div class="fld" style="min-height:84px">Bochechas mais secas que em outubro. Reforçar o protetor.</div>'), bot(btn('Concluir revisão')),
    alertbox('Não foi possível salvar', 'O que você escreveu continua aqui. Tente de novo.', [('OK', '')])), 'O texto fica na tela.', st=('Não salvou', 'anotar'))
chain(6, 'resposta', 'pontos', 'cmp', 'anotar', 'revisada')
branch(6, 'cmp', ('versão diferente', 'cmp_p'), ('primeira resposta', 'cmp_0'))
branch(6, 'anotar', ('lembrar sempre', 'campo'), ('falhou', 'rev_falha'))

wire('toque', {'Nova resposta': 'resposta'})
wire('varias', {'2 novidades': 'resposta', 'Resposta · hoje': 'resposta', 'Check-in': 'AL-18', 'Tudo': 'one'})
for k in ('pagina', 'd_pag', 'c_v3', 'pro_pag'): wire(k, {'more': 'c_menu', 'Enviar para um cliente': 'escolher', 'MC': 'resposta', 'BL': 'cmp_0', 'Links': 'links', 'Testar': 'teste_q', 'Editar': 'c_edit'})
wire('respostas', {'MCMarina CostaHoje': 'resposta', 'BL': 'cmp_0', 'MC': 'revisada', 'CS': 'revisada', 'DM': 'revisada', 'GN': 'revisada', 'Para ver': 'one', 'Todas': 'one'})
wire('alertas', {'FT': 'AL-05', 'Check-in': 'AL-18'})
wire('conta_falha', {'Tentar de novo': 'lista'})
wire('nao_abriu', {'Descartar aviso': 'alertas'})
for k in ('resposta', 'd_resp'): wire(k, {'De onde vêm': 'pontos', 'Comparar': 'cmp', 'Concluir revisão': 'anotar', 'OK': 'dismiss'})
wire('cmp_0', {'De onde vêm': 'pontos', 'Concluir revisão': 'anotar'})
wire('anotar', {'Concluir revisão': 'revisada', 'De onde vêm': 'pontos', 'Comparar': 'cmp'})
wire('revisada', {'Salvar anotação': 'toggle'})
wire('rev_falha', {'OK': 'anotar', 'Concluir revisão': 'anotar'})
for k in ('clientes', 'clientes_todos'): wire(k, {'plus': 'CL-07'})
