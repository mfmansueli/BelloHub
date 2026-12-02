# -*- coding: utf-8 -*-
from kit import *
from p07 import *

# ---------- 10 ----------
path(10, 'p10', 'Preencher e corrigir Informações', 'O que vale sempre sobre a pessoa, campo por campo.')
def infos(mus='<i class="al">Preencher</i>', extra='', tp=True, t2='', hl=''):
    return phone(ST, nav('Ana Costa', 'left', 'more'), body(secs(2), sec(W['lembrar'], 'Editar'),
        card(qa('Observação', 'Prefere horário de manhã'), qa('Alergias', 'Níquel'), qa('Sensibilidades', 'Perfume'), qa('Preferências', 'Sala mais quente'), qa('Protetor em casa', 'Quase nunca'),
             qa('Música favorita', mus).replace('class="qa"', f'class="{cls("qa", "tp" if tp else "", hl)}"'), f'<div class="row add">{ic("plus",18,2)}<b>Novo campo</b></div>'),
        f('Só você vê. Aparece antes de cada atendimento.', 'padding:0 4px')), tabs(1), extra)
S(10, 'i_lista', 'Informações do cliente', 'proposta', infos(), 'Um cartão só, como hoje, com os seus campos no fim. "Novo campo" hoje não aparece.')
def enche(txt, kind='', extra='', r='Salvar', tp=True):
    return phone(ST, sheet(nav('Preencher', 'x', f'<span class="{cls("tb go", "tp" if tp else "", kind)}">{r}</span>'), body(f'<div><div class="lab">Música favorita</div><div class="fld" style="min-height:92px">{txt}</div></div>', extra, f('Fica em Informações. Só você vê.', 'padding:0 4px'))), sheet_bg=True)
S(10, 'i_enche', 'Preencher', 'não muda', enche('MPB baixinho'), 'Um campo por vez.')
S(10, 'i_salva', 'Salvando', 'nova', enche('MPB baixinho', 'off', r='Salvando…', tp=False), 'A tela só fecha quando o dado estiver guardado.')
S(10, 'i_erro', 'Não deu para salvar', 'proposta', enche('MPB baixinho', extra=note_card('alert', 'Não foi possível salvar', 'Seu texto continua aqui. Veja o espaço do iPhone e tente de novo.', 'a'), r='Salvar'), 'Hoje a tela fecha antes e o texto se perde.')
S(10, 'i_sair', 'Sair sem salvar', 'nova', enche('MPB baixinho', tp=False).replace('<div class="sheet"', '<div class="sheet"')[:-6] + dim() + ask('Descartar as alterações?', '', [('Descartar', 'des'), ('Continuar editando', 'tp')], 'left:16px;top:128px;width:250px') + '</div>', 'A mesma pergunta do resto do app. Hoje o X fecha sem perguntar.')
S(10, 'i_ok', 'Guardado', 'proposta', infos('MPB baixinho', toast('Salvo em Informações', b=96), tp=False, hl='hl'), 'Volta para o lugar onde você estava.')
chain(10, 'i_lista', 'i_enche', 'i_salva', 'i_ok')
branch(10, 'i_enche', ('sair sem salvar', 'i_sair'))
branch(10, 'i_salva', ('falhou', 'i_erro'))

# ---------- 11 ----------
path(11, 'p11', 'Cuidar dos formulários', 'Duplicar, mudar, guardar em arquivo e trazer de volta. Hoje nada disso existe, só editar.')
S(11, 'c_menu', 'Menu do formulário', 'nova', pagina(tpw='').replace('<div class="tabs">', '<div class="tabs">')[:-6] + dim() + menu([('Testar', 'play'), ('Editar', 'pen', 'tp'), ('Duplicar', 'copy'), '-', ('Arquivar', 'box')], 'right:16px;top:108px;width:230px') + '</div>', 'Também aparece ao segurar o formulário na lista.')
S(11, 'c_dup', 'Duplicar', 'nova', phone(ST, nav('Montar', 'x', 'Salvar', sub='Cópia, ainda rascunho'), body(fld('Acompanhamento da pele 2', 'Título'), note_card('copy', 'É uma cópia', 'Sem respostas e sem links. O original não muda.', 'p'), sec('Perguntas (5)', 'Ordenar'),
    card(qrow(1, 'Como sua pele tem ficado…', 'Uma opção · necessária · com pontos'), qrow(2, 'Onde você sente a pele…', 'Várias opções · com pontos'), qrow(3, 'Algum produto ardeu…', 'Uma opção · necessária · com pontos'), qrow(4, 'Com que frequência…', 'Uma opção · necessária · com pontos'), qrow(5, 'Começou a usar algum…', 'Texto livre'))), bot(btn('Testar', 'sec2', 'play'))), 'Abre direto em Montar.')
S(11, 'c_edit', 'Editar um já usado', 'proposta', phone(ST, nav('Montar', 'x', 'Salvar', sub='Rascunho salvo', rtp=True), body(note_card('note', 'Ao salvar, vira a versão 3', 'As 6 respostas recebidas não mudam. Os 2 links abertos continuam na versão 2.', 'p'), fld(SKIN, 'Título'), sec('Perguntas (6)', 'Ordenar'),
    card(qrow(1, 'Como sua pele tem ficado…', 'Uma opção · necessária · com pontos'), qrow(2, 'Onde você sente a pele…', 'Várias opções · com pontos'), qrow(3, 'Algum produto ardeu…', 'Uma opção · necessária · com pontos'), qrow(4, 'Com que frequência…', 'Uma opção · necessária · com pontos'), qrow(5, 'Começou a usar algum…', 'Texto livre'), qrow(6, 'Quer me contar algo?', 'Texto livre'))), bot(btn('Testar', 'sec2', 'play'))), 'Hoje este aviso fica no fim da tela.')
S(11, 'c_v3', 'Salvo como versão nova', 'proposta', phone(ST, nav('Formulário', 'left', 'more'), body(h(SKIN, '6 perguntas · soma pontos · versão 3'), btn('Enviar para um cliente'), sec('Para ver (2)', 'Todas (6)'), card(row(av('AC'), 'Ana Costa', 'Hoje, 09:12 · versão 2', chip('Para ver', 'a')), row(av('BL'), 'Bia Lima', 'Ontem, 18:40 · versão 2', chip('Para ver', 'a')))), tabs(4), toast('Salvo como versão 3')), 'Cada resposta diz em que versão foi dada.')
S(11, 'c_arq', 'Arquivar: confirmar', 'nova', pagina(tpw='')[:-6] + dim() + ask('Arquivar este formulário?', 'As respostas ficam. Os 2 links abertos continuam valendo até expirar.', [('Arquivar', 'tp'), ('Cancelar', '')], 'left:40px;top:128px;width:322px') + '</div>', 'Arquivar não apaga nada.')
S(11, 'c_lista', 'Arquivados', 'nova', phone(ST, nav('Arquivados', 'left', ''), body(m('Não aparecem para enviar. As respostas continuam aqui.'), card(row(tile('box', 'n'), SKIN, '5 perguntas · 6 respostas', end=chip('Restaurar', 'r'), tp=True), row(tile('box', 'n'), 'Hábitos das unhas', '4 perguntas · 3 respostas', end=chip('Restaurar', 'r')))), tabs(4)), 'Tocar no formulário abre a página dele, só para ler.')
S(11, 'c_rest', 'Restaurado', 'nova', lista(rtp=False, extra=toast('Formulário restaurado')), 'Volta para a lista como estava.')
chain(11, 'pagina', 'c_menu', 'c_edit', 'c_v3', label='Editar')
chain(11, 'c_menu', 'c_dup', label='Duplicar')
chain(11, 'c_menu', 'c_arq', 'c_lista', 'c_rest', label='Arquivar e trazer de volta')

# ---------- 12 ----------
path(12, 'p12', 'Plano', 'Uma tela de Pro só. Hoje são duas, e no envio aparece a mensagem errada.')
def pro(t='Crie e envie seus formulários'):
    return phone(ST, sheet(nav('Bello Hub Pro', 'x', ''), body(h(t, 'O que você já tem continua disponível. O formulário de saúde é grátis.'),
        '<div class="stack">' + ''.join(line('check', x) for x in ['Seus formulários, com pontos e modelos', 'Clientes e agendamentos ilimitados', 'Fichas com histórico e fotos', 'Página de agendamento e QR code']) + '</div>',
        '<div class="plan on"><div><b>Anual</b><span>Preço da App Store</span></div><i></i></div><div class="plan"><div><b>Mensal</b><span>Preço da App Store</span></div><i></i></div>',
        f('Restaurar compras · Termos · Privacidade', 'text-align:center')), bot(btn('Continuar com Anual', tp=True), btn('Agora não', 'link'))), sheet_bg=True)
S(12, 'sem_pro', 'Sem Pro', 'proposta', pro(), 'A mesma tela para criar, editar e enviar. Diz por que abriu e volta para onde você estava.')
S(12, 'pro_fim', 'O Pro acabou', 'proposta', phone(ST, nav(W['forms'], 'left', 'plus'), body(note_card('lock', 'Seu Pro acabou', 'Você lê tudo. Para criar, editar e enviar, renove.', 'p', 'Ver planos'), sec('Seus formulários'),
    card(row(tile('doc'), SKIN, '5 perguntas · 6 respostas', chip('2 para ver', 'a'), tp=True), row(tile('doc'), 'Satisfação com o atendimento', '4 perguntas · 11 respostas'), row(tile('pen', 'n'), 'Rotina de cuidados em casa', 'Parou na pergunta 3', chip('Rascunho'))), sec('Antes do primeiro atendimento'), card(row(tile('shield', 'g'), W['saude'], 'Grátis · versão 1'))), tabs(4)), 'Nada some. Links já enviados funcionam até expirar.')
S(12, 'pro_pag', 'Formulário sem Pro', 'nova', phone(ST, nav('Formulário', 'left', 'more'), body(h(SKIN, '5 perguntas · soma pontos · versão 2'), btn('Enviar para um cliente', 'sec2', 'lock', tp=True), f('Enviar volta quando você renovar.', 'text-align:center;margin-top:-6px!important'), sec('Para ver (2)', 'Todas (6)'),
    card(row(av('AC'), 'Ana Costa', 'Hoje, 09:12', chip('Para ver', 'a')), row(av('BL'), 'Bia Lima', 'Ontem, 18:40', chip('Para ver', 'a'))), card(row(tile('clock'), 'Links', '2 esperando resposta'), row(tile('play', 'g'), 'Testar', 'Continua aberto'))), tabs(4)), 'Ler, revisar, anotar e testar continuam.')
S(12, 'pro_saude', 'O formulário de saúde é grátis', 'proposta', phone(ST, sheet(nav('Enviar formulário', 'x', ''), body(sec('Para'), card(row(av('AC'), 'Ana Costa', 'Trocar cliente')), sec('Formulário'),
    card(row('<span class="rad on"></span>', W['saude'], 'Grátis · versão 1', end=''), row('<span class="rad"></span>', SKIN, '5 perguntas · versão 2', end=chip('Pro', 'r', 'lock')), row('<span class="rad"></span>', 'Satisfação com o atendimento', '4 perguntas · versão 1', end=chip('Pro', 'r', 'lock'))),
    line('lock', 'O cliente responde no navegador. As respostas só abrem no seu iPhone.')), bot(btn('Criar link', tp=True))), sheet_bg=True), 'Tocar num com "Pro" abre a tela do Pro e volta para cá.')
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
