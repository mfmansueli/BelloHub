# -*- coding: utf-8 -*-
from kit import *
from p09 import *

# ---------- 11 ----------
path(11, 'p11', 'Cuidar dos formulários', 'Duplicar, mudar, guardar em arquivo e trazer de volta. Hoje nada disso existe, só editar.')
S(11, 'c_menu', 'Menu do formulário', 'nova', pagina(tpw='').replace('<div class="tabs">', '<div class="tabs">')[:-6] + dim() + menu([('Testar', 'play', '', '', 'teste_q'), ('Editar', 'pen', 'tp', '', 'c_edit'), ('Duplicar', 'copy', '', '', 'c_dup'), '-', ('Arquivar', 'box', '', '', 'c_arq')], 'right:16px;top:108px;width:230px') + '</div>', 'Também aparece ao segurar o formulário na lista.')
S(11, 'c_dup', 'Duplicar', 'nova', phone(ST, nav('Montar', 'x', lto='sair', right= 'Salvar', sub='Cópia, ainda rascunho'), body(fld('Acompanhamento da pele 2', 'Título'), note_card('copy', 'É uma cópia', 'Sem respostas e sem links. O original não muda.', 'p'), sec('Perguntas (5)', 'Ordenar'),
    card(qrow(1, 'Como sua pele tem ficado…', 'Uma opção · necessária · com pontos'), qrow(2, 'Onde você sente a pele…', 'Várias opções · com pontos'), qrow(3, 'Algum produto ardeu…', 'Uma opção · necessária · com pontos'), qrow(4, 'Com que frequência…', 'Uma opção · necessária · com pontos'), qrow(5, 'Começou a usar algum…', 'Texto livre'))), bot(btn('Testar', 'sec2', 'play'))), 'Abre direto em Montar.')
S(11, 'c_edit', 'Editar um já usado', 'proposta', phone(ST, nav('Montar', 'x', lto='sair', right= 'Salvar', sub='Rascunho salvo', rtp=True), body(note_card('note', 'Ao salvar, vira a versão 3', 'As 6 respostas recebidas não mudam. Os 2 links abertos continuam na versão 2.', 'p'), fld(SKIN, 'Título'), sec('Perguntas (6)', 'Ordenar'),
    card(qrow(1, 'Como sua pele tem ficado…', 'Uma opção · necessária · com pontos'), qrow(2, 'Onde você sente a pele…', 'Várias opções · com pontos'), qrow(3, 'Algum produto ardeu…', 'Uma opção · necessária · com pontos'), qrow(4, 'Com que frequência…', 'Uma opção · necessária · com pontos'), qrow(5, 'Começou a usar algum…', 'Texto livre'), qrow(6, 'Quer me contar algo?', 'Texto livre'))), bot(btn('Testar', 'sec2', 'play'))), 'Hoje este aviso fica no fim da tela.')
S(11, 'c_v3', 'Salvo como versão nova', 'proposta', phone(ST, nav('Formulário', 'left', 'more'), body(h(SKIN, '6 perguntas · soma pontos · versão 3'), btn('Enviar para um cliente'), sec('Para ver (2)', 'Todas (6)'), card(row(av('MC'), 'Marina Costa', 'Hoje, 09:12 · versão 2', chip('Para ver', 'a')), row(av('BL'), 'Bia Lima', 'Ontem, 18:40 · versão 2', chip('Para ver', 'a')))), tabs(4), toast('Salvo como versão 3')), 'Cada resposta diz em que versão foi dada.')
S(11, 'c_arq', 'Arquivar: confirmar', 'nova', pagina(tpw='')[:-6] + dim() + ask('Arquivar este formulário?', 'As respostas ficam. Os 2 links abertos continuam valendo até expirar.', [('Arquivar', 'tp', 'lista'), ('Cancelar', '', 'dismiss')], 'left:40px;top:128px;width:322px') + '</div>', 'Arquivar não apaga nada.')
S(11, 'c_lista', 'Arquivados', 'nova', phone(ST, nav('Arquivados', 'left', ''), body(m('Não aparecem para enviar. As respostas continuam aqui.'), card(row(tile('box', 'n'), SKIN, '5 perguntas · 6 respostas', end=chip('Restaurar', 'r'), tp=True), row(tile('box', 'n'), 'Hábitos das unhas', '4 perguntas · 3 respostas', end=chip('Restaurar', 'r')))), tabs(4)), '"Restaurar" traz o formulário de volta para a lista.')
S(11, 'c_rest', 'Restaurado', 'nova', lista(rtp=False, extra=toast('Formulário restaurado')), 'Volta para a lista como estava.')
chain(11, 'pagina', 'c_menu', 'c_edit', 'c_v3', label='Editar')
chain(11, 'c_menu', 'c_dup', label='Duplicar')
chain(11, 'c_menu', 'c_arq', 'lista', 'c_lista', 'c_rest', label='Arquivar e trazer de volta')

# ---------- 12 ----------
path(12, 'p12', 'Plano', 'Uma tela de Pro só. Hoje são duas, e no envio aparece a mensagem errada.')
def pro(t='Crie e envie seus formulários'):
    return phone(ST, sheet(nav('Bello Hub Pro', 'x', ''), body(h(t, 'O que você já tem continua disponível. O formulário de saúde é grátis.'),
        '<div class="stack">' + ''.join(line('check', x) for x in ['Seus formulários, com pontos e modelos', 'Clientes e agendamentos ilimitados', 'Fichas com histórico e fotos', 'Página de agendamento e QR code']) + '</div>',
        '<div class="plan on"><div><b>Anual</b><span>Preço da App Store</span></div><i></i></div><div class="plan"><div><b>Mensal</b><span>Preço da App Store</span></div><i></i></div>',
        f(f'<span class="lk"{D("MA-58")}>Restaurar compras</span> · <span class="lk"{D("WB-46")}>Termos</span> · <span class="lk"{D("WB-45")}>Privacidade</span>', 'text-align:center')), bot(btn('Continuar com Anual', tp=True), btn('Agora não', 'link'))), sheet_bg=True)
S(12, 'sem_pro', 'Sem Pro', 'proposta', pro(), 'A mesma tela para criar, editar e enviar. Diz por que abriu e volta para onde você estava.', st=('Sem Pro', 'lista'))
S(12, 'pro_fim', 'O Pro acabou', 'proposta', phone(ST, nav(W['forms'], 'left', 'plus'), body(note_card('lock', 'Seu Pro acabou', 'Você lê tudo. Para criar, editar e enviar, renove.', 'p', 'Ver planos'), sec('Seus formulários'),
    card(row(tile('doc'), SKIN, '5 perguntas · 6 respostas', chip('2 para ver', 'a'), tp=True), row(tile('doc'), 'Satisfação com o atendimento', '4 perguntas · 11 respostas'), row(tile('pen', 'n'), 'Rotina de cuidados em casa', 'Parou na pergunta 3', chip('Rascunho'))), sec('Antes do primeiro atendimento'), card(row(tile('shield', 'g'), W['saude'], 'Grátis · versão 1'))), tabs(4)), 'Nada some. Links já enviados funcionam até expirar.', st=('O Pro acabou', 'lista'))
S(12, 'pro_pag', 'Formulário sem Pro', 'nova', phone(ST, nav('Formulário', 'left', 'more'), body(h(SKIN, '5 perguntas · soma pontos · versão 2'), btn('Enviar para um cliente', 'sec2', 'lock', tp=True), f('Enviar volta quando você renovar.', 'text-align:center;margin-top:-6px!important'), sec('Para ver (2)', 'Todas (6)'),
    card(row(av('MC'), 'Marina Costa', 'Hoje, 09:12', chip('Para ver', 'a')), row(av('BL'), 'Bia Lima', 'Ontem, 18:40', chip('Para ver', 'a'))), card(row(tile('clock'), 'Links', '2 esperando resposta'), row(tile('play', 'g'), 'Testar', 'Continua aberto'))), tabs(4)), 'Ler, revisar, anotar e testar continuam.')
S(12, 'pro_saude', 'O formulário de saúde é grátis', 'proposta', phone(ST, sheet(nav('Enviar formulário', 'x', ''), body(sec('Para'), card(row(av('MC'), 'Marina Costa', 'Trocar cliente', to='escolher')), sec('Formulário'),
    card(row('<span class="rad on"></span>', W['saude'], 'Grátis · versão 1', end=''), row('<span class="rad"></span>', SKIN, '5 perguntas · versão 2', end=chip('Pro', 'r', 'lock')), row('<span class="rad"></span>', 'Satisfação com o atendimento', '4 perguntas · versão 1', end=chip('Pro', 'r', 'lock'))),
    line('lock', 'O cliente responde no navegador. As respostas só abrem no seu iPhone.')), bot(btn('Criar link', tp=True))), sheet_bg=True), 'Tocar num com "Pro" abre a tela do Pro e volta para cá.', st=('Sem Pro', 'escolher_form'))
S(12, 'pro_volta', 'O Pro voltou', 'proposta', conferir(tp=False)[:-6] + toast('Seu plano está ativo', 'check', 118) + '</div>', 'Você volta para o mesmo ponto, com o envio pronto.')
chain(12, 'conferir', 'sem_pro', 'pro_volta', 'criado', label='Sem Pro')
chain(12, 'pro_fim', 'pro_pag', 'sem_pro', label='O Pro acabou')
branch(12, 'conferir', ('usar o grátis', 'pro_saude'))

# chains of 1
chain(1, 'mais', 'lista', 'menu_mais', 'montar', 'pergunta', 'faixas', 'teste_q', 'teste_fim', 'salvo', 'escolher', 'conferir', 'criado')
branch(1, 'mais', ('hoje', 'mais_hoje'))
branch(1, 'lista', ('hoje', 'forms_hoje'), ('vazio', 'forms_vazio'), ('rascunho', 'rascunho'), ('sem Pro', 'sem_pro'))
branch(1, 'montar', ('hoje', 'montar_hoje'), ('ordenar', 'ordenar'), ('sair no meio', 'sair'), ('sem perguntas', 'sem_perg'))
branch(1, 'faixas', ('faixa inválida', 'faixa_erro'))
branch(1, 'teste_q', ('prévia hoje', 'previa_hoje'), ('faltou responder', 'teste_falta'))
branch(1, 'salvo', ('enviar depois', 'pagina'))
branch(1, 'conferir', ('sem internet', 'sem_net'), ('falta algo', 'falta'))

for k in ('c_menu', 'c_arq'): WIRE.setdefault(k, {}).update(WIRE['pagina'])
wire('c_edit', {'Salvar': 'c_v3'})
wire('c_lista', {SKIN: 'c_rest', 'Hábitos': 'c_rest', 'Restaurar': 'c_rest'})
wire('sem_pro', {'Continuar com': 'pro_volta', 'Agora não': 'dismiss'})
wire('pro_fim', {'Ver planos': 'sem_pro', SKIN: 'pro_pag', 'plus': 'sem_pro'})
wire('pro_pag', {'Enviar para': 'sem_pro', 'Editar': 'sem_pro'})
wire('pro_saude', {'Formulário de saúde': 'one', SKIN: 'sem_pro', 'Satisfação': 'sem_pro', 'Criar link': 'criado'})
ANY.update({'Enviar para um cliente': 'escolher', 'Todas (6)': 'respostas'})
SCREENS['varias']['st'] = ('Várias novidades', 'toque')
