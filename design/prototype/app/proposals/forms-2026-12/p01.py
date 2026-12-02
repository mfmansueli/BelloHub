# -*- coding: utf-8 -*-
from kit import *

SKIN = 'Acompanhamento da pele'
Q1 = 'Como sua pele tem ficado ao longo do dia?'
Q2 = 'Onde você sente a pele mais seca?'
Q3 = 'Algum produto ardeu ou deixou a pele vermelha nas últimas semanas?'
Q4 = 'Com que frequência você tem usado protetor solar?'
Q5 = 'Começou a usar algum produto novo? Qual?'

path(1, 'p1', 'Criar e enviar um formulário', 'Do zero até o link na mão, começando em Mais. Um só fluxo: escolher, montar, testar, salvar, enviar.')

S(1, 'mais_hoje', 'Mais, grupo Clientes', 'hoje', 'IMG:more-clients', 'Formulários, campos e opções parecem a mesma coisa.')

def mais(dark=False, ax=False):
    return phone(ST, nav('Mais', None), body(
        sec('Clientes'),
        card(row(tile('doc'), W['forms'], 'O cliente responde por um link', chip('2 para ver', 'a'), tp=True),
             row(tile('sliders', 'g'), W['personalizar'], W['personalizar_sub']),
             row(tile('list'), W['opcoes'], W['opcoes_sub']),
             row(tile('tag', 'r'), 'Etiquetas', 'Para achar clientes na lista'),
             row(tile('down'), 'Importar clientes', 'Contatos do iPhone ou planilha')),
        sec('Mensagens'),
        card(row(tile('chat', 'g'), 'Respostas rápidas', 'Textos prontos para mensagens')),
    ), tabs(4), dark=dark)
S(1, 'mais', 'Mais, grupo Clientes', 'proposta', mais(), 'A segunda linha diz quem preenche. O aviso mostra o que chegou.')

S(1, 'forms_vazio', 'Formulários, ainda vazio', 'proposta', phone(ST, nav(W['forms'], 'left', 'plus'), body(
    m('Você monta uma vez. O cliente responde pelo link.'),
    btn('Criar formulário', tp=True),
    sec('Modelos da sua profissão'),
    card(row(tile('doc'), SKIN, '5 perguntas · com pontos', end=chip('Usar', 'r')),
         row(tile('doc'), 'Avaliação facial', '4 perguntas', end=chip('Usar', 'r')),
         row(tile('doc'), 'Rotina de cuidados em casa', '4 perguntas', end=chip('Usar', 'r'))),
    f('Você edita uma cópia. O modelo não muda.', 'padding:0 4px'),
    sec('Antes do primeiro atendimento'),
    card(row(tile('shield', 'g'), W['saude'], 'Grátis · versão 1')),
), tabs(4)), 'Sem nenhum formulário seu, os modelos ficam à vista.')

S(1, 'forms_hoje', 'Formulários', 'hoje', 'IMG:library', 'Os modelos ocupam a tela. Tocar num formulário abre direto a tela de montar.')

def lista(dark=False, extra='', rtp=True, tpd=False, arq=True):
    return phone(ST, nav(W['forms'], 'left', 'plus', rtp=rtp), body(
        m('Você monta uma vez. O cliente responde pelo link.'),
        sec('Seus formulários'),
        card(row(tile('doc'), SKIN, '5 perguntas · 6 respostas', chip('2 para ver', 'a')),
             row(tile('doc'), 'Satisfação com o atendimento', '4 perguntas · 11 respostas'),
             row(tile('pen', 'n'), 'Rotina de cuidados em casa', 'Parou na pergunta 3', chip('Rascunho'), tp=tpd)),
        sec('Antes do primeiro atendimento'),
        card(row(tile('shield', 'g'), W['saude'], 'Grátis · versão 1')),
        btn('Ver arquivados (1)', 'link') if arq else '',
    ), tabs(4), extra, dark=dark)
S(1, 'lista', 'Formulários', 'proposta', lista(), 'Os seus primeiro. Tocar abre a página do formulário. Os modelos ficam no +.')

S(1, 'menu_mais', 'Botão +', 'proposta', lista(rtp=False, extra=dim() + menu([('Em branco', 'plus', 'tp'), '-', ('Modelos da sua profissão', '', 'hd'), (SKIN, 'doc', '', '5 perguntas · com pontos'),
    ('Avaliação facial', 'doc', '', '4 perguntas'), ('Rotina de cuidados em casa', 'doc', '', '4 perguntas'),
    ('Satisfação com o atendimento', 'doc', '', '4 perguntas · com pontos'), ('Depois do atendimento', 'doc', '', '3 perguntas')], 'right:16px;top:108px;width:300px')),
  'Um toque abre as duas escolhas: começar do zero ou de um modelo.')

S(1, 'montar_hoje', 'Montar', 'hoje', 'IMG:builder', 'Não dá para mudar a ordem. Se o app fechar, o rascunho se perde.')

def qrow(n, t, s, tp=False, grip=False):
    return f'<div class="{cls("row","tp" if tp else "")}"><span class="qn">{n}</span><div class="rt"><b>{t}</b><span>{s}</span></div>{ic("grip",20,1.9) if grip else CH}</div>'
def montar(extra='', title=SKIN, tpq=True):
    return phone(ST, nav('Montar', 'x', 'Salvar', sub='Rascunho salvo'), body(
        fld(title, 'Título'),
        sec('Perguntas (5)', 'Ordenar'),
        card(qrow(1, 'Como sua pele tem ficado…', 'Uma opção · necessária · com pontos', tp=tpq),
             qrow(2, 'Onde você sente a pele…', 'Várias opções · com pontos'),
             qrow(3, 'Algum produto ardeu…', 'Uma opção · necessária · com pontos'),
             qrow(4, 'Com que frequência…', 'Uma opção · necessária · com pontos'),
             qrow(5, 'Começou a usar algum…', 'Texto livre')),
        btn('Adicionar pergunta', 'link', 'plus'),
        card(row(tile('list', 'n'), 'Somar pontos', 'Total de 0 a 10 · 3 faixas')),
    ), bot(btn('Testar', 'sec2', 'play')), extra)
S(1, 'montar', 'Montar', 'proposta', montar(), '"Rascunho salvo" fica no topo. "Salvar" e "Testar" sempre à mão.')

S(1, 'pergunta', 'Uma pergunta', 'proposta', phone(ST, sheet(nav('Pergunta 1', 'x', 'Salvar', rtp=True), body(
    fld(Q1, 'Pergunta'),
    chips(['Texto livre', 'Uma opção', 'Várias opções', 'Número', 'Sim ou não'], 1, 'Tipo de resposta'),
    '<div><div class="lab">Respostas e pontos</div>' + card(
        ''.join(f'<div class="row orow">{ic("grip",18,1.9,"color:var(--i3)")}<div class="rt"><b>{t}</b></div><span class="pts">{p}</span></div>' for t, p in [('Confortável', 0), ('Repuxa um pouco', 1), ('Repuxa e descama', 2)])) + '</div>',
    btn('Adicionar resposta', 'link', 'plus'),
    card(row('', 'Necessária', 'O cliente só avança depois de responder', end=tg(True))),
    f('O cliente vê só as respostas, nunca os pontos.', 'padding:0 4px'),
)), sheet_bg=True), 'Tipo, opções, pontos e "necessária" numa tela só. Arraste pela alça para mudar a ordem das opções.')

S(1, 'ordenar', 'Ordenar as perguntas', 'nova', montar(dim() + menu([('Mover para cima', 'up', 'tp'), ('Mover para baixo', 'down'), '-', ('Duplicar', 'copy'), ('Excluir pergunta', 'trash', 'des')], 'right:34px;top:392px;width:250px'), tpq=False),
  'Segure uma pergunta. Também dá para arrastar; o menu ajuda quem usa leitor de tela.')

def rng(b, n, t, warn=''):
    return f'<div class="rgc{" wn" if warn else ""}"><div class="rgh"><span>{b}</span><span class="stp"><i>−</i><i>+</i></span></div><b>{n}</b><p>{t}</p>{warn}</div>'
S(1, 'faixas', 'Pontos: indicador e faixas', 'proposta', phone(ST, sheet(nav('Indicador', 'x', 'Salvar', rtp=True), body(
    fld('Total', 'Nome do indicador'),
    '<div><div class="lab">Faixas</div><div class="stack">' +
    rng('0 a 3 pontos', 'Pontuação baixa', 'Seu texto: manter a rotina.') +
    rng('4 a 7 pontos', 'Pontuação média', 'Seu texto: conversar no próximo atendimento.') +
    rng('8 pontos ou mais', 'Pontuação alta', 'Seu texto: ligar antes de agendar.') + '</div></div>',
    btn('Adicionar faixa', 'link', 'plus'),
    line('lock', 'As respostas somam no máximo 10. Você dá o nome de cada faixa. Só você vê.'),
)), sheet_bg=True), 'Nomes neutros, escritos por você. Sem verde, sem vermelho, sem diagnóstico.')

S(1, 'faixa_erro', 'Faixa que ninguém alcança', 'proposta', phone(ST, sheet(nav('Indicador', 'x', '<span class="tb go off">Salvar</span>'), body(
    fld('Total', 'Nome do indicador'),
    '<div><div class="lab">Faixas</div><div class="stack">' +
    rng('0 a 3 pontos', 'Pontuação baixa', 'Seu texto: manter a rotina.') +
    rng('4 a 11 pontos', 'Pontuação média', 'Seu texto: conversar no próximo atendimento.') +
    rng('12 pontos ou mais', 'Pontuação alta', 'Seu texto: ligar antes de agendar.',
        f'<p class="line a mz">{ic("alert",17,1.9)}<span>As respostas somam no máximo 10. Comece esta faixa em 10 ou menos.</span></p>') + '</div></div>',
    btn('Adicionar faixa', 'link', 'plus'),
)), sheet_bg=True), 'Hoje o app aceita e a faixa nunca aparece. Agora ele avisa no lugar certo.')

S(1, 'previa_hoje', 'Prévia', 'hoje', 'IMG:preview', 'É só um desenho: não dá para responder.')

def teste(q, n, opts, warn='', b='Continuar'):
    return phone(ST, sheet(nav('Teste', 'x', ''), body(
        f'<div class="prog">{"".join("<i class=%s></i>" % ("on" if k < n else "of") for k in range(5))}</div>',
        f(f'Pergunta {n} de 5 · necessária'),
        h(q, style='font-size:25px'),
        *opts, warn), bot(f('Nada é enviado nem salvo.', 'text-align:center'), btn(b, tp=not warn))), sheet_bg=True)
S(1, 'teste_q', 'Testar: uma pergunta', 'nova', teste(Q1, 1, [opt('Confortável'), opt('Repuxa um pouco', True), opt('Repuxa e descama')]),
  'Você responde como o cliente, na mesma ordem e com as mesmas regras.')
S(1, 'teste_falta', 'Testar: faltou responder', 'nova', teste(Q3, 3, [opt('Não'), opt('Um pouco'), opt('Sim, bastante')], line('alert', 'Responda a esta pergunta para continuar.', 'c')),
  'O mesmo aviso que o cliente vê.')
S(1, 'teste_fim', 'Testar: o fim', 'nova', phone(ST, sheet(nav('Teste', 'x', ''), body(
    h('Fim do teste', 'O cliente vê "Respostas enviadas". O resto só você vê.'),
    '<div class="card res"><span class="f">Com estas respostas</span><b class="big">Pontuação média</b><span class="m">6 de 10 pontos</span><div class="bar"><i style="width:60%"></i></div></div>',
    sec('Respostas que contaram'),
    card(qa(Q1, 'Repuxa um pouco', '<i class="pl">+1</i>'), qa(Q2, 'Testa, Bochechas', '<i class="pl">+2</i>'),
         qa('Algum produto ardeu…', 'Um pouco', '<i class="pl">+1</i>'), qa('Com que frequência…', 'Quase nunca', '<i class="pl">+2</i>')),
), bot(btn('Testar de novo', 'sec2', 'refresh'), btn('Voltar e salvar', tp=True))), sheet_bg=True), 'Mostra os pontos e de onde vieram, antes de qualquer cliente responder.')

S(1, 'salvo', 'Formulário salvo', 'nova', phone(ST, sheet(nav('', 'x', ''), body(
    f'<div class="ok"><span class="okc">{ic("check",34,2.6)}</span>{h("Formulário salvo", SKIN + " · 5 perguntas")}</div>',
    f('Ele fica em Mais, Formulários.', 'text-align:center'),
), bot(btn('Enviar para um cliente', tp=True), btn('Enviar depois', 'link'))), sheet_bg=True), 'Enviar agora é opcional. "Enviar depois" abre a página do formulário.')

S(1, 'escolher', 'Escolher o cliente', 'nova', phone(ST, sheet(nav('Enviar para', 'x', 'plus'), body(
    search('Buscar cliente'),
    sec('Recentes'),
    card(row(av('AC'), 'Ana Costa', 'Último: 20 de nov.', tp=True), row(av('BL'), 'Bia Lima', 'Último: 24 de nov.'),
         row(av('CS'), 'Carla Souza', 'Já tem um link deste formulário', chip('Esperando resposta', 'p')),
         row(av('DM'), 'Duda Melo', 'Já tem um link deste formulário', chip('Esperando resposta', 'p')),
         row(av('EP'), 'Eva Prado', 'Último: 4 de nov.')),
)), sheet_bg=True), 'Quem já tem um link aberto aparece marcado. O + cadastra um cliente novo e volta para cá.')

def conferir(*extra, b=None, tp=True, off=False):
    return phone(ST, sheet(nav('Enviar formulário', 'x', ''), body(
        sec('Para'), card(row(av('AC'), 'Ana Costa', 'Trocar cliente')),
        sec('Formulário'), card(row(tile('doc'), SKIN, '5 perguntas · versão 2')),
        line('lock', 'O cliente responde no navegador. As respostas só abrem no seu iPhone.'), *extra),
        bot(b or btn('Criar link', tp=tp))), sheet_bg=True)
S(1, 'conferir', 'Conferir e criar', 'proposta', conferir(), 'A tela de envio de hoje, com cliente e formulário já escolhidos. Criar o link não envia nada.')

def linkst(title, sub, steps, buttons, foot='O Bello Hub não sabe se a mensagem foi entregue ou lida.', addr=True, extra=''):
    a = ('<div class="fld addr"><span>bellohub.app/f/8kQ2…</span><b>Copiar</b></div>' if addr else '')
    return phone(ST, sheet(nav('Enviar formulário', 'x', ''), body(h(title, sub), extra, a, '<div>' + ''.join(steps) + '</div>', f(foot) if foot else ''), bot(*buttons)), sheet_bg=True)
S(1, 'criado', 'Link criado', 'proposta', linkst('Link criado', SKIN + ' · para Ana Costa',
    [step('', 'Link criado', 'Hoje, 09:30'), step('w', 'Falta mandar para o cliente', 'Compartilhe ou copie'), step('n', 'Esperando a resposta', 'Ela aparece aqui e na ficha de Ana')],
    [btn('Compartilhar link', 'pri', 'share', tp=True), btn('Desativar link', 'des')], foot='O link vale por 30 dias e aceita uma resposta.'),
  'Compartilhar abre as opções do iPhone. Copiar fica ao lado do endereço.')

S(1, 'sair', 'Sair no meio', 'nova', lista(rtp=False, tpd=True, extra=toast('Rascunho guardado')),
  'O X fecha sem perguntar e o rascunho fica na lista. Hoje a única saída é descartar tudo.')
S(1, 'rascunho', 'Voltar a um rascunho', 'nova', lista(rtp=False, extra=dim() + menu([('Continuar', 'pen', 'tp'), ('Descartar rascunho', 'trash', 'des')], 'left:66px;top:464px;width:270px')),
  'Tocar no rascunho abre Montar onde parou. Segurar mostra este menu. Só descartar pergunta antes.')

S(1, 'sem_perg', 'Formulário sem perguntas', 'nova', phone(ST, nav('Montar', 'x', '<span class="tb go off">Salvar</span>', sub='Rascunho salvo'), body(
    fld('Retorno de 30 dias', 'Título'),
    sec('Perguntas'),
    note_card('alert', 'Falta pelo menos uma pergunta', 'Sem perguntas não dá para testar, salvar nem enviar. O rascunho fica guardado.', 'a'),
    btn('Adicionar pergunta', 'pri', 'plus', tp=True),
    btn('Usar um modelo', 'link'),
)), 'Hoje ele é salvo e some da lista de envio, sem explicação.')

S(1, 'sem_net', 'Criar link sem internet', 'proposta', conferir(note_card('wifi', 'Sem conexão', 'Nada foi enviado. Ao tentar de novo, é o mesmo link, sem repetir.', 'a'), b=btn('Tentar de novo', 'pri', 'refresh')),
  'Cliente e formulário continuam escolhidos. Hoje cada tentativa pode criar um link a mais no servidor.')
S(1, 'falta', 'Falta algo antes de enviar', 'proposta', conferir(note_card('alert', 'Sua página ainda não está no ar', 'Os links de formulário abrem nela.', 'a', 'Abrir Página de agendamento'), b=btn('Criar link', 'off')),
  'Hoje é só uma linha de texto, sem botão. Vale também para o formulário de saúde não configurado.')
