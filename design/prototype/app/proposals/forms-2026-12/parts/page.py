# -*- coding: utf-8 -*-
import os, re, base64, html as H
from kit import *
import json
import p01, p02, p05, p07, p09, p10, p13, p20
import taps
ORDER = [9, 10, 14, 8, 1, 2, 3, 4, 5, 6, 7, 11, 12, 13, 20]   # the routine first; the numbers are addresses, not the reading order

IMG = {'more-clients': 'promax-more-clients-light-pt-BR.jpg', 'library': 'promax-library-light-pt-BR.jpg', 'builder': 'promax-builder-light-pt-BR.jpg', 'preview': 'promax-preview-light-pt-BR.jpg',
       'record-client': 'promax-record-client-light-pt-BR.jpg', 'field-editor': 'promax-field-editor-light-pt-BR.jpg', 'saved-answers': 'promax-saved-answers-light-pt-BR.jpg',
       'visit-1': 'pt-BR-default-light-1-form-top.jpg', 'visit-4': 'pt-BR-default-light-4-close.jpg'}
TAG = {'hoje': 'warn', 'proposta': '', 'nova': '', 'não muda': 'same', 'iphone': 'same'}
def img(here, k):
    return 'data:image/jpeg;base64,' + base64.b64encode(open(os.path.join(here, 'img', IMG[k]), 'rb').read()).decode()
def links():
    nxt, frm = {}, {}
    for n, p in PATHS.items():
        for lb, c in p['chains']:
            for a, b in zip(c, c[1:]):
                if SCREENS[a]['num'] == n: nxt.setdefault(a, b)
    for n, p in PATHS.items():
        for lb, c in p['chains']:
            for a, b in zip(c, c[1:]): nxt.setdefault(a, b)
    for n, p in PATHS.items():
        for f_, items in p['branches'].items():
            for why, k in items: frm.setdefault(k, f_)
    return nxt, frm
def fig(here, k, nxt, frm):
    s = SCREENS[k]; c = s['code']
    inner = taps.board(k, shot(img(here, s['html'][4:]), f"Captura de hoje: {s['title']}") if s['html'].startswith('IMG:') else s['html'])
    x = ''
    if k in nxt: x = f'<p class="nx">Depois: {ref(nxt[k])}</p>'
    elif k in frm and SCREENS[k]['num'] != 13: x = f'<p class="nx">Sai de: {ref(frm[k])}</p>'
    return (f'<figure class="board" id="t{c}" data-tag="{s["tag"]}"><figcaption><span class="code">{c}</span><span class="bt">{s["title"]}</span><span class="{cls("tag", TAG[s["tag"]])}">{s["tag"]}</span></figcaption>'
            f'<div class="frame">{inner}</div><p class="note">{s["note"]}</p>{x}</figure>')
def mapa():
    out = ''
    for n in ORDER:
        p = PATHS[n]
        ols, used = '', set()
        for lb, c in p['chains']:
          li = ''
          for k in c:
            s = SCREENS[k]
            br = '' if k in used else ''.join(f'<a class="mb" href="#t{code(b)}"><b>{code(b)}</b>{why}</a>' for why, b in p['branches'].get(k, []))
            used.add(k)
            li += f'<li><div class="mcol"><a class="{cls("ms", "same" if s["tag"] in ("não muda", "iphone") else "")}" href="#t{s["code"]}"><b>{s["code"]}</b>{s["title"]}</a>{br}</div></li>'
          ols += (f'<p class="mlb">{lb}</p>' if lb else '') + f'<ol class="mch">{li}</ol>'
        out += f'<div class="mrow"><a href="#{p["key"]}"><b>{n}</b>{p["title"]}</a>{ols}</div>'
    return out
R = lambda *ks: ' '.join(ref(k) for k in ks)
SEM = '<b>Sem tela:</b> '

def momentos():
    rows = [('Antes de atender', '10 segundos', 'Só lê: o que importa sobre Marina e como foi a última vez', R('a_home', 'a_visita', 'f_topo')),
            ('Depois de atender', '30 segundos', 'Toca em opções prontas e finaliza', R('r_topo', 'r_campos', 'r_salvo')),
            ('Quase nunca', 'quando quiser', 'Muda o que o app pergunta', R('pers_info', 'pers_reg'))]
    t = '<div class="tw"><table><thead><tr><th>Momento</th><th>Tempo (meta, ainda não medida)</th><th>O que você faz</th><th>Telas</th></tr></thead><tbody>' + ''.join(f'<tr><td><b>{a}</b></td><td>{b}</td><td>{c}</td><td>{d}</td></tr>' for a, b, c, d in rows) + '</tbody></table></div>'
    regras = [('Nada para configurar no começo.', 'Os campos já vêm prontos para a sua profissão, como hoje. ' + R('f_vazia')), ('Um lugar só para anotar.', '"Registrar atendimento". O app guarda na data. ' + R('r_topo', 'f_hist')),
              ('O que vale sempre: um toque.', '"Lembrar sempre" guarda em Sobre Marina e aparece antes de todo atendimento. ' + R('r_lembrado', 'f_sobre2', 'a_visita')),
              ('Campo novo nasce onde faz falta.', 'Criado no atendimento, aparece nos próximos. Criado na ficha, vale sempre. O app não pergunta nada. ' + R('r_novo', 'f_novo')),
              ('A tela em Mais é opcional.', 'Chama "O que anotar". ' + R('pers_info'))]
    return t + '<ol class="changes" style="margin-top:14px">' + ''.join(f'<li><b>{i}. {a}</b>{b}</li>' for i, (a, b) in enumerate(regras, 1)) + '</ol>'

def nomes():
    big = (f'<div class="nm"><div class="nbig"><b>{W["ficha"]}</b><span>a pasta com tudo sobre a pessoa</span><div class="nin">'
      f'<div><b>Histórico</b>Os atendimentos, um por data, com respostas e check-ins.<em>Ícone de calendário</em></div>'
      f'<div><b>Fotos</b>As fotos, ligadas ao dia.<em>Ícone de foto</em></div>'
      f'<div><b>{W["info"]}</b>O que vale sempre: alergias, preferências, seus campos. O título é "Sobre Marina".<em>Ícone de pessoa</em></div>'
      f'<div><b>Documentos</b>Formulários, consentimentos e exportação.<em>Ícone de documento</em></div></div></div>'
      f'<div class="nout"><b>{W["agendamento"]}</b>O que está marcado. Fica na Agenda.</div>'
      f'<div class="nout"><b>{W["atend"]}</b>O que aconteceu, com o que você anotou. Fica no Histórico.</div>'
      f'<div class="nout"><b>{W["form"]}</b>Sempre o cliente que responde, por um link.</div></div>')
    rows = [(W['agendamento'], 'O que está marcado', 'Você ou o cliente', 'Agenda e Início'), (W['atend'], 'O que aconteceu naquele dia, com o que você anotou', 'Você, em "Registrar atendimento"', 'Histórico, uma linha por data'),
            (W['ficha'], 'A pasta com tudo sobre a pessoa', 'Você e o cliente', 'Clientes, ao abrir um nome'), (W['sobre_m'], 'O que vale sempre', 'Você', 'Aba Sobre, e antes de cada atendimento'),
            (W['sempre'], 'Guarda algo em Sobre Marina, até você tirar', 'Você, com um toque', 'Antes de todo atendimento'), (W['proxima'], 'Vale uma vez, e já existe', 'Você, ao registrar', 'Só antes do próximo atendimento'),
            (W['form'], 'Perguntas que você manda', 'O cliente', 'Na ficha e na página do formulário'), (W['saude'], 'O formulário que vem pronto, grátis', 'O cliente', 'Aba Documentos'),
            (W['personalizar'], 'Mudar o que o app pergunta', 'Você, se quiser', 'Mais'), (W['opcoes'], 'Palavras prontas para tocar', 'Você', 'Ao anotar')]
    t = '<div class="tw"><table><thead><tr><th>Palavra</th><th>O que é</th><th>Quem preenche</th><th>Onde você lê</th></tr></thead><tbody>' + ''.join(f'<tr><td><b>{a}</b></td><td>{b}</td><td>{c}</td><td>{d}</td></tr>' for a, b, c, d in rows) + '</tbody></table></div>'
    ch = [('Ficha e atendimento', W['personalizar'], 'Mais e título da tela'), ('Abas: Ficha do cliente | Atendimento', f'Abas: {W["aba_info"]} | {W["aba_reg"]}', 'O que anotar'), ('Informações (aba)', W['info'], 'Ficha do cliente'), ('O que lembrar', W['sobre_m'], 'Aba Sobre'),
          ('Campo da ficha e Campo do atendimento', 'Novo campo, com o lugar escrito dentro', 'Campos'), ('Atendimento (título da tela)', f'{W["atend"]} · 2 de dez.', 'Detalhes'), ('Atendimento registrado', 'Atendimento salvo', 'Depois de finalizar'), ('Abrir registro', 'Abrir atendimento', 'Depois de finalizar'),
          ('Registro de atendimento', 'Sai. Fica só Atendimento', 'App todo'), ('Ficha de saúde (recebida, enviada)', f'{W["saude"]} (recebido, enviado)', 'App e site'), ('Respostas salvas', W['opcoes'], 'Mais e título da tela'),
          ('Atualizar um campo da ficha', W['sempre'], 'Revisar resposta'), ('Campo atualizado', 'Agora está em Sobre Marina', 'Revisar resposta'), ('Revisão salva', 'Revisão concluída', 'Revisar resposta'), ('Para revisar', W['ver'], 'Clientes, ficha e formulário'), ('Link compartilhado (quando só copiou)', 'Link copiado', 'Enviar formulário')]
    t2 = '<div class="tw"><table><thead><tr><th>Hoje</th><th>Proposta</th><th>Onde</th></tr></thead><tbody>' + ''.join(f'<tr><td><del>{a}</del></td><td><b>{b}</b></td><td>{c}</td></tr>' for a, b, c in ch) + '</tbody></table></div>'
    extra = ('<div class="lists"><div class="box"><h4>Ficam como estão</h4><ul><li><b>Ficha do cliente</b>, <b>Agendamento</b> e <b>Registrar atendimento</b>.</li><li><b>Guardar na ficha</b> (check-in) e <b>Salvar na ficha</b> (reação): aqui é mesmo a ficha inteira.</li></ul></div>'
             '<div class="box"><h4>Onde mora o "Lembrar sempre"</h4><ul><li>Em <b>Observação</b>, que o app já mostra em Importante saber, antes de todo atendimento.</li><li>Novo: cada linha guarda a data. Hoje a observação é um texto só.</li></ul></div>'
             '<div class="box"><h4>"Histórico da ficha"</h4><ul><li>É uma tela antiga, e nenhum botão abre essa tela hoje. Sugiro apagar.</li></ul></div></div>')
    return big + t + '<h3 style="margin:30px 0 0;font-size:21px">O que muda de nome</h3>' + t2 + extra

def prompt_table():
    N = '<b>Não faria:</b> '
    rows = [
     ('2', 'Ver o que existe antes de mexer', 'Telas "hoje" e "não muda" desta página. ' + R('mais_hoje', 'forms_hoje', 'montar_hoje', 'previa_hoje', 'rec_hoje', 'edit_hoje', 'op_hoje')),
     ('3', 'Separar campo, atendimento, formulário, opção e etiqueta', 'Seções Três momentos e Os nomes. ' + R('mais', 'pers_info', 'pers_reg', 'op')),
     ('3', 'Criar campo ou formulário não mexe nos clientes sozinho', R('campo', 'anotar') + ' ' + SEM + 'já é assim.'),
     ('4', 'Mais, ficha e novidades fáceis de achar', R('a_home', 'f_topo', 'mais', 'toque', 'varias', 'clientes', 'pagina', 'respostas')),
     ('4', 'Fotos ligadas ao dia, sem dizer se melhorou', SEM + 'não muda. As comparações mostram só as respostas e os pontos: ' + R('cmp', 'cmp_p')),
     ('5', 'Novo campo no lugar certo, tipo, opções, ordem', R('novo_info', 'pers_info2', 'novo_reg', 'pers_reg2', 'f_novo', 'r_novo', 'edit_campo', 'ordenar_c', 'op_edit')),
     ('5', 'Desligar sem perder o que já foi escrito', R('desligar', 'des_ficha', 'exc_campo')),
     ('5', 'Poucos campos no começo, sem obrigar perguntas', SEM + 'já é assim. ' + R('f_vazia', 'a_primeira')),
     ('5', 'Anotar sem perder nada: sair, ligação, sem internet, falha', R('v_sair', 'r_rasc', 'r_volta', 'r_off', 'r_erro', 'r_falta')),
     ('5', 'O que vale sempre, em um toque', R('r_lembrado', 'r_escrever', 'r_desfeito', 'f_sobre2', 'f_item', 'f_tirado', 'd_lembrar')),
     ('5', 'Salvar um campo sem perder o texto', R('i_enche', 'i_salva', 'i_erro', 'i_sair', 'i_ok')),
     ('5', 'Atendimento salvo, onde ficou e como corrigir', R('r_salvo', 'f_hist', 'd_det', 'd_corr')),
     ('5a', 'Composição de cada tela', R('a_visita', 'r_topo', 'f_sobre', 'mais', 'pers_info', 'lista', 'pagina', 'montar', 'conferir', 'resposta')),
     ('6', 'Página do formulário e lista de respostas', R('pagina', 'respostas')),
     ('6', 'Contagem que falha não vira zero', R('conta_falha')),
     ('6', 'Duplicar, arquivar, restaurar', R('c_menu', 'c_dup', 'c_arq', 'c_lista', 'c_rest')),
     ('6', 'Criar de um modelo ou em branco', R('menu_mais', 'forms_vazio')),
     ('6', 'Busca na lista de formulários', N + 'só ajuda com muitos formulários. Há busca ao escolher o cliente: ' + R('escolher')),
     ('6', 'Carregando a lista', SEM + 'o cinza de espera que o app já usa.'),
     ('7', 'Ordenar perguntas e opções, também sem arrastar', R('ordenar', 'pergunta')),
     ('7', 'Rascunho que não se perde', R('montar', 'sair', 'rascunho')),
     ('7', 'O que falta para enviar; salvar e enviar', R('sem_perg', 'salvo', 'escolher')),
     ('7', 'Pontos e faixas claros, faixa que ninguém alcança', R('faixas', 'faixa_erro', 'pontos')),
     ('7', 'Versão nova não muda resposta antiga', R('c_edit', 'c_v3') + ' Título e descrição continuam sem criar versão.'),
     ('7', 'O texto do formulário não é traduzido sozinho', SEM + 'já é assim. Fica no idioma em que você escreveu. ' + R('r_pag')),
     ('8', 'Testar como cliente e ver o resultado', R('teste_q', 'teste_falta', 'teste_fim')),
     ('8', 'Dois modos de teste separados', N + 'um teste só, com o resultado no fim, é mais fácil.'),
     ('8', 'Ferramentas de teste do Pro para desenvolvimento', SEM + 'ficam como estão.'),
     ('9', 'Enviar a partir do formulário', R('pagina', 'escolher', 'conferir', 'criado')),
     ('9', 'Falta algo antes de enviar', R('falta', 'sem_net', 'sem_pro', 'sem_perg')),
     ('9', 'Criar de novo sem repetir link', R('sem_net', 'ja_tem') + ' ' + SEM + 'o mesmo link vale em cada tentativa.'),
     ('9', 'Estados do link que dizem a verdade', R('criado', 'l_comp', 'l_cop', 'l_resp', 'l_exp', 'l_des', 'l_off', 'l_fim', 'l_corrida') + ' Fechar sem compartilhar continua "Link criado".'),
     ('10', 'Página do cliente na internet', R('w_intro', 'w_q', 'w_falta', 'w_rev', 'w_fim', 'w_net', 'w_ja', 'w_exp', 'w_des')),
     ('10', 'Refazer essa página', N + 'ela já funciona assim. Só confiro teclado, números e leitores de tela.'),
     ('11', 'Revisar, comparar, anotar, concluir', R('resposta', 'pontos', 'cmp', 'cmp_p', 'cmp_0', 'anotar', 'revisada', 'rev_falha')),
     ('11', 'Guardar um dado da resposta', R('campo', 'campo_0', 'campo_novo', 'campo_tipo', 'campo_ok', 'campo_info', 'campo_hist', 'campo_falha')),
     ('11', 'Guardar tudo ou nada', R('campo_falha') + ' ' + SEM + 'os dois passos viram um, por baixo.'),
     ('11', 'Resposta de versão que ainda não está no iPhone', SEM + 'ela espera a versão chegar, como hoje.'),
     ('12', 'Escuro, letra grande, árabe, contraste, leitor de tela', R('d_lista', 'd_pag', 'd_resp', 'd_visita', 'd_salvo', 'a_mais', 'a_pag', 'a_resp', 'a_pers', 'a_visita_g', 'r_mais', 'r_pag', 'r_resp', 'r_pers', 'r_visita') + ' ' + SEM + 'contraste e leitor de tela são testados no fim.'),
     ('12', 'Refazer o topo da ficha do cliente', N + 'você já aprovou. Só entra a última vez: ' + R('f_topo')),
     ('13', 'Ordem do trabalho e provas', 'Seção Ordem e tempo.'),
     ('A', 'Entender os nomes sem explicação', 'Seções Três momentos e Os nomes. ' + R('a_visita', 'r_topo', 'f_sobre', 'f_hist')),
     ('B', 'Criar, preencher e achar um campo', R('f_novo', 'f_novo_ok', 'i_enche', 'i_ok', 'edit_campo')),
     ('C', 'Dois atendimentos com valores diferentes, e corrigir', R('r_campos', 'd_det', 'd_ant', 'd_corr', 'desligar')),
     ('D', 'Do modelo ao link compartilhado', R('menu_mais', 'montar', 'ordenar', 'rascunho', 'teste_q', 'teste_fim', 'salvo', 'escolher', 'criado')),
     ('E', 'Da ficha, criar um formulário e voltar', R('ficha_menu', 'escolher_form', 'criar_volta', 'volta')),
     ('F', 'Uma resposta, duas portas, mesmo estado', R('toque', 'respostas', 'resposta', 'revisada')),
     ('G', 'Criar campo na revisão e vencer uma falha', R('campo_novo', 'campo', 'campo_falha', 'campo_hist')),
     ('H', 'Versão nova e comparação parcial', R('c_v3', 'cmp', 'cmp_p', 'cmp_0')),
     ('I', 'Copiar, expirar, responder, desativar', R('l_cop', 'l_exp', 'l_resp', 'l_off', 'l_fim')),
     ('J', 'Cair e voltar a internet', R('sem_net', 'w_net', 'l_off')),
     ('K', 'Sem Pro, Pro ativo, Pro acabou', R('sem_pro', 'pro_fim', 'pro_pag', 'pro_saude', 'pro_volta') + ' ' + SEM + 'no prazo extra de pagamento, tudo segue aberto.'),
     ('L', 'Cliente responde no navegador', R('w_intro', 'w_q', 'w_rev', 'w_fim') + ' ' + SEM + 'números e lado direito em árabe já existem.'),
     ('M', 'O teste não cria nada de verdade', R('teste_q', 'teste_fim') + ' ' + SEM + 'as respostas do teste somem ao sair.'),
     ('N', 'Duplicar, arquivar, restaurar', R('c_dup', 'c_arq', 'c_rest')),
     ('O', 'Sair da conta, bloquear, fechar o app', R('rascunho') + ' ' + SEM + 'o rascunho é só da sua conta e fica no iPhone.'),
     ('P', 'Conferir nos idiomas', R('r_mais', 'r_pag', 'r_resp', 'r_pers', 'r_visita') + ' ' + SEM + 'os 14 idiomas passam pelas capturas no fim.'),
    ]
    return '<div class="tw"><table><thead><tr><th>Parte</th><th>O que o prompt pede</th><th>Onde está</th></tr></thead><tbody>' + ''.join(f'<tr><td><b>{a}</b></td><td>{b}</td><td>{c}</td></tr>' for a, b, c in rows) + '</tbody></table></div>'

def render(here):
    nxt, frm = links()
    css = open(os.path.join(here, 'parts', 'base.css')).read() + open(os.path.join(here, 'parts', 'more.css')).read()
    n = len(SCREENS)
    o = ['<title>Fichas, atendimentos e formulários</title>\n<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">\n<meta name="claude:viewport-fit-sides" content="cover">\n<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,600&family=DM+Sans:wght@400;500;600;700&display=swap">\n<style>' + css + '</style>', sprite(),
         '<main class="wrap"><section id="s-topo"><h1>Fichas, atendimentos e formulários</h1>',
         f'<p class="lede">Todos os caminhos das propostas, do primeiro toque ao fim, com os erros no meio do caminho. São {n} telas, conferidas no código de hoje. Cada uma tem um código: é só dizer "muda a {code("links")}". Nada foi feito no app ainda.</p></section>'.replace('Nada foi feito no app ainda', 'Nada mudou no app ainda'),
         '<section id="s-mom"><h2 id="momentos">Três momentos</h2><p class="sub">No dia a dia você só encontra dois: Antes, para ler, e Depois, para anotar. A ficha do cliente é a pasta com tudo.</p>', momentos(), '</section>',
         '<section id="s-nomes"><h2 id="nomes">Os nomes</h2><p class="sub">Uma palavra para cada coisa.</p>', nomes(), '</section>',
         '<section id="s-mapa"><h2 id="mapa">Mapa dos caminhos</h2><p class="sub">Siga as setas. Embaixo de cada passo estão os desvios: erro, sem internet, cancelar. Toque num código para ir à tela. O número é só o endereço: a ordem é a da rotina.</p>',
         '<div class="lg"><span><b class="code">1A</b> código da tela</span><span><span class="tag warn">hoje</span> captura real</span><span><span class="tag">proposta</span> tela que muda</span><span><span class="tag">nova</span> tela que não existe</span><span><span class="tag same">não muda</span> já é assim</span><span><i class="tpk"></i> contorno: onde tocar</span></div>', mapa(), '</section>']
    for num in ORDER:
        p = PATHS[num]
        o.append(f'<section id="s-{p["key"]}"><h2 id="{p["key"]}"><span class="no">{num}</span> {p["title"]}</h2><p class="sub">{p["intro"]}</p><div class="grid">' + ''.join(fig(here, k, nxt, frm) for k in p['screens']) + '</div></section>')
    o.append('<section id="s-prompt"><h2>O que o prompt pede e onde está</h2><p class="sub">Números são as partes do prompt. Letras são os caminhos de teste, de A a P.</p>' + prompt_table() + '</section>')
    o.append('<section id="s-fim"><h2>O que penso do prompt</h2><p class="sub">Ele acerta quase tudo. Estes são os pontos em que eu faria diferente.</p><div class="lists">'
      '<div class="box"><h4>Corrijo junto, sem mudar tela</h4><ul><li><b>Guardar em dois passos.</b> Se o segundo falhar, o dado muda e o app diz que não. Vira um passo só.</li><li><b>Link repetido.</b> Se a internet cair ao criar, pode sobrar um link perdido no servidor.</li>'
      f'<li><b>Aviso que leva ao lugar errado.</b> Tocar no aviso do servidor abre Alertas, onde a resposta não está. Vai abrir a ficha ({R("toque")}).</li><li><b>Duas telas do Pro.</b> Fica uma só ({R("sem_pro")}).</li><li><b>"Paciente".</b> Os formulários passam a usar a palavra que você escolheu para os seus clientes.</li><li><b>Arquivar e duplicar.</b> Hoje um formulário não pode ser apagado, arquivado nem copiado.</li></ul></div>'
      '<div class="box"><h4>Eu não faria</h4><ul><li><b>Dois modos de teste separados.</b> Um teste só, com o resultado no fim, é mais fácil.</li><li><b>Refazer a página do cliente na internet.</b> Ela já funciona assim. Só confiro.</li><li><b>Refazer o topo da ficha do cliente.</b> Você já aprovou. Só entra a última vez.</li><li><b>Busca na lista de formulários.</b> Só faz sentido com muitos.</li><li><b>Atalho do atendimento salvo para os detalhes.</b> O prompt diz que falta, mas já existe.</li></ul></div>'
      f'<div class="box"><h4>Só preciso do seu sim em seis escolhas</h4><ol><li><b>Dois nomes que faltam:</b> "O que anotar" em Mais e "Sobre" no lugar de Informações ({R("pers_info")} {R("f_sobre")}). Recomendo. São cerca de 90 textos em português e parecido nos outros idiomas. O árabe pode ser uma etapa à parte.</li>'
      f'<li><b>Tocar num formulário abre a página dele,</b> e não a tela de montar ({R("pagina")}). Recomendo.</li><li><b>"Testar" substitui a prévia</b> ({R("teste_q")}). Recomendo.</li><li><b>Resposta que chega enquanto o link está sendo desativado:</b> guardar e mostrar, em vez de perder ({R("l_corrida")}). Recomendo.</li><li><b>Desligar campos sobre o cliente,</b> em vez de só excluir ({R("desligar")}). Recomendo.</li><li><b>"Lembrar sempre" guarda em Observação, com a data</b> ({R("r_lembrado")} {R("f_item")}). Recomendo.</li></ol></div></div>'
      '<h2>Ordem e tempo</h2><p class="sub">Só começa depois que as fotos novas entrarem no app. São 15 a 18 horas de trabalho, já com a troca das palavras nos 14 idiomas. O árabe pode ser uma etapa à parte. O servidor e a página do cliente mudam só nas palavras.</p>'
      '<div class="tw nw"><table><thead><tr><th>Parte</th><th>O que entrega</th><th>Estimativa</th></tr></thead><tbody>'
      '<tr><td><b>1. Confiança</b></td><td>Salvar sem perder, link que diz a verdade, contagem certa, guardar em Sobre num passo só, aviso que abre a ficha</td><td>2 a 3 h</td></tr><tr><td><b>2. Lista, página e envio</b></td><td>Página do formulário, respostas, links, escolher cliente, duplicar e arquivar</td><td>3 a 4 h</td></tr><tr><td><b>3. Montar e testar</b></td><td>Ordenar, rascunho, teste com resultado</td><td>3 a 4 h</td></tr><tr><td><b>4. Campos e resposta</b></td><td>Novo campo pelas três portas, lembrar uma resposta, O que anotar</td><td>2 a 3 h</td></tr><tr><td><b>5. Antes e Depois</b></td><td>Resumo no Início, no agendamento e na ficha; Sobre no topo do formulário; Lembrar sempre com data e desfazer</td><td>3 a 4 h</td></tr><tr><td><b>6. Fechar</b></td><td>Nomes nos 14 idiomas, capturas, acessibilidade, correções, instalar nos dois iPhones</td><td>5 a 6 h</td></tr></tbody></table></div>'
      '<p class="note">As partes 1 a 5 andam juntas, por isso o total é menor que a soma. Os textos daqui são rascunho: passam pelo redator e pelos tradutores antes de entrar no app.</p></section></main>')
    doc = '\n'.join(o)
    def lab(mt):
        t = mt.group(0); hs = re.findall(r'<th>(.*?)</th>', t)
        def tr(r):
            it = iter(hs)
            return re.sub(r'<td>', lambda _: f'<td data-l="{next(it)}">', r.group(0))
        return re.sub(r'<tr><td>.*?</tr>', tr, t, flags=re.S)
    return re.sub(r'<table>.*?</table>', lab, doc, flags=re.S)

def check(here):
    from words import OLD
    bad = []
    reach = set()
    for p in PATHS.values():
        steps = {k for _, c in p['chains'] for k in c}
        reach |= steps
        for f_, it in p['branches'].items():
            if f_ not in steps: bad.append(f'branch from {f_} not in chain of {p["num"]}')
            reach |= {k for _, k in it}
    for k in SCREENS:
        if k not in reach: bad.append('not in map: ' + k + ' ' + code(k))
    for k in reach:
        if k not in SCREENS: bad.append('map points to missing ' + k)
    doc = open(os.path.join(here, 'index.html'), encoding='utf-8').read()
    ids = set(re.findall(r'id="([^"]+)"', doc))
    for hr in set(re.findall(r'href="#([^"]+)"', doc)):
        if hr.startswith('i-'): continue
        if hr not in ids: bad.append('dead link #' + hr)
    from words import GONE
    for k, s in SCREENS.items():
        if s['html'].startswith('IMG:'): continue
        vis = H.unescape(re.sub(r'<(?!<)[^>]+>', '|', s['html']))
        for w in GONE:
            if w in vis: bad.append(f'{s["code"]} old example: {w}')
    for k, s in SCREENS.items():
        if s['tag'] not in ('proposta', 'nova'): continue
        t = re.sub(r'<[^>]+>', ' ', s['html']); t = H.unescape(t)
        tt = t.replace('O que foi feito', '')
        for w in OLD:
            if w == 'a cliente':
                if re.search(r'\ba cliente', tt): bad.append(f'{s["code"]} old word: {w}')
            elif w in tt: bad.append(f'{s["code"]} old word: {w}')
    bad += taps.check(here)
    text = H.unescape(re.sub(r'<[^>]+>', ' ', re.sub(r'<style>.*?</style>', '', doc, flags=re.S)))
    if '—' in text: bad.append('em dash on the page')
    from collections import Counter
    print(len(SCREENS), 'screens', dict(Counter(s['tag'] for s in SCREENS.values())), {n: len(p['screens']) for n, p in PATHS.items()}, round(len(doc)/1024), 'KB')
    print('CHECK', 'OK' if not bad else '\n'.join(bad))
