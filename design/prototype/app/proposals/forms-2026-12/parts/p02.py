# -*- coding: utf-8 -*-
from kit import *
from p01 import *

# ---------- 2 ----------
path(2, 'p2', 'Enviar a partir da ficha do cliente', 'O cliente já está escolhido. Só falta o formulário.')
def hcard(d, s, q, to): return row(tile('cal', 'g'), d + ' · ' + W['atend'], s + '</span><span>' + q, to=to)
FILT = '<div class="chips nw"><span class="ck">Tudo</span><span class="ck on">Atendimentos</span><span class="ck">Respostas</span><span class="ck">Check-ins</span></div>'
def HIST(): return FILT.replace('ck">Tudo', 'ck on">Tudo').replace('ck on">Atend', 'ck">Atend'), card(hcard('12 de nov.', 'Limpeza de pele profunda', 'Ácido mandélico, Niacinamida · Pele mais calma', 'd_ant'), hcard('15 de out.', 'Hidratação facial', 'Ácido hialurônico · Bem hidratada', 'FC-17'), hcard('17 de set.', 'Glow Facial', 'Vitamina C · Pele com viço', 'FC-17'))
def ficha(sec_on, *c, newsline='', extra='', right='more', rtp=False):
    return phone(ST, nav('', 'left', right, rtp=rtp), body(hero(), imp(), newsline, nextstep(), secs(sec_on), *c, *(() if c else (lo(*HIST()),)), style='gap:15px'), tabs(1), extra)
S(2, 'ficha_menu', 'Ficha do cliente, menu', 'não muda', ficha(0,
    card(row(tile('cal', 'g'), '12 de nov.', 'Limpeza de pele profunda')),
    extra=dim() + menu([('Editar', 'pen', '', '', 'CL-11'), ('Novo agendamento', 'cal', '', '', 'AD-01'), ('Novo plano de tratamento', 'list', '', '', 'FC-32'), ('Enviar formulário', 'doc', 'tp', '', 'escolher_form'), '-', ('Anotar uma reação', 'alert', '', '', 'FC-26'), ('Exportar ficha', 'share', '', '', 'FC-29')], 'right:16px;top:108px;width:262px')),
  'O menu continua igual. Enviar formulário é a quarta linha.')
S(2, 'docs', 'Documentos na ficha', 'proposta', phone(ST, nav('Marina Costa', 'left', 'more'), body(topo(), secs(3),
    sec('Formulários e respostas'),
    card(row('', SKIN, 'Hoje, 09:12 · versão 2', chip('Para ver', 'a')), row('', W['saude'], '3 de mar. de 2025 · enviado pelo cliente', chip('Assinado', 'g')),
         f'<div class="row add tp">{ic("plus",18,2)}<b>Enviar formulário</b></div>'),
    sec('Consentimentos'), card(row('', 'Consentimento de foto', '3 de mar. de 2025', chip('Assinado', 'g')), lo(add('Adicionar consentimento', to='FC-36|sheet'))),
    lo(sp('FC-15', sec('Testes de alergia')), card(add('Registrar teste de alergia', to='FC-35|sheet')), sec('Fotos e exportação'),
       card(row(tile('photo', 'g'), 'Fotos', 'Só você vê cada foto até decidir compartilhar.', to='FC-08|replace'), row(tile('share'), 'Exportar ficha', 'PDF para o cliente ou outro profissional', to='FC-29')),
       line('lock', 'Só você vê estas anotações e anexos.'))), tabs(1)),
  'O segundo caminho, no mesmo lugar de hoje. Muda só o nome do formulário de saúde.')
S(2, 'escolher_form', 'Escolher o formulário', 'proposta', phone(ST, sheet(nav('Enviar formulário', 'x', ''), body(
    sec('Para'), card(row(av('MC'), 'Marina Costa', 'Trocar cliente', to='escolher')),
    sec('Formulário'),
    card(row('<span class="rad"></span>', W['saude'], 'Grátis · versão 1', end=''), row('<span class="rad on"></span>', SKIN, '5 perguntas · versão 2', end='', tp=True),
         row('<span class="rad"></span>', 'Satisfação com o atendimento', '4 perguntas · versão 1', end=''),
         f'<div class="row add">{ic("plus",18,2)}<div class="rt"><b>Criar formulário novo</b><span>Volta para cá, pronto para enviar</span></div></div>'),
    f('Rascunhos e formulários arquivados não aparecem aqui.', 'padding:0 4px'),
    line('lock', 'O cliente responde no navegador. As respostas só abrem no seu iPhone.'),
), bot(btn('Criar link'))), sheet_bg=True), 'O cliente vem preenchido e agora dá para trocar.')
S(2, 'criar_volta', 'Criar novo, sem perder o cliente', 'proposta', phone(ST, nav('Montar', 'x', lto='sair', right= 'Salvar', sub='Rascunho salvo', rtp=True), body(
    note_card('user', 'Depois de salvar, você volta', 'O envio para Marina Costa continua aberto.', 'p'),
    fld('Preparo da pele', 'Título'),
    sec('Perguntas (2)'),
    card(qrow(1, 'Usou ácido esta semana?', 'Sim ou não · necessária'), qrow(2, 'Quer me contar algo?', 'Texto livre')),
    btn('Adicionar pergunta', 'link', 'plus'),
), bot(btn('Testar', 'sec2', 'play'))), 'O aviso do topo diz para onde você volta.')
S(2, 'volta', 'De volta ao envio', 'proposta', phone(ST, sheet(nav('Enviar formulário', 'x', ''), body(
    sec('Para'), card(row(av('MC'), 'Marina Costa', 'Trocar cliente', to='escolher')),
    sec('Formulário'),
    card(row('<span class="rad on"></span>', 'Preparo da pele', '2 perguntas · versão 1', chip('Novo', 'r'), end=''), row('<span class="rad"></span>', W['saude'], 'Grátis · versão 1', end=''),
         row('<span class="rad"></span>', SKIN, '5 perguntas · versão 2', end=''),
         f'<div class="row add">{ic("plus",18,2)}<div class="rt"><b>Criar formulário novo</b><span>Volta para cá, pronto para enviar</span></div></div>'),
), bot(btn('Criar link', tp=True))), sheet_bg=True), 'Mesmo cliente, formulário novo já marcado. Isso o app já faz hoje.')
S(2, 'ja_tem', 'Já existe um link aberto', 'proposta', linkst('Link compartilhado', SKIN + ' · para Carla Souza',
    [step('', 'Link criado', '30 de nov., 10:05'), step('', 'Compartilhado pelo WhatsApp', '30 de nov., 10:06'), step('w', 'Esperando a resposta', 'Ela aparece aqui e na ficha de Carla')],
    [btn('Compartilhar de novo', 'pri', 'share'), btn('Desativar link', 'des')], extra=note_card('clock', 'Você já tem este link aberto', 'Não criamos outro. É só mandar de novo.', 'p')),
  'Hoje o app também reaproveita o link, mas não diz. Agora a linha explica.')
chain(2, 'ficha_menu', 'escolher_form', 'criado', label='Com um formulário pronto')
chain(2, 'escolher_form', 'criar_volta', 'volta', 'criado', label='Criando um novo')
branch(2, 'ficha_menu', ('ou por Documentos', 'docs'))
branch(2, 'criado', ('já existe um link', 'ja_tem'), ('sem internet', 'sem_net'), ('falta algo', 'falta'), ('precisa do Pro', 'sem_pro'))

# ---------- 3 ----------
path(3, 'p3', 'Acompanhar um link', 'Cada estado real de um link, com um título que diz só o que aconteceu de fato.')
def lrow(i, n, s, c, t, tp=False): return row(av(i), n, s, chip(t, c), tp=tp)
S(3, 'links', 'Links do formulário', 'nova', phone(ST, nav('Links', 'left', '', sub=SKIN), body(
    sec('Esperando resposta (2)'),
    card(lrow('CS', 'Carla Souza', 'Vale até 30 de dez.', 'p', 'Compartilhado', tp=True), lrow('DM', 'Duda Melo', 'Vale até 31 de dez.', 'p', 'Copiado')),
    sec('Encerrados'),
    card(lrow('MC', 'Marina Costa', 'Hoje, 09:12', 'g', 'Respondido'), lrow('BL', 'Bia Lima', 'Ontem, 18:40', 'g', 'Respondido'),
         lrow('EP', 'Eva Prado', '10 de nov.', '', 'Expirado')),
), tabs(4)), 'Hoje só dá para ver um link entrando na ficha de cada cliente.')
S(3, 'l_comp', 'Compartilhado', 'proposta', linkst('Link compartilhado', SKIN + ' · para Carla Souza',
    [step('', 'Link criado', '30 de nov., 10:05'), step('', 'Compartilhado pelo WhatsApp', '30 de nov., 10:06'), step('w', 'Esperando a resposta', 'Ela aparece aqui e na ficha de Carla')],
    [btn('Compartilhar de novo', 'pri', 'share'), btn('Desativar link', 'des', tp=True)]), 'Só quando você usou o botão de compartilhar.')
S(3, 'l_cop', 'Copiado', 'proposta', linkst('Link copiado', SKIN + ' · para Duda Melo',
    [step('', 'Link criado', 'Ontem, 11:20'), step('', 'Link copiado', 'Cole na conversa para chegar ao cliente'), step('w', 'Esperando a resposta', 'Ela aparece aqui e na ficha de Duda')],
    [btn('Compartilhar link', 'pri', 'share'), btn('Desativar link', 'des')]), 'Hoje o título diz "Link compartilhado" mesmo quando você só copiou.')
S(3, 'l_resp', 'Respondido', 'proposta', linkst('Respondido', SKIN + ' · Marina Costa',
    [step('', 'Link criado', '1 de dez., 09:30'), step('', 'Compartilhado pelo WhatsApp', '1 de dez., 09:31'), step('', 'Resposta recebida', 'Hoje, 09:12')],
    [btn('Ver resposta', 'pri', tp=True), btn('Enviar outro formulário', 'sec2')], foot='', addr=False), 'Ganha o botão "Ver resposta". Hoje é preciso procurar na ficha do cliente.')
S(3, 'l_exp', 'Expirado', 'não muda', linkst('Link expirado', SKIN + ' · Eva Prado',
    [step('', 'Link criado', '11 de out., 15:02'), step('', 'Compartilhado pelo WhatsApp', '11 de out., 15:03'), step('n', 'Link expirado', '10 de nov. · sem resposta')],
    [btn('Enviar outro formulário')], foot='', addr=False), 'Todo link vale 30 dias.')
S(3, 'l_des', 'Desativar: confirmar', 'não muda', linkst('Link compartilhado', SKIN + ' · para Carla Souza',
    [step('', 'Link criado', '30 de nov., 10:05'), step('', 'Compartilhado pelo WhatsApp', '30 de nov., 10:06'), step('w', 'Esperando a resposta', 'Quando chegar, vai para a ficha do cliente')],
    [btn('Compartilhar de novo', 'pri', 'share'), btn('Desativar link', 'des')]).replace('</div><!--end-->', '')[:-6] + dim() + ask('Desativar este link?', 'Carla não vai mais conseguir responder por ele.', [('Desativar link', 'des tp'), ('Manter link', '')], 'left:60px;bottom:96px;width:282px') + '</div>',
  'A pergunta já existe e fica como está.')
S(3, 'l_off', 'Desativando sem internet', 'nova', linkst('Desativando o link', SKIN + ' · para Carla Souza',
    [step('', 'Você pediu para desativar', 'Hoje, 09:21'), step('w', 'Esperando a conexão', 'Se Carla responder antes, a resposta chega normalmente')],
    [btn('Enviar outro formulário', 'sec2')], addr=False, foot='', extra=note_card('wifi', 'Sem internet agora', 'O link ainda abre. Ele para assim que o iPhone se conectar.', 'a')),
  'Hoje o app diz "Link desativado" na hora, mas o link ainda abre.', st=('Sem internet', 'l_des'))
S(3, 'l_fim', 'Desativado', 'nova', linkst('Link desativado', SKIN + ' · Carla Souza',
    [step('', 'Link criado', '30 de nov., 10:05'), step('', 'Compartilhado pelo WhatsApp', '30 de nov., 10:06'), step('n', 'Desativado', 'Hoje, 09:28 · o link não abre mais', 'x')],
    [btn('Enviar outro formulário')], addr=False, foot=''), 'Fica na lista como encerrado. Hoje o link some sem deixar rastro.')
S(3, 'l_corrida', 'Respondeu antes de parar', 'nova', linkst('Resposta recebida', SKIN + ' · Carla Souza',
    [step('', 'Você pediu para desativar', 'Hoje, 09:21'), step('', 'Resposta recebida', 'Hoje, 09:24'), step('n', 'Link encerrado', 'Hoje, 09:28', 'x')],
    [btn('Ver resposta', 'pri', tp=True)], addr=False, foot='', extra=note_card('chat', 'A resposta chegou antes', 'Está guardada na ficha, como as outras.', 'p')),
  'Hoje essa resposta se perde em silêncio. Aqui ela entra "Para ver".', st=('Respondeu antes', 'l_off'))
chain(3, 'pagina', 'links', 'l_comp', 'l_resp', 'resposta', label='Até a resposta')
chain(3, 'l_des', 'l_off', 'l_fim', label='Desativar')
branch(3, 'links', ('só copiei', 'l_cop'), ('passou de 30 dias', 'l_exp'))
branch(3, 'l_comp', ('desativar', 'l_des'))
branch(3, 'l_off', ('respondeu antes', 'l_corrida'))

# ---------- 4 ----------
path(4, 'p4', 'O cliente responde no navegador', 'Estas telas já funcionam e ficam como estão. Estão aqui só para o caminho ficar inteiro.')
SEL = f'<p class="wl">{ic("lock",16,2)}<span>Suas respostas são seladas neste aparelho antes de sair. Só Luana consegue lê-las.</span></p>'
S(4, 'w_intro', 'Abrir o link', 'não muda', web(wpro(), f'<h3>{SKIN}</h3><p class="wm">Leva uns 2 minutos. Suas respostas ajudam a preparar o próximo atendimento.</p><p class="wf">5 perguntas · cerca de 2 minutos</p>', SEL, '<p class="wf">Este link foi feito só para você.</p>', bar='bellohub.app/f/8kQ2…', foot=btn('Começar', tp=True)), 'Sem conta, sem senha. O cliente não vê pontos.', st=('O cliente abre o link', 'criado'))
def wq(n, q, opts, req='necessária', warn=''):
    return web(f'<div class="prog">{"".join("<i class=%s></i>" % ("on" if k < n else "of") for k in range(5))}</div><p class="wf">Pergunta {n} de 5 · {req}</p><h3>{q}</h3>', *opts, warn, bar='bellohub.app/f/8kQ2…', foot=btn('Continuar', tp=not warn) + btn('Voltar', 'link'))
S(4, 'w_q', 'Uma pergunta por vez', 'não muda', wq(2, Q2, [chk('Testa', True), chk('Bochechas', True), chk('Ao redor da boca'), chk('Em nenhum lugar')], 'opcional'), 'Um passo, uma pergunta.')
S(4, 'w_falta', 'Faltou responder', 'não muda', wq(3, Q3, [opt('Não'), opt('Um pouco'), opt('Sim, bastante')], warn=line('alert', 'Responda a esta pergunta para continuar.', 'c')), 'Só as necessárias travam.', st=('Pulou uma necessária', 'w_q'))
def wrev(x='', b='Enviar respostas'):
    return web('<h3>Confira suas respostas</h3>', card(*[qa(q, a, '<i class="al">Alterar</i>') for q, a in [('Como sua pele tem ficado…', 'Repuxa um pouco'), ('Onde você sente a pele…', 'Testa, Bochechas'), ('Algum produto ardeu…', 'Um pouco'), ('Com que frequência…', 'Quase nunca'), ('Começou a usar algum…', 'Sem resposta')]]), x or SEL, bar='bellohub.app/f/8kQ2…', foot=btn(b, tp=not x) + btn('Voltar', 'link'))
S(4, 'w_rev', 'Conferir', 'não muda', wrev(), 'Cada resposta tem "Alterar".')
S(4, 'w_fim', 'Enviado', 'não muda', web(wpro(), f'<div class="ok"><span class="okc">{ic("check",34,2.6)}</span></div><h3>Respostas enviadas</h3><p class="wm">Suas respostas foram seladas e enviadas. Só Luana consegue lê-las.</p><p class="wf">Você já pode fechar esta página.</p>', bar='bellohub.app/f/8kQ2…'), 'A resposta segue selada até o seu iPhone.')
S(4, 'w_net', 'Sem internet ao enviar', 'não muda', wrev(f'<div class="nc c">{ic("wifi",20,1.9)}<div><b>Sem conexão. Confira sua internet e tente de novo.</b><span class="nt">Não conseguimos enviar. Suas respostas continuam aqui: tente de novo.</span></div></div>'), 'As respostas ficam na página.', st=('Sem internet', 'w_rev'))
S(4, 'w_ja', 'Já respondeu', 'não muda', web(wpro(), '<h3>Você já respondeu</h3><p class="wm">Luana já recebeu suas respostas a este formulário. Não há mais nada a fazer.</p><p class="wf">Você já pode fechar esta página.</p>', bar='bellohub.app/f/8kQ2…'), 'Um link aceita uma resposta.', st=('Já respondeu', 'w_intro'))
S(4, 'w_exp', 'Link expirado', 'não muda', web('<div class="wc"><h3>Este link expirou.</h3><p class="wm">Links de formulário valem por 30 dias. Peça um novo a quem enviou.</p></div>', bar='bellohub.app/f/8kQ2…'), 'A página não mostra nome de ninguém.', st=('Expirou', 'w_intro'))
S(4, 'w_des', 'Link desativado', 'não muda', web('<div class="wc"><h3>Este link não funciona mais.</h3><p class="wm">Ele pode ter sido desativado. Peça um novo link a quem enviou.</p></div>', bar='bellohub.app/f/8kQ2…'), 'O que se vê depois de desativar.', st=('Foi desativado', 'w_intro'))
chain(4, 'w_intro', 'w_q', 'w_rev', 'w_fim')
branch(4, 'w_intro', ('expirou', 'w_exp'), ('foi desativado', 'w_des'), ('já respondeu', 'w_ja'))
branch(4, 'w_q', ('pulou uma necessária', 'w_falta'))
branch(4, 'w_rev', ('sem internet', 'w_net'))

ANY.update({'more': 'ficha_menu'})
wire('docs', {SKIN: 'resposta', 'Formulário de saúde': 'FC-34', 'Enviar formulário': 'escolher_form', 'Consentimento': 'FC-37'})
wire('escolher_form', {'Formulário de saúde': 'one', SKIN: 'one', 'Satisfação': 'one', 'Criar formulário novo': 'criar_volta', 'Criar link': 'criado'})
wire('criar_volta', {'Salvar': 'volta', '1': 'pergunta', '2': 'pergunta'})
wire('volta', {'Preparo': 'one', 'Formulário de saúde': 'one', SKIN: 'one', 'Criar formulário novo': 'criar_volta', 'Criar link': 'criado'})
wire('links', {'CS': 'l_comp', 'DM': 'l_cop', 'MC': 'l_resp', 'BL': 'l_resp', 'EP': 'l_exp'})
wire('l_comp', {'Desativar link': 'l_des'})
wire('l_cop', {'Compartilhar link': 'SY-01|sheet', 'Copiar': 'SY-22|menu'})
wire('l_des', {'Desativar link': 'l_fim', 'Manter link': 'dismiss'})
wire('l_off', {'Enviar outro': 'escolher_form'})
wire('w_intro', {'Começar': 'w_q'})
wire('w_q', {'Continuar': 'w_rev', 'Voltar': 'back'})
wire('w_falta', {'Continuar': 'w_rev', 'Voltar': 'back'})
wire('w_rev', {'Alterar': 'w_q', 'Enviar respostas': 'w_fim', 'Voltar': 'back'})
wire('w_net', {'Alterar': 'w_q', 'Enviar respostas': 'w_fim', 'Voltar': 'back'})
