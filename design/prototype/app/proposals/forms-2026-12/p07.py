# -*- coding: utf-8 -*-
from kit import *
from p05 import *

# ---------- 7 ----------
path(7, 'p7', W['guardar'], 'Passar um dado da resposta para o que vale sempre sobre o cliente. Sempre com o antes e o depois.')
def rrow(t, s, on=False, tp=False, c='', warn=''): return f'<div class="{cls("row",c,"tp" if tp else "")}"><span class="rad {"on" if on else ""}"></span><div class="rt"><b>{t}</b><span>{s}</span>{warn}</div></div>'
def gs(*c, b='Guardar', tp=True, off=False, extra=''):
    return phone(ST, sheet(nav(W['guardar'], 'x', ''), body(*c, style='gap:10px'), bot(btn(b, 'off' if off else 'pri', tp=tp and not off))), extra, sheet_bg=True)
ANS = lambda q='4. ' + Q4, a='Quase nunca': sec('Resposta') + card(row('', a, q, end='<i class="al">Trocar</i>'))
NEWF = f'<div class="row add">{ic("plus",18,2)}<b>Novo campo</b></div>'
def escolha(*rows): return ANS() + sec(W['campo_info']) + card(*rows, NEWF)
MUDA = ba('Algumas vezes por semana', 'Quase nunca', 'Agora', 'Depois', 'neu')
ORIG = card(row('', 'De onde veio', SKIN + ' · hoje, 09:12', end=''))
SKY = [rrow('Protetor em casa', 'Uma opção', True), rrow('Observação', 'Texto livre'), rrow('Sensibilidades', 'Várias opções')]
S(7, 'campo', 'Escolher e conferir', 'proposta', gs(escolha(*SKY), MUDA, ORIG), 'A resposta já vem preenchida. Nada muda antes de "Guardar".')
S(7, 'campo_0', 'Ainda sem campo', 'nova', gs(ANS(), sec(W['campo_info']),
    note_card('note', 'Você ainda não tem um campo para isto', 'Crie um agora. Você volta para esta resposta.', 'p'), btn('Criar campo', 'sec2', 'plus', tp=True), off=True), 'Hoje o app manda ir até Mais e o caminho acaba ali.')
S(7, 'campo_novo', 'Criar o campo aqui mesmo', 'nova', phone(ST, sheet(nav('Novo campo', 'x', 'Adicionar', sub=W['campo_info'], rtp=True), body(
    fld('Protetor em casa', 'Nome'), chips(['Texto livre', 'Uma opção', 'Várias opções', 'Número', 'Sim ou não'], 1, 'Tipo de resposta'),
    '<div><div class="lab">Opções</div>' + card(row('', 'Todo dia', end=''), row('', 'Algumas vezes por semana', end=''), row('', 'Quase nunca', end='')) + '</div>',
    f('O nome e as opções vieram da pergunta. Mude o que quiser.', 'padding:0 4px'),
    line('undo', 'Depois de adicionar, você volta para a resposta de Ana.'))), sheet_bg=True), 'Já vem com as opções da pergunta.')
S(7, 'campo_tipo', 'O tipo não combina', 'nova', gs(escolha(SKY[0], rrow('Copos de água por dia', 'Número', c='no', warn='<em class="wr">Só aceita número. A resposta é um texto.</em>'), SKY[1]), MUDA, ORIG), 'O campo fica cinza, com o motivo. Outro continua escolhido.')
S(7, 'campo_ok', 'Concluído', 'proposta', phone(ST, nav('Resposta', 'left', ''), body(rhead(),
    f'<div class="nc g">{ic("check",20,2.3)}<div><b>Guardado em Informações</b><span class="nt">Protetor em casa: Quase nunca</span><b class="na">Abrir Informações</b></div></div>',
    sec('Sua anotação'), '<div class="fld">Conversar sobre protetor no próximo atendimento.</div>', btn('Guardar mais um', 'link', 'plus')), bot(btn('Concluir revisão', tp=True))), 'Fica na resposta, com o atalho para conferir.')
S(7, 'campo_info', 'Onde aparece: Informações', 'proposta', phone(ST, nav('Ana Costa', 'left', 'more'), body(secs(2), sec(W['lembrar'], 'Editar'),
    card(qa('Alergias', 'Níquel'), qa('Sensibilidades', 'Perfume'), '<div class="qa hl"><div><span>Protetor em casa</span><b>Quase nunca</b><small>De uma resposta, hoje</small></div></div>', qa('Música favorita', '<i class="al">Preencher</i>'), f'<div class="row add">{ic("plus",18,2)}<b>Novo campo</b></div>'),
    f('Só você vê. Aparece antes de cada atendimento.', 'padding:0 4px')), tabs(1)), 'Com uma linha que diz de onde veio.')
S(7, 'campo_hist', 'Onde aparece: Histórico', 'proposta', phone(ST, nav('Ana Costa', 'left', 'more'), body(secs(0),
    '<div class="chips nw"><span class="ck on">Tudo</span><span class="ck">Atendimentos</span><span class="ck">Respostas</span><span class="ck">Check-ins</span></div>',
    card(row(tile('sliders', 'g'), 'Protetor em casa', 'De “Algumas vezes por semana” para “Quase nunca” · ' + SKIN + ', hoje', end=''),
         row(tile('doc', 'n'), 'Resposta · hoje', SKIN + ' · Pontuação média', chip('Revisada')), row(tile('note', 'n'), 'Limpeza de pele', '20 de nov. · registro'))), tabs(1)), 'A mudança fica no Histórico, com a origem.')
S(7, 'campo_falha', 'Não deu para guardar', 'proposta', gs(escolha(*SKY), MUDA,
    note_card('alert', 'Não foi possível guardar', 'Nada mudou em Informações. Sua escolha continua aqui.', 'a'), b='Tentar de novo'), 'Guarda tudo ou nada. Hoje pode mudar o campo e dizer que falhou.')
chain(7, 'anotar', 'campo', 'campo_ok', 'campo_info')
branch(7, 'campo', ('sem campo ainda', 'campo_0'), ('criar campo', 'campo_novo'), ('tipo não combina', 'campo_tipo'), ('falhou', 'campo_falha'))
branch(7, 'campo_ok', ('também no Histórico', 'campo_hist'))

# ---------- 8 ----------
path(8, 'p8', W['personalizar'], 'O que você anota: o que vale sempre sobre a pessoa e o que é daquele dia.')
S(8, 'rec_hoje', 'Ficha e atendimento', 'hoje', 'IMG:record-client', 'Os dois lugares têm nomes parecidos demais.')
def fr(t, s, off=False, tp=False): return f'<div class="{cls("row","tp" if tp else "")}">{ic("grip",18,1.9,"color:var(--i3)")}<div class="rt"><b>{t}</b><span>{s}</span></div>{CH}</div>'
def pers(on=0, extra='', tpi=True):
    if on == 0:
        c = [sec('Em uso'), card(fr('Protetor em casa', 'Uma opção · 3 opções'), fr('Música favorita', 'Texto livre'), fr('Copos de água por dia', 'Número'), f'<div class="{cls("row add","tp" if tpi else "")}">{ic("plus",18,2)}<b>Novo campo</b></div>'),
             f('Alergias e preferências já vêm prontas.', 'padding:0 4px'), sec('Antes do primeiro atendimento'), card(row('', 'Histórico de saúde', end=tg(True)), row('', 'Consentimentos', end=tg(True)), row('', 'Registro de teste de alergia', end=tg(False)))]
    else:
        c = [sec('Em uso'), card(fr('Condição da pele', 'Várias opções · 12 opções'), fr('Produtos e ativos', 'Várias opções · 11 opções'), fr('Tempo de máscara', 'Número · min · criado por você'), f'<div class="{cls("row add","tp" if tpi else "")}">{ic("plus",18,2)}<b>Novo campo</b></div>'),
             sec('Desligados'), card(row('', 'Fototipo', 'Uma opção · 6 opções')), f('Desligar guarda o que já foi escrito.', 'padding:0 4px')]
    return phone(ST, nav(W['personalizar'], 'left', ''), body(seg([W['aba_info'], W['aba_reg']], on), f(W['aba_info_linha'] if on == 0 else W['aba_reg_linha'], 'text-align:center;margin-top:-6px!important'), *c), extra)
S(8, 'pers_info', 'Aba Informações', 'proposta', pers(0), 'A linha sob as abas diz o que é cada uma.')
S(8, 'pers_reg', 'Aba Registro', 'proposta', pers(1), 'O que você anota em cada atendimento.')
S(8, 'edit_hoje', 'Novo campo', 'hoje', 'IMG:field-editor', 'O exemplo é o mesmo nos dois lugares e o campo não diz onde fica.')
def novo(kind, nome, sub, vis):
    return phone(ST, sheet(nav('Novo campo', 'x', 'Adicionar', sub=kind, rtp=True), body(fld(nome, 'Nome', ph=True), chips(['Texto livre', 'Uma opção', 'Várias opções', 'Número', 'Sim ou não'], 1, 'Tipo de resposta'),
        '<div><div class="lab">Opções</div>' + card(row('', 'Opção 1', end=''), row('', 'Opção 2', end='')) + '</div>', btn('Adicionar opção', 'link', 'plus'), card(*vis), line('pin', sub))), sheet_bg=True)
S(8, 'novo_info', 'Novo campo em Informações', 'proposta', novo(W['campo_info'], 'Ex.: Protetor em casa', 'Vai ficar em Informações, na ficha de cada cliente, e aparece antes do atendimento.', [row('', 'Mostrar em Importante saber', 'No topo da ficha e ao registrar', end=tg(False))]), 'Diz onde o campo fica e onde será lido.')
S(8, 'novo_reg', 'Novo campo no Registro', 'proposta', novo(W['campo_reg'], 'Ex.: Tempo de máscara', 'Vai aparecer ao registrar um atendimento e, depois, no Histórico.', [row('', 'Necessário para finalizar', 'O rascunho é salvo mesmo sem ele', end=tg(False)), row('', 'Aparece em', 'Todos os serviços')]), 'Exemplo próprio de um dia de atendimento.')
S(8, 'edit_campo', 'Editar um campo', 'proposta', phone(ST, sheet(nav('Editar campo', 'x', 'Salvar', sub=W['campo_info'], rtp=True), body(fld('Protetor em casa', 'Nome'), fld('Uma opção', 'Tipo de resposta', c='dis'), f('O tipo não muda depois de criado.', 'padding:0 4px;margin-top:-8px!important'),
    '<div><div class="lab">Opções</div>' + card(row('', 'Todo dia', end=''), row('', 'Algumas vezes por semana', end=''), row('', 'Quase nunca', end='')) + '</div>',
    card(row('', 'Em uso', 'Desligar guarda o que já foi escrito', end=tg(True)), row('', 'Mostrar em Importante saber', 'No topo da ficha e ao registrar', end=tg(False))),
    btn('Excluir campo', 'des'))), sheet_bg=True), 'Mesma tela para as duas abas. "Em uso" é novo em Informações.')
S(8, 'ordenar_c', 'Mudar a ordem', 'proposta', pers(0, dim() + menu([('Mover para cima', 'up', 'tp'), ('Mover para baixo', 'down'), '-', ('Excluir campo', 'trash', 'des')], 'right:34px;top:310px;width:250px'), tpi=False), 'Já funciona assim nas duas abas: arrastar, ou segurar e usar o menu. Muda só o nome da tela.')
S(8, 'desligar', 'Desligar em Informações', 'nova', phone(ST, nav(W['personalizar'], 'left', ''), body(seg([W['aba_info'], W['aba_reg']], 0), f(W['aba_info_linha'], 'text-align:center;margin-top:-6px!important'),
    sec('Em uso'), card(fr('Protetor em casa', 'Uma opção · 3 opções'), fr('Copos de água por dia', 'Número'), f'<div class="row add">{ic("plus",18,2)}<b>Novo campo</b></div>'),
    sec('Desligados'), card(row('', 'Música favorita', 'Texto livre')), f('Desligar guarda o que já foi escrito. Na ficha, o valor antigo continua visível.', 'padding:0 4px')), toast('Campo desligado', 'off', 46)), 'Hoje, em Informações, só dá para excluir. Precisa do seu sim (escolha 5).')
S(8, 'op_hoje', 'Respostas salvas', 'hoje', 'IMG:saved-answers', 'A palavra "respostas" confunde com as dos clientes.')
S(8, 'op', 'Opções salvas', 'proposta', phone(ST, nav(W['opcoes'], 'left', ''), body(m('O que aparece como sugestão quando você anota.'), sec(W['aba_info']), card(row(tile('list', 'g'), 'Protetor em casa', '3 opções')),
    sec(W['aba_reg']), card(row(tile('list', 'g'), 'Condição da pele', '12 opções', tp=True), row(tile('list', 'g'), 'Produtos e ativos', '11 opções · 1 arquivada')), sec('Outras listas'), card(row(tile('box', 'r'), 'Produtos', '')))), 'Os mesmos grupos da tela Personalizar fichas.')
S(8, 'op_edit', 'Mudar uma opção', 'não muda', phone(ST, sheet(nav('Editar opção', 'x', ''), body(fld('Desidratada', 'Condição da pele'), ba('Seca', 'Desidratada'), f('Usada em 14 registros. Eles mantêm as palavras antigas.', 'padding:0 4px')), bot(btn('Salvar'))), sheet_bg=True), 'Trocar uma palavra não mexe no que já foi escrito.')
chain(8, 'mais', 'pers_info', 'novo_info', 'edit_campo', label='Campos')
chain(8, 'pers_reg', 'novo_reg', label='Na aba Registro')
chain(8, 'op', 'op_edit', label='Opções salvas')
branch(8, 'mais', ('hoje', 'rec_hoje'))
branch(8, 'op', ('hoje', 'op_hoje'))
branch(8, 'pers_info', ('mudar ordem', 'ordenar_c'), ('desligar', 'desligar'))
branch(8, 'novo_info', ('hoje', 'edit_hoje'))

# ---------- 9 ----------
path(9, 'p9', W['registrar'], 'O registro de atendimento, com os campos que você criou, até ele aparecer no Histórico.')
def P9(*a, **k): return at(phone(*a, **k), '15:04')
S(9, 'v_topo', 'Começar o registro', 'não muda', 'IMG:visit-1', 'Salva sozinho como rascunho enquanto você escreve.')
S(9, 'v_campos', 'Seus campos no registro', 'não muda', P9(ST, nav('Registrar atendimento', 'x', '', sub='Rascunho salvo às 15:02'), body(sec('O que foi feito'),
    chips(['Oleosa', 'Seca', 'Desidratada', 'Sensível'], (2, 3), 'Condição da pele'), chips(['Ácido hialurônico', 'Niacinamida', 'Vitamina C'], (0,), 'Produtos e ativos'),
    fld('15', 'Tempo de máscara (min)'), sec('Como foi'), chips(['Ótimo', 'Bom', 'Neutro', 'Reação'], 1)), bot(btn('Finalizar', tp=True))), '"Tempo de máscara" é um campo seu, no meio dos prontos.')
S(9, 'v_falta', 'Falta um campo necessário', 'não muda', P9(ST, nav('Registrar atendimento', 'x', '', sub='Rascunho salvo às 15:02'), body(note_card('alert', 'Falta preencher: Tempo de máscara', 'Preencha para finalizar. Seu rascunho está salvo.', 'a'), sec('O que foi feito'),
    chips(['Oleosa', 'Seca', 'Desidratada', 'Sensível'], (2, 3), 'Condição da pele'), chips(['Ácido hialurônico', 'Niacinamida', 'Vitamina C'], (0,), 'Produtos e ativos'), fld('Digite um número', 'Tempo de máscara (min) · necessário', True, 'border-color:var(--ct)')), bot(btn('Finalizar'))), 'O app leva até o campo que falta.')
S(9, 'v_sair', 'Sair no meio', 'não muda', 'IMG:visit-4', 'O rascunho fica salvo. Dá para terminar depois.')
S(9, 'v_salvo', 'Registro salvo', 'proposta', P9(ST, body(f('Ana Costa · Hoje · 14:00'), h('Registro salvo no Histórico'), f'<div class="rc">{chip("Finalizado", "g", "check")}{chip("Editável até amanhã às 15:04")}</div>',
    sec('Próximos passos'), card(row(tile('photo', 'r'), 'Criar post de antes e depois', 'Para Instagram e WhatsApp'), row(tile('chat', 'g'), 'Enviar cuidados e check-in', 'Mensagem pronta com os cuidados deste serviço'), row(tile('cal', 'r'), 'Agendar retorno', 'Em 4 semanas · 30 de dez.'), row(tile('cal', 'g'), 'Marcar o agendamento das 14:00 como concluído')),
    sec('Resumo', 'Abrir registro'), card(qa('Condição da pele', 'Desidratada, Sensível'), qa('Tempo de máscara', '15 min')), style='top:74px'), bot(btn('Concluir', tp=True))), 'Hoje diz "Atendimento registrado". Agora diz onde ficou. "Abrir registro" já existe.')
S(9, 'v_hist', 'A linha no Histórico', 'proposta', P9(ST, nav('Ana Costa', 'left', 'more'), body(secs(0), '<div class="chips nw"><span class="ck">Tudo</span><span class="ck on">Atendimentos</span><span class="ck">Respostas</span><span class="ck">Check-ins</span></div>',
    '<div class="card vc tp"><span class="f">Hoje, 14:00</span><b>Limpeza de pele</b><span class="m">Desidratada, Sensível · Tempo de máscara: 15 min</span><span class="fx">Registro de atendimento ' + CH + '</span></div>',
    '<div class="card vc"><span class="f">20 de nov., 10:00</span><b>Limpeza de pele</b><span class="m">Oleosa · Niacinamida</span><span class="fx">Registro de atendimento ' + CH + '</span></div>'), tabs(1)), 'A última linha diz o que abre. Hoje o cartão não avisa que há detalhes.')
S(9, 'v_det', 'Detalhes do registro', 'proposta', P9(ST, nav('Registro de atendimento', 'left', '', sub='Ana Costa'), body(
    '<div class="card res"><span class="f">Hoje, 14:00</span><b class="big" style="font-size:23px">Limpeza de pele</b>' + f'<div class="rc">{chip("Finalizado", "g", "check")}{chip("Editável até amanhã às 15:04")}</div></div>',
    sec('O que foi feito'), card(qa('Condição da pele', 'Desidratada, Sensível'), qa('Produtos e ativos', 'Ácido hialurônico'), qa('Tempo de máscara', '15 min')), sec('Resultado e reação'), card(qa('Como foi', 'Bom')), btn('Complementar ou corrigir', 'sec2'))), 'O título hoje é só "Atendimento".')
S(9, 'v_corr', 'Corrigir um registro bloqueado', 'não muda', P9(ST, sheet(f'<div class="ctitle"><h3>Adicionar correção</h3>{cb("x")}</div>', body(
    m('É salva como uma nova entrada. O original não muda.'),
    chips(['Notas internas', 'Técnica', 'Produtos', 'Detalhes do resultado', 'Reação', 'Cuidados pós-atendimento', 'Próxima sessão', 'Lembrar na próxima vez'], 0, 'Campo'),
    fld('Pele um pouco sensível.', 'O que deve ser corrigido?', style='min-height:80px'), fld('Opcional: por que mudou', 'Motivo', True),
    chips(['Digitei errado', 'Esqueci de anotar', 'O cliente lembrou depois']), cl='cbody', style='gap:13px'), bot(btn('Salvar correção', 'off'))), sheet_bg=True), 'O original não muda. A correção entra como nova linha. O motivo é opcional.')
chain(9, 'v_topo', 'v_campos', 'v_salvo', 'v_hist', 'v_det')
branch(9, 'v_topo', ('sair no meio', 'v_sair'))
branch(9, 'v_campos', ('falta um campo', 'v_falta'))
branch(9, 'v_det', ('depois de 24 horas', 'v_corr'))
