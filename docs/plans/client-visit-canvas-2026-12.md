# Client and visit canvas (2026-12)

> **Approved by the owner, 2026-12-10:** every section, the corrections, and the 10 decisions as recommended.

Canvas: `design/prototype/cliente-atendimento-2026-12/index.html` (branch `design/client-visit-canvas`). Source inventory: `docs/plans/client-visit-inventory-2026-12.md`. Base and rules: `design/prototype/mais-2026-12` (MR-R1..R11, approved 2026-12-10).

"Today" boards are read from the code at b2843efa7 (no device capture in this pass). UI copy on the boards is a pt-BR draft: the copywriter and translator passes come before any build, in all 14 localizations.

How to read it: index shaped like the client record (status pills, jump links), a summary table, then one section per place in app order. The proposal shows by default; "Ver como é hoje" (per section and global) shows the today boards. Filters: Tudo / Só o que muda / Só o que juntou-saiu / Só correções. URL options: `?only=s-<key>`, `?hoje=1`, `?filtro=muda|junta|corrige`. Map, decisions, words and impacts are collapsed at the end (`#fim`).

Corrections are not new decisions: the app differs from an approved canvas (formularios-fluxos-2026-12, approved 2026-12-08) and must be fixed. They are drawn as copies of the approved boards with a "Corrigir" note: A23a, F7 (as a native menu per MR-R5, "Do seu papel" on top), F13, F16, W9 (waits for D253).

Checks (headless Chrome, 1600 px and 390 px): no duplicate ids, every `#` link and every More link resolves, no flow-map box without a board, nothing past a phone's side edges, no page-wide overflow at 390 px (wide tables scroll inside themselves), filters and today toggles work. Text under the tab bar or bottom bar is left only where it is scroll content (CV-FO1, CV-DU1, and the copied A23a).

Placement note: the Register visit form sits under "Durante" (the owner calls it the screen that opens during the visit); dictation, Saved, details and reactions sit under "Depois".

## Sections

| Section | Status | Boards (proposal / today / pointer or correction) |
|---|---|---|
| s-regras: As regras desta área | Muda · 21 rules | rule table + I1–I24 table |
| s-clientes: Lista, novo cliente, editar | Muda · 3 telas | 4 / 2 / 1 |
| s-topo: Topo da ficha e menu ⋯ | Muda · 3 telas | 7 / 1 / 1 |
| s-sobre: Sobre | Muda · 5 telas | 7 / 1 / 1 |
| s-historico: Histórico | Muda · 2 telas | 3 / 1 / 1 |
| s-fotos: Fotos | Muda · 2 telas | 3 / 1 / 1 |
| s-documentos: Documentos | Muda · 6 telas · Corrigir: A23a, F7 | 8 / 2 / 3 |
| s-resposta: A resposta da cliente | Junta: 2 páginas em 1 · Corrigir: F16 | 4 / 2 / 1 |
| s-novoag: Novo agendamento (pela profissional) | Muda · 5 telas | 12 / 2 / 0 |
| s-antes: Antes: o agendamento | Junta: 3 blocos em 1 · Corrigir: F13 | 4 / 1 / 1 |
| s-durante: Durante: Registrar atendimento e modo cliente | Muda · 4 telas | 5 / 1 / 1 |
| s-depois: Depois: ditar, salvo, detalhes, reação | Muda · 10 telas | 13 / 3 / 1 |
| s-enviar: Para enviar e retornos | Junta: um envio só | 2 / 1 / 1 |
| s-link: Páginas do link | Muda · 2 páginas · Corrigir: W9 (espera D253) | 2 / 1 / 2 |
| s-copia: Cópia e portal | Igual · ponteiros | 0 / 0 / 2 |
| s-entradas: Agenda, Início e Alertas | Muda · 2 telas | 3 / 1 / 1 |
| s-notas: Onde ela anota sobre a cliente | Muda · 15 campos, 1 jeito | 15 / 1 / 1 |
| s-conexoes: Conexões | Muda · 1 tela, 3 mapas | 1 / 0 / 3 |
| s-anotar: O que anotar (em Mais) | Igual · ponteiro | 0 / 0 / 2 |

Total: 138 boards.

### s-clientes: Lista, novo cliente, editar

Path: Clientes › lista · + Novo cliente · Ficha › ⋯ › Editar. Status: Muda · 3 telas.

- "Salvar" no canto, apagado até ela mudar algo; "Salvar e agendar" segue embaixo, a única tarefa com resultado (I1).
- Nome faltando: erro embaixo do campo; falha ao salvar: um aviso só, nunca alerta do sistema (I2), também em Juntar e Apagar dados.
- Alergias já no cadastro (relacionado num lugar só); "Exportar dados" vira a linha que leva a Documentos › Exportar ficha (I13).

Boards: CV-CL1 (proposal): Clientes: a lista; CV-CL2 (proposal): Novo cliente; CV-CL3 (proposal): Novo cliente: falta o nome, e falhou; CV-CL4 (proposal): Editar cliente; CV-CL2h (today): Novo cliente hoje; CV-CL4h (today): Editar cliente hoje; CV-CLp (pointer): Já aprovado: importar, etiquetas, escolher cliente.

### s-topo: Topo da ficha e menu ⋯

Path: Clientes › (cliente) · ou o nome dela na Agenda, Início e Alertas. Status: Muda · 3 telas.

- No máximo dois avisos sob a capa: alergia primeiro, depois um só "Para ver"; o cartão do formulário de saúde e a foto nova esperam a vez (I20, D161).
- Um verbo por ação: "Agendar" no botão redondo e no menu (I14); "Exportar ficha" no menu é só um atalho para Documentos (I13).
- "Não dá para ligar daqui" vira uma linha de ação, não alerta (I2). Capa, ações e abas: como aprovado (ficha, ficha-abas).

Boards: CV-TP1 (proposal): A ficha: o topo; CV-TP2 (proposal): Primeira vez: logo depois de cadastrar; CV-TP3 (proposal): Menu ⋯; CV-TP4 (proposal): Carregando; CV-TP5 (proposal): No claro; CV-TP6 (proposal): Em árabe (da direita para a esquerda); CV-TP7 (proposal): Não dá para ligar daqui; CV-TP1h (today): O topo hoje; CV-TPp (pointer): Já aprovado: capa, abas, foto.

### s-sobre: Sobre

Path: Clientes › (cliente) › Sobre. Status: Muda · 5 telas. Veio de: Conhecimento da cliente (as quatro listas numa página empurrada) e a folha "Sobre a cliente" do agendamento (AboutClientSheet, sai).

- Cada linha de Sobre abre a sua própria folha, na névoa dela, com "Salvar" no canto; nada empurra nem esconde as abas (I5).
- "Adicionar" abre um menu nativo do que ainda está vazio + "Novo campo" (MR-R5, I4); telefone e e-mail abrem Ligar, Mensagem, Copiar (I15).
- Os grupos "Importante saber" e "O que lembrar" e o link "Ajustar esta ficha" vêm de MR-O10 (Mais, itens 19–26, aprovados em 10/12).

Boards: CV-SO1 (proposal): Sobre; CV-SO2 (proposal): Adicionar em Sobre: menu nativo; CV-SO3 (proposal): Alergias (folha); CV-SO4 (proposal): Alergias: falhou ao salvar; CV-SO5 (proposal): Contato: a linha abre; CV-SO6 (proposal): Sobre com texto grande; CV-SO7 (proposal): Plano de tratamento; CV-SO3h (today): As quatro listas hoje; CV-SOp (pointer): Já aprovado: nota, campo, novo campo.

### s-historico: Histórico

Path: Clientes › (cliente) › Histórico. Status: Muda · 2 telas.

- A linha de cancelado ou faltou abre o agendamento, com Remarcar e Mensagem (I15).
- Um rascunho abre onde termina: o Registrar atendimento, não os detalhes (I19).
- Organizar fotos salva a cada escolha e fecha com o fechar do sistema (MR-R4). O histórico 4.7 (só DEBUG) sai.

Boards: CV-HI1 (proposal): Histórico; CV-HI2 (proposal): Cancelado: abre o agendamento; CV-HI3 (proposal): Organizar fotos; CV-HI1h (today): Histórico hoje; CV-HIs (pointer): Sai: o histórico 4.7.

### s-fotos: Fotos

Path: Clientes › (cliente) › Fotos. Status: Muda · 2 telas.

- O que ela autorizou de uso de imagem aparece num lugar: no topo das Fotos e no "quem pode ver" do visualizador (D227).
- "Adicionar" num atendimento salvo abre a câmera nesse atendimento, não o formulário inteiro (I21).
- Câmera, comparar e post ficam como aprovados (camera-2026-12).

Boards: CV-FO1 (proposal): Fotos; CV-FO2 (proposal): Visualizador: quem pode ver; CV-FO3 (proposal): Adicionar foto num atendimento salvo; CV-FO3h (today): Adicionar foto hoje; CV-FOp (pointer): Já aprovado: câmera, comparar, post.

### s-documentos: Documentos

Path: Clientes › (cliente) › Documentos. Status: Muda · 6 telas; corrections: A23a, F7. Veio de: a linha de revisão do formulário de saúde (entra na linha dele) e as três portas de Exportar (a casa é aqui).

- Duas partes como A23a: "Esperando a cliente" com Lembrar na linha, e "Guardados" com o Filtro; o que chegou fica marcado no lugar (I16).
- "Adicionar" no canto abre o menu nativo de F7 com "Do seu papel" (Apple Intelligence) em cima (MR-R5 vence a folha de F7).
- Arquivo, teste de alergia e papel assinado: Salvar no canto e escolhas em lista com check, não cápsulas (I1, I8); carregando com a forma da lista (I7).

Boards: A23a (correction): Documentos; F7 (correction): Adicionar; CV-DO1 (proposal): Documentos; CV-DO2 (proposal): Adicionar: menu nativo; CV-DO3 (proposal): Documentos: vazio; CV-DO4 (proposal): Carregando e "não abriu"; CV-DO5 (proposal): Arquivo (folha); CV-DO6 (proposal): Teste de alergia (folha); CV-DO7 (proposal): Cópia assinada; CV-DO8 (proposal): Exportar ficha (a casa); CV-DO1h (today): Documentos hoje; CV-DO5h (today): Arquivo hoje; CV-DOp (pointer): Já aprovado: enviar, estado do link, adicionar.

### s-resposta: A resposta da cliente

Path: Documentos ou Alertas › Respostas para revisar › (resposta). Status: Junta: 2 páginas em 1; corrections: F16. Veio de: a página do formulário de saúde (saude-resposta, D173) e a revisão dos formulários dela (q6). "Lembrar sempre" das respostas junta com o do atendimento.

- Uma página para toda resposta (F16): alergias que ela anotou em cima, "Mudou desde a última vez", as respostas dobradas, a sua parte (I10).
- "Guardar na ficha" é uma folha só, igual vindo de uma resposta ou de um atendimento (I11).
- Falha ao salvar a nota: aviso nível 3, não alerta (I2); a página inteira que não abre é a arte da marca (I3).

Boards: F16 (correction): Revisar respostas; CV-RE1 (proposal): A resposta: formulário de saúde; CV-RE2 (proposal): A resposta: um formulário seu; CV-RE3 (proposal): Guardar na ficha (uma folha só); CV-RE4 (proposal): Não abriu; CV-RE1h (today): Formulário de saúde hoje; CV-RE3h (today): "Lembrar sempre" de uma resposta hoje.

### s-novoag: Novo agendamento (pela profissional)

Path: Agenda › + · ou Ficha › Agendar · ou Novo cliente › Salvar e agendar. Status: Muda · 5 telas. Veio de: a "Nota privada" que hoje só existe em Editar agendamento (passa a nascer aqui) e o "Importante saber" da cliente, lido no lugar.

- "Agendar" no canto (some o "Confirmar agendamento" embaixo); tocar com algo faltando mostra o que falta, no lugar (regra "para quem é nova em apps").
- Escolhas em lista com check: Recentes vira as primeiras linhas da lista de clientes, não cápsulas; "Adicionar" no canto abre a mesmo Novo cliente (CV-CL2) e volta com ela escolhida.
- Novo: "Nota para este atendimento" (opcional), com a linha "Aparece em: Antes de começar"; a mensagem de confirmação com a prévia viva do texto.

Boards: CV-NA1 (proposal): Novo agendamento; CV-NA2 (proposal): Escolher a cliente; CV-NA3 (proposal): Falta o horário; CV-NA4 (proposal): Horário ocupado ou em cima de outro; CV-NA5 (proposal): Agendado: avisar a cliente; CV-NA6 (proposal): Sem serviços, e não abriu; CV-NA7 (proposal): Cancelar com escolhas feitas; CV-NA8 (proposal): Editar agendamento e Remarcar; CV-NA9 (proposal): Carregando; CV-NA10 (proposal): Com texto grande; CV-NA11 (proposal): Em árabe (da direita para a esquerda); CV-NA12 (proposal): No claro; CV-NA1h (today): Novo agendamento hoje; CV-NA5h (today): Agendado hoje.

### s-antes: Antes: o agendamento

Path: Agenda › (agendamento) · Início › o cartão. Status: Junta: 3 blocos em 1; corrections: F13. Veio de: o resumo (BeforeVisitCard + "Ver tudo" em AboutClientSheet, que sai), a linha "Antes de começar" e o cartão de cuidados.

- Um cartão "Antes de começar" (F13): importante saber, a nota deste atendimento, o formulário de saúde, o consentimento sugerido, o teste (I9).
- O formulário de saúde tem uma forma só: linha com o estado e um botão, igual aqui, no Registrar e em Documentos (CV-R6).
- "Ver tudo" abre o Sobre da ficha (AboutClientSheet sai, I22); falha ao salvar vira aviso nível 3 (I2).

Boards: F13 (correction): Antes de começar; CV-AN1 (proposal): Primeira visita; CV-AN2 (proposal): Cliente que volta: hora de atualizar; CV-AN3 (proposal): Tudo em dia; CV-AN4 (proposal): Não salvou; CV-AN1h (today): O agendamento hoje.

### s-durante: Durante: Registrar atendimento e modo cliente

Path: Agendamento › Registrar atendimento (a partir de 1 h antes) · Ficha › Registrar · Documentos › Preencher aqui. Status: Muda · 4 telas. Veio de: "Ditar", que hoje é um link entre os de foto, vai para o canto da barra.

- O Registrar fica como aprovado (r2 q1, registrar-compacto); muda a porta de Ditar (canto da barra) e entram "Ajustar esta ficha" e "palavra nova" de Mais (19–26).
- As folhas pequenas (serviço, plano, escrever) na névoa dela e fechadas com o fechar do sistema: salvam a cada toque (I6, I17).
- Modo cliente: como aprovado (F9b–F9h); um quadro em árabe, porque a cliente pode ler da direita para a esquerda.

Boards: CV-DU1 (proposal): Registrar atendimento; CV-DU2 (proposal): Uma palavra nova, só desta vez; CV-DU3 (proposal): Serviço (folha); CV-DU4 (proposal): Página de escrever; CV-DU2h (today): Palavra nova hoje; CV-MC2 (proposal): Modo cliente em árabe; CV-DUp (pointer): Já aprovado: registrar, câmera, modo cliente.

### s-depois: Depois: ditar, salvo, detalhes, reação

Path: Registrar › Ditar · Registrar › Concluir › Salvo · Histórico › (atendimento). Status: Muda · 10 telas. Veio de: o ditado (Ouvindo, Organizando, Confira o que entendi), que nenhum canvas novo tinha desenhado; "Lembrar sempre" junta com Guardar na ficha (CV-RE3).

- Ditar: as palavras aparecem enquanto ela fala; o botão de baixo nunca muda de nome, nem quando falha (o "Tentar de novo" fica no aviso).
- "Confira o que entendi": uma linha por campo com um check (marcado = usar); o que já estava preenchido mostra antes → agora; palavra nova = só desta vez (MR-C16), não é jogada fora.
- Detalhes: as linhas de documento abrem, "Adicionar" no canto de Fotos e de "Depois do atendimento"; reação, correção e dia com Salvar no canto (I1, I4, I15).

Boards: CV-DT1 (proposal): A porta: Ditar; CV-DT2 (proposal): Ouvindo; CV-DT3 (proposal): Ouvindo: já tem bastante, ou nada ouvido; CV-DT4 (proposal): Organizando; CV-DT5 (proposal): Organizando: não deu; CV-DT6 (proposal): Confira o que entendi; CV-DT7 (proposal): Confira: não usou nada; CV-DT8 (proposal): Confira com texto grande; CV-DT9 (proposal): De volta ao atendimento; CV-DT1h (today): Ditar hoje; CV-DT6h (today): Confira hoje; CV-DP1 (pointer): Salvo: o que vem depois; CV-DP2 (proposal): Detalhes do atendimento; CV-DP3 (proposal): Registrar reação (folha); CV-DP4 (proposal): Reação: detalhe; CV-DP5 (proposal): Correção, e o dia do atendimento; CV-DP2h (today): Detalhes hoje.

### s-enviar: Para enviar e retornos

Path: Salvo › próximos passos · Alertas › Para enviar · Ficha › Enviar formulário. Status: Junta: um envio só. Veio de: o cartão A30 que mandava o formulário de saúde pela folha de Mensagem.

- Tudo o que vai para a cliente sai pela mesma folha Enviar (F8a): ela marca o quê e a conversa dela abre com o texto pronto (I12, D220, D250).
- A folha de Mensagem fica só para palavras (respostas rápidas).
- Para enviar, cuidados pós, fotos de acompanhamento e retornos: como aprovado (fila-envio, F14, F15).

Boards: CV-PE1 (proposal): Enviar (a folha única); CV-PE2 (proposal): Sem conexão, ou sem WhatsApp; CV-PE1h (today): Formulário de saúde pelo cartão hoje; CV-PEp (pointer): Já aprovado: fila, cuidados, retornos.

### s-link: Páginas do link

Path: (link no WhatsApp) › bellohub.app. Status: Muda · 2 páginas; corrections: W9 (espera D253).

- W1–W8 e W10 como aprovados (formulários e fluxos) e a foto da cliente (foto-cliente).
- O check-in e "Meus dados" entram no desenho das páginas do link (não eram redesenhados desde clientes-2026-11).
- W9 (respostas de antes já preenchidas) está aprovado no canvas mas D253 pede a decisão do dono (privacidade): Para decidir 7.

Boards: W9 (correction): Ficha de saúde (link); CV-LK1 (proposal): Check-in depois da visita; CV-LK2 (proposal): Meus dados; CV-LK1h (today): Check-in hoje; CV-LKp (pointer): Já aprovado: as páginas do link.

### s-copia: Cópia e portal

Path: Depois de assinar › Salvar uma cópia · links antigos. Status: Igual · ponteiros.

- A cópia da cliente (W7f, W7g, D255): feita no celular dela, como aprovado.
- O portal e "remarcar" pelo portal ficam escondidos (D62-5): fora deste canvas.

Boards: CV-CPp (pointer): Já aprovado: a cópia da cliente; CV-CPs (pointer): Fica escondido: portal e remarcar.

### s-entradas: Agenda, Início e Alertas

Path: Agenda · Início · Alertas. Status: Muda · 2 telas.

- Um rascunho abre onde termina: o Registrar (I19), igual de Alertas, do Início e do Histórico.
- Respostas para revisar abre a página única da resposta (CV-RE1, CV-RE2).
- Escolher cliente: "Adicionar" no canto (não um +), como em Novo agendamento (MR-R5).

Boards: CV-EN1 (proposal): Alertas: o que terminar e o que ver; CV-EN2 (proposal): Escolher cliente (Início › Registrar); CV-EN3 (proposal): Alertas sem nada para fazer; CV-EN2h (today): Escolher cliente hoje; CV-ENp (pointer): Já aprovado: Agenda, Início.

### s-notas: Onde ela anota sobre a cliente

Path: Novo cliente · Sobre · Novo agendamento · Registrar · Reação · Plano · Documentos · A resposta. Status: Muda · 15 campos, 1 jeito. Veio de: 14 campos de nota com 9 nomes diferentes e um TextField solto (Editar agendamento).

- Uma nota, um jeito: o mesmo campo (BelloNoteField) e, embaixo de cada um, a linha viva "Aparece em: …" que diz onde ela vai ler de novo.
- Os itens de "O que anotar" (alergias, tipo de pele, os campos dela) entram do mesmo jeito em Novo cliente, Novo agendamento (só leitura) e Registrar.
- Novo: "Nota para este atendimento" no Novo agendamento, lida em Antes de começar (Para decidir 6: recomendo sim).

Boards: CV-NT0 (pointer): Hoje: onde cada nota nasce e onde volta; CV-NT1 (proposal): A nota: um componente, uma linha "Aparece em"; CV-NT2 (proposal): Novo cliente: anotar tudo de uma vez; CV-NT3 (proposal): Novo agendamento: a nota deste atendimento; CV-NT4 (proposal): Onde ela relê: Antes de começar; CV-NT5 (proposal): Notas pequenas: reação, plano, papel, teste; CV-NT6 (proposal): Sobre › a nota da cliente; CV-NT7 (proposal): Guardar na ficha › escrever; CV-NT8 (proposal): A resposta › sua anotação; CV-NT9 (proposal): Papel assinado › observação; CV-NT10 (proposal): Correção e dia do atendimento › motivo; CV-NT11 (proposal): Plano de tratamento › observações; CV-NT13 (proposal): A observação da cliente (página de agendamento); CV-NT12 (proposal): Início: o cartão da próxima visita; CV-NT14 (proposal): O cabeçalho das folhas sobre ela; CV-NT15 (proposal): A ficha exportada (PDF); CV-NT0h (today): Hoje: nove nomes.

### s-conexoes: Conexões

Path: Novo agendamento, as notas e O que anotar, em todo lugar que tocam. Status: Muda · 1 tela, 3 mapas. Veio de: a varredura do coordenador (17 portas do Novo agendamento, os leitores de notas, o lado da cliente).

- As 17 portas do Novo agendamento abrem o mesmo fluxo, com o que já se sabe preenchido; Editar e Remarcar usam as mesmas peças.
- Horário fora das regras dela (início, antecedência, fora do expediente, bloqueio): permitido, com uma linha calma; nunca trava.
- Cada leitor de nota segue o padrão e cada resposta da cliente tem um lugar na ficha unificada.

Boards: CV-CX0 (pointer): As portas do Novo agendamento; CV-CX1 (proposal): Um horário fora das suas regras; CV-CX2 (pointer): Onde as notas são lidas; CV-CX3 (pointer): O lado da cliente chega na ficha.

### s-anotar: O que anotar (em Mais)

Path: Mais › O que anotar. Status: Igual · ponteiro.

- Não redesenhado aqui: Mais, seção C e itens 19–26 (aprovados em 10/12).
- Sai: "O que a cliente responde antes da primeira visita" (IntakeItem): nada no lado da cliente lê esses botões (MR-R11).
- O período de revisão do formulário de saúde tem uma casa: Mais › Formulários; Documentos e Antes de começar só leem.

Boards: CV-OAp (pointer): Ponteiro: O que anotar; CV-OAs (pointer): Sai: as perguntas antes da primeira visita.

## Rules (cheat sheet)

- **MR-R1 Névoa**: Na ficha e no atendimento a névoa é a dela, na tela e nas folhas que abrem dali (r2 q9). Em Mais as folhas ficam na superfície do sistema: diferença dita em Para decidir 1. Closes: I6. See CV-DO7.
- **MR-R2 Salvar no canto**: Todo editor: "Salvar" no canto, apagado até mudar algo; tocar com algo faltando mostra o que falta, ali. Closes: I1. See CV-SO3.
- **MR-R3 Depois de mudar**: Salvar acende; com mudanças, voltar vira Cancelar e fechar pergunta. Closes: I1. See CV-CL4.
- **MR-R4 Salva na hora**: O que salva a cada toque não tem ✓ nem Salvar: fecha com o fechar do sistema. Closes: I17. See CV-DU3.
- **MR-R5 Adicionar no canto**: Uma palavra "Adicionar" no canto (da barra ou do título); menu nativo quando há mais de uma coisa. Closes: I4. See CV-DO2.
- **MR-R6 Liga/desliga**: Ligar ou desligar é um interruptor na linha, salvo na hora; nunca um botão Salvar para ele. Closes: —. See CV-FO2.
- **MR-R7 Escolhas**: Lista com check (ou o controle de 2 a 4 opções, D187); nunca cápsulas. Closes: I8. See CV-DO6.
- **MR-R8 Erros**: Erro de campo embaixo do campo; falha ao salvar é um aviso nível 3 com "Tentar de novo"; nunca alerta do sistema. Closes: I2, I3. See CV-CL3.
- **MR-R9 Vazio**: A arte da marca quando a tela toda está vazia; parte vazia não aparece. Closes: —. See CV-DO3.
- **MR-R10 Prévia viva**: O resultado ao vivo: "Na ficha aparece…", "A Ana recebe…", "Aparece em…". Closes: —. See CV-NT1.
- **MR-R11 Uma casa**: Um ajuste, uma casa: Exportar em Documentos; período de revisão no formulário de saúde. Closes: I13. See CV-DO8.
- **CV-R1 Botão grande só na tarefa**: Embaixo fica só o botão de uma tarefa que termina ou entrega: Concluir, Terminei de falar, Levar para o atendimento, modo cliente, Enviar pelo WhatsApp, Exportar PDF, Registrar atendimento, Salvar e agendar (Para decidir 2). Closes: I1. See CV-DT2.
- **CV-R2 O botão não muda de nome**: O botão importante nunca renomeia nem some; o que falta ou falhou aparece no lugar. Closes: —. See CV-DT5.
- **CV-R3 Linha que mostra, abre**: Toda linha que mostra uma coisa abre essa coisa. Closes: I15. See CV-HI2.
- **CV-R4 Rascunho abre o formulário**: Um rascunho abre onde termina: o Registrar. Closes: I19. See CV-EN1.
- **CV-R5 Carregando = a forma**: Carregando mostra a forma do que vem, nunca uma rodinha. Closes: I7. See CV-DO4.
- **CV-R6 Uma coisa, uma forma**: O formulário de saúde é uma linha com o estado e um botão, igual em todo lugar; uma página de resposta; uma folha Enviar; uma folha Guardar na ficha. Closes: I9–I12. See CV-AN1.
- **CV-R7 Dois avisos sob a capa**: Alergia primeiro, depois um "Para ver"; o resto espera a vez (D161). Closes: I20. See CV-TP1.
- **CV-R8 Nota diz onde aparece**: Toda nota usa o mesmo campo e diz "Aparece em: …". Closes: novo. See CV-NT1.
- **CV-R9 Tela longa, nada escondido**: Organizar com títulos simples na ordem em que ela pensa, com o resultado ao lado; nunca cortar para encurtar (dono, 10/12). Closes: —. See CV-NA1.
- **— Uma palavra por coisa**: Agendar, Para voltar, Importante saber, Exportar ficha: a mesma palavra em menu, botão, filtro e título (copywriter). Closes: I14. See CV-TP3.

## Inconsistencies, one rule each

| # | Today | Rule | Boards |
|---|---|---|---|
| I1 | Salvar em quatro formas | MR-R2 + CV-R1 | CV-CL4, CV-SO3, CV-DO5, CV-DP3, CV-DP5 |
| I2 | Falhas em alerta do sistema | MR-R8 | CV-CL3, CV-TP7, CV-SO4, CV-AN4 |
| I3 | Três jeitos de "não abriu" | MR-R8 | CV-RE4, CV-DO4 |
| I4 | Adicionar em cinco formas | MR-R5 | CV-SO2, CV-DO1, CV-DO2, CV-DP2, CV-EN2, CV-NA2 |
| I5 | Sobre editado de três jeitos | Uma linha, uma folha | CV-SO3 |
| I6 | Névoa e liso misturados | MR-R1 (CV) | CV-DO7, CV-DU3, CV-HI3 |
| I7 | Rodinha em vez da forma | CV-R5 | CV-DO4, CV-TP4 |
| I8 | Escolhas em cápsulas | MR-R7 | CV-DO5, CV-DO6, CV-NA2 |
| I9 | Formulário de saúde em três formas | CV-R6 | CV-AN1, CV-DO1, CV-DU1 |
| I10 | Duas páginas de resposta | CV-R6 (F16) | CV-RE1, CV-RE2 |
| I11 | Três jeitos de lembrar | CV-R6 | CV-RE3 |
| I12 | Dois jeitos de enviar | CV-R6 | CV-PE1, CV-TP2 |
| I13 | Exportar: três portas, dois nomes | MR-R11 | CV-DO8, CV-CL4, CV-TP3 |
| I14 | Uma coisa, várias palavras | Uma palavra (copywriter) | CV-TP3, CV-CL1 |
| I15 | Linhas que não abrem | CV-R3 | CV-HI2, CV-SO5, CV-DP2 |
| I16 | Documentos em três grupos | A23a | CV-DO1 |
| I17 | ✓ para fechar o que já salvou | MR-R4 | CV-HI3, CV-DU3, CV-DU4 |
| I18 | Palavra nova salva sozinha | MR-C16 | CV-DU2, CV-DT6 |
| I19 | Rascunho abre dois lugares | CV-R4 | CV-HI1, CV-EN1 |
| I20 | Até quatro linhas sob a capa | CV-R7 | CV-TP1 |
| I21 | Foto num atendimento salvo abre o formulário | CV-R3 | CV-FO3 |
| I22 | Resumo de Sobre repetido | Abrir Sobre | CV-AN2 |
| I23 | Nove nomes para nota, nenhuma diz onde aparece | CV-R8 | CV-NT1–NT5 |
| I24 | Botão de baixo muda de nome (Organizando, Novo agendamento) | CV-R2 | CV-DT5, CV-NA4 |

## Corrections (app differs from an approved canvas)

- **A23a** Documents in two parts (Waiting with Lembrar on the row; Kept with Filter). Today three groups, Lembrar inside the link sheet, "Adicionar documento" as a list row.
- **F7** Add document: "Do seu papel" (Apple Intelligence) on top; per MR-R5 drawn as a native menu (CV-DO2) with the same order and words.
- **F13** One "Antes de começar" card on the appointment (summary + health form + suggested consent). D247 left the health row out and split it into three blocks.
- **F16** The health form opens the one answer page (allergies on top, changed since last time, her part). Today HealthFormAnswerView is a separate page.
- **W9** Prefilled earlier answers by link: approved on the canvas, not built; D253 waits for the owner (privacy). Option (3) ships until then.
- **Dead code**: AboutClientHeader (no use), Records/History 4.7 (DEBUG only; move RecordCorrectionSheet out first), IntakeItem / IntakeSetting / RecordTemplate.intake and the "onb.record.intake" section (nothing on the client side reads them).

## Para decidir (new decisions only, each with a recommendation)

1. **As folhas da cliente na névoa dela.** MR-R1 deixa as folhas de Mais na superfície do sistema; aqui a névoa já está em várias folhas aprovadas (r2 q9). Recomendo: sim, a névoa dela em toda folha aberta da ficha ou do atendimento (diz de quem é; a cliente nunca se confunde). Mais segue como aprovado.
2. **Botão grande embaixo só nas tarefas.** Salvar sai de baixo em ~25 telas; ficam Concluir, Terminei de falar, Levar para o atendimento, modo cliente, Enviar pelo WhatsApp, Exportar PDF, Registrar atendimento e Salvar e agendar. Recomendo manter esses no fim da tela: terminam ou entregam algo; o resto usa o canto. Novo agendamento usa "Agendar" no canto (é um formulário de escolhas).
3. **Documentos: o cartão Exportar e a linha de revisão.** Estavam na ficha-2026-12 e não no A23a (mais novo). Recomendo: a revisão entra na linha do formulário de saúde ("revisar em jun"); Exportar vira um link discreto no fim de Documentos, com o atalho no ⋯.
4. **Alergias e os itens de O que anotar já no cadastro.** Hoje alergias só depois do primeiro salvar (AL-02). Recomendo: sim, as mesmas linhas de Sobre (CV-NT2): relacionado num lugar só, sem segunda visita à ficha.
5. **Ditar no canto da barra do Registrar.** Hoje um link entre os de foto. Recomendo: sim, sempre no mesmo lugar; sem permissão a porta fica e diz o que falta.
6. **"Nota para este atendimento" no Novo agendamento.** O agendamento já guarda uma nota privada (cifrada, só no iPhone), mas só Editar a escreve. Recomendo: sim, opcional, lida em Antes de começar só naquele dia: é o que ela ouve ao marcar por telefone ("quer tirar dúvida do peeling") e hoje se perde ou vai para Importante saber para sempre. No Salvo, "Guardar na ficha" se valer para sempre.
7. **W9 / D253: respostas de antes pelo link.** Aprovado no canvas, bloqueado por privacidade (D253). Recomendo a opção (3) agora: o link pergunta em branco "o que mudou"; as respostas de antes só no iPhone dela, em "Atualizar aqui" (D252). Rever com o jurídico depois.
8. **A observação da página de agendamento.** Hoje fica só no cartão do pedido. Recomendo: ao aceitar, vira a "Nota deste atendimento", marcada "escrita pela cliente".
9. **Horário fora das regras dela.** Hoje o app só oferece os horários livres. Recomendo permitir com uma linha calma dizendo qual regra ficou de fora; nunca travar (é a agenda dela).
10. **O cartão do formulário de saúde e a foto nova contam como aviso.** D161: no máximo dois avisos; o código não conta esses dois. Recomendo contar: esperam a vez atrás da alergia e do "Para ver".

Not re-asked: More items 19–26 (MR-O9, MR-O10, MR-C3/C5, MR-C8, MR-C16) were approved on 2026-12-10, so the boards marked "depende de Mais 19–26" are approved too. Decision 7 settles W9: option (3) ships, and D253 is amended (build plan).

## Words for the copywriter

| Today | Draft | Why |
|---|---|---|
| Novo agendamento (menu ⋯) | Agendar | Um verbo para a mesma ação (I14). |
| A voltar / Não volta há 2+ meses | Para voltar | Filtro e faixa da lista. |
| Bom lembrar · Importante saber · O que lembrar | Importante saber · O que lembrar | Os dois grupos de MR-O10; "Bom lembrar" sai. |
| Dados · Contato e dados | Contato e dados | Um título. |
| Exportar dados · Exportar ficha | Exportar ficha | Uma casa (Documentos). |
| Lembrar sempre | Guardar na ficha | Evita confusão com "Lembrar" (lembrete à cliente) em Documentos. |
| Levar para o registro | Levar para o atendimento | A tela se chama Registrar atendimento. |
| Prefiro escrever / Tentar de novo (botões) | Manter minhas palavras como observação (botão) + "Tentar de novo" no aviso | O botão não muda de nome. |
| Nota privada | Nota deste atendimento | Diz de quê é a nota. |
| Guardar para a próxima (ligado) | Só desta vez · Salvar nas sugestões | MR-C16. |
| (novo) | Aparece em: … | A linha viva sob cada nota. |
| Confirmar agendamento / Agendar mesmo assim / Escolher outro horário | Agendar (canto) + linha de conflito | O botão não muda. |
| Novo cliente / nova cliente; o cliente / a cliente | (copywriter) | O app usa "cliente" no masculino genérico e deixa a profissional escolher o termo (OnboardingClientTerm); os quadros usam as palavras de hoje. |

## Impacts

| Shared piece | Where | Changes with |
|---|---|---|
| SheetConfirmButton, ToolbarConfirmButton, FloatingDock, SheetPrimaryBar | ~25 editores das seções Clientes a Depois | I1 / MR-R2 + CV-R1 |
| .alert de falha | Novo cliente, Editar, Juntar, Apagar dados, Conhecimento, revisão da resposta, agendamento, Ligar | um aviso nível 3 no lugar (I2) |
| OptionAddSheet, OptionCheckList, ReviewRow | Registrar, Sobre, preencher campo, reação, Mais › O que anotar, Ditar | MR-C16, CV-DT6 |
| AddChoicesSheet, AddLinkButton, SectionHeader .add, AddRowLabel, ChoiceListView addTitle | Documentos, Sobre, detalhes, escolher cliente, Novo agendamento | menu nativo + palavra no canto (I4) |
| MistBackdrop / onClientMist | ~15 folhas da área | CV-R1 (Para decidir 1) |
| BeforeVisitCareCard, BeforeVisitCard, AboutClientSheet, AppointmentReadyLine, PreVisitLines, HealthReviewLine, BeforeVisitSummary | agendamento, Registrar, Documentos, Início | um cartão (F13), AboutClientSheet sai |
| ClientAnswerHeader, FormReviewHeader, HealthAnswersLine, HealthFormAnswerView | as duas páginas de resposta | F16 (CV-RE1) |
| FormSendSheet, HealthFormNextStepCard, ClientMessageRequest.healthForm | ficha, agendamento, Alertas, Para enviar | uma folha Enviar (I12) |
| RememberAlways*, FormRememberSheet | Salvo, detalhes, resposta | Guardar na ficha (I11) |
| BelloNoteField (+ o TextField de EditAppointmentContent) | 14 lugares (CV-NT0) | a linha "Aparece em" (CV-R8) |
| NewAppointmentContent, NewAppointmentClientSection, BookingConfirmationView, EditAppointmentContent, SchedulingTimeSection | 17 portas (CV-CX0) | Agendar no canto, lista com check, nota, prévia viva |
| .belloChip | arquivo, teste, Recentes do agendamento (e fora: serviços, página) | lista com check (I8) |
| RecordTimelineRow, TimelineBookingRow | Histórico, Alertas | linhas que abrem (I15) |
| TreatmentFlowViewModel+Voice/+Review, ReviewMerge, VoiceFlowRules, ListeningStepView, OrganizingStepView, ReviewStepView, VisitPhotosSection | o ditado | CV-DT1–DT9 |
| Código morto | AboutClientHeader (sem uso), Records/History 4.7 (só DEBUG), IntakeItem/IntakeSetting/RecordTemplate.intake | Sai |

Classes de UI tocadas (existem em BelloHubUITests): ClientsUITests, ClientRecordUITests, ClientAboutUITests, RecordTabsUITests, RecordPhotosUITests, DocumentsAddUITests, DocumentsKeptFilterUITests, HealthAnswerUITests, HealthMinorUITests, FormAnswerReviewUITests, FormSendUITests, BeforeVisitUITests, AppointmentUITests, TreatmentFlowUITests (+CareMoments, +SignHere), TreatmentPlanUITests, VisitRememberUITests, VisitShotsUITests, ClientModeUITests, NewAppointmentOptionsUITests, CalendarUITests, ClientFlowsTourUITests (+Record, +Visit, +Treatment, +TreatmentSaved), SheetSurfaceAuditUITests (+Visits, +Nested), PrototypeShotsUITests (+About, +Record, +Visit, +VisitBoards, +FormAnswers, +BeforeVisit, +Appointments, +Clients), RecordAuditUITests, TreatmentFlowAuditUITests, AppointmentAuditUITests, HealthAuditUITests, ClientsAuditUITests, LargerTextUITests, LocalizationScreenshotUITests, CommonTasksAccessibilityUITests.

Identificadores que mudam (conferidos no código): clientKnowledge.doneButton, newClient.saveButton, newClient.saveAndBookButton, clientEdit.saveButton, clientRecord.documents.add, clientRecord.about.add, visitDetail.addPhoto, treatmentFlow.register.voiceButton, treatmentFlow.organizing.keepButton, treatmentFlow.organizing.manualButton, treatmentFlow.review.saveButton, clientFile.saveButton, patch.saveButton, consent.saveButton, incident.saveButton, organizePhotos.done, visitService.doneButton, visitWriting.doneButton, aboutClient.sheet, newAppointment.confirmButton, newAppointment.recent, exportRecord.exportButton.

Textos: clientRecord.*, clientForm.*, visitDetail.*, treatmentFlow.listening/organizing/review.*, newAppointment.*, appointment.note.title, rememberAlways.*: copywriter e tradutor nas 14 localizações antes de construir.

## Gaps and open facts

- The web booking first-visit note (Bk-7) reaches the request card in Alerts (`IncomingBooking.note`); after accepting it was not found on the appointment. Decision 8 proposes it becomes the visit note marked "written by the client".
- OpenTimes does not apply notice or horizon limits to her own bookings; CV-CX1 keeps that and adds the quiet line for any time outside her rules.
- Dictation: ReviewMerge drops values that are not valid options (only counts them) and overwrites filled fields silently; with everything dropped, saveReview returns with no feedback. CV-DT6/DT7 fix all three.
- Appointment.privateNote exists (encrypted at rest) but only Edit appointment writes it, through a plain TextField; CV-NT3 moves it to BelloNoteField and New appointment.
