---
document: privacy-policy
localization: pt-BR
region: Brazil
version: 2026-12-2
status: draft
framework: LGPD (Lei 13.709/2018)
review: LEGAL-REVIEW
---
# Política de privacidade

Em vigor desde {{EFFECTIVE_DATE}}. Esta política vale para o aplicativo Bello Hub e para as páginas de agendamento em {{WEB_BASE_URL}}, e foi escrita para a Lei Geral de Proteção de Dados Pessoais (LGPD, Lei 13.709/2018).

## 1. Quem somos e qual é o nosso papel
O Bello Hub é operado por {{OPERATOR_NAME}}, {{OPERATOR_ADDRESS}}. Para ajuda e para qualquer assunto sobre os seus dados, escreva para {{OPERATOR_EMAIL}}. Atuamos em dois papéis:
- **Controlador** dos dados da conta do próprio profissional.
- **Operador** dos agendamentos e dos dados de clientes que o profissional mantém no Bello Hub. Nesses dados, **o profissional é o controlador** e nós tratamos os dados em nome dele, conforme as instruções do contrato de tratamento de dados dos nossos termos (art. 39 da LGPD).

## 2. O que fica no iPhone do profissional
Tudo o que o profissional guarda sobre um cliente fica no iPhone do profissional: respostas de saúde, formulários de saúde e as respostas aos formulários do próprio profissional, registros de consentimento (fotos ou arquivos das versões em papel, e consentimentos assinados por link, com a assinatura e, quando pedida, uma selfie), anotações, alergias, fotos dos atendimentos e as fotos e os arquivos que o cliente enviou. O aplicativo criptografa as partes sensíveis com uma chave guardada nas Chaves do iCloud do profissional, nunca conosco. Enquanto o profissional usa o iCloud no iPhone, as fichas também são sincronizadas com o iCloud do próprio profissional (o CloudKit, da Apple), com as partes sensíveis ainda criptografadas pelo aplicativo; assim, um iPhone novo conectado à mesma Conta Apple recebe as fichas de volta. As fichas criptografadas também fazem parte do backup do próprio iPhone do profissional (no iCloud, com o Backup do iCloud, ou num computador). O Bello Hub não guarda nenhuma cópia delas, e nossos servidores nunca as guardam de forma legível.

## 3. O que fica nos nossos servidores
- **Profissional:** o identificador do "Iniciar sessão com a Apple" e o e-mail que a Apple compartilha (pode ser um endereço privado de retransmissão); o endereço da página de agendamento, país, idioma e fuso horário; o perfil público que o profissional escolher publicar (nome, nome do negócio, foto, apresentação, cidade, formação, serviços e preços, regras, o WhatsApp para clientes e, se escolhido, o endereço); horários de trabalho e horários ocupados (só os horários, sem dados de clientes); tokens de notificação; ajustes da conta. A assinatura é verificada no iPhone, com a Apple; não recebemos dados de pagamento.
- **Cliente que agenda online:** nome, celular, e-mail (verificado com um código), serviço, adicionais e número de acompanhantes, horário, um recado curto opcional, situação do agendamento, pedidos de lista de espera, pedidos para remarcar ou cancelar, aviso de atraso e idioma. Quando o profissional cadastra um atendimento à mão com a página de agendamento no ar, os mesmos dados do agendamento (o e-mail é opcional) ficam hospedados para que o cliente receba um link pessoal.
- **Para reconhecer quem volta:** para cada profissional, uma impressão digital com chave do celular do cliente (não o número), o número de agendamentos, as faltas ou cancelamentos em cima da hora que o profissional registrou, se o agendamento online está suspenso para essa pessoa, se o cliente conta nos cadastros grátis do profissional e a data do último formulário de saúde, para que o cliente não precise preencher de novo antes de 12 meses.
- **O que o cliente envia selado:** o formulário de saúde, as respostas a um dos formulários do próprio profissional, com as fotos e os arquivos que ele pede, um consentimento assinado por link, o retorno depois do atendimento (como está, um recado e uma foto opcionais) e os pedidos sobre os próprios dados. O cliente pode preencher o formulário de saúde do profissional depois de agendar, pela confirmação ou pelo link pessoal, ou por um link que o profissional envia; os formulários e os consentimentos do próprio profissional chegam por um link que o profissional envia a esse cliente (item 4). Tudo é criptografado no navegador do cliente com a chave do profissional, e nós não conseguimos ler. Sabemos apenas que algo foi enviado, quando, que tipo de item é e o tamanho aproximado.
- **Link de formulário ou de consentimento:** as perguntas do formulário ou o texto do consentimento (o texto do próprio profissional, nunca as respostas de um cliente), a versão, se pede selfie, quantas fotos e arquivos aceita e, quando o link é para um atendimento, a data e o horário desse atendimento (nunca o cliente nem o serviço). Também anotamos quando ele foi respondido e uma impressão digital de cada item selado que recebeu, para que o mesmo item nunca seja aceito duas vezes.
- **Registros de segurança:** o que aconteceu e quando (por exemplo, uma troca de chave ou uma exclusão de conta), com uma referência pseudônima e sem conteúdo.
- **Nada além disso.** Sem identificadores de publicidade, sem análise de uso, sem cookies de rastreamento, sem relatório de falhas que leia texto.

## 4. Fotos, arquivos e consentimentos enviados por link
O profissional pode enviar a um cliente um link para um dos próprios formulários ou consentimentos. O que o cliente envia por esse link é selado no navegador do cliente, item por item, com a chave do profissional: só o iPhone do profissional consegue abrir, e o Bello Hub não.
- **Fotos e arquivos.** Um formulário pode pedir fotos (por exemplo, da área que vai ser tratada) ou arquivos (um PDF ou uma imagem, como o resultado de um exame). Nada é enviado antes de o cliente marcar uma caixa que autoriza o envio. Antes de uma foto ou uma imagem sair do aparelho, a página diminui o tamanho dela e remove os dados de localização e da câmera; um PDF é enviado como está. Os itens grandes esperam, selados, no nosso armazenamento de arquivos até o iPhone do profissional buscá-los.
- **Consentimentos.** O texto de um consentimento é do próprio profissional: o Bello Hub não escreve texto de consentimento nem avalia se ele é válido. O cliente lê o texto, digita o nome completo, marca "Li e concordo" e assina com o dedo (ou, se não conseguir desenhar, com o nome digitado). Para quem tem menos de 18 anos, assina o pai, a mãe ou o responsável legal, informando o próprio nome e se é a mãe, o pai ou outro responsável. O consentimento assinado guarda a versão e uma impressão digital do texto exato que foi mostrado, o nome, a assinatura, o idioma e o horário da assinatura.
- **A selfie.** Alguns consentimentos também pedem uma selfie, tirada na hora com a câmera frontal (não dá para usar uma foto da galeria); no caso de uma pessoa menor, quem tira a selfie é o pai, a mãe ou o responsável legal que assina. O profissional escolhe isso em cada consentimento, menos nos injetáveis estéticos, em que o aplicativo sempre pede a selfie. A única finalidade dela é mostrar quem assinou, caso o consentimento seja questionado algum dia. A foto de um rosto é um dado sensível; por isso, a selfie é pequena (quadrada, com no máximo 720 pixels de lado), não leva dados de localização nem da câmera e é selada junto com a assinatura. Nenhum rosto é analisado, medido, comparado ou reconhecido, nem por nós nem pelo aplicativo, e não é feita nenhuma leitura facial nem criado nenhum modelo biométrico.
- **Onde tudo fica.** Na ficha do cliente no iPhone do profissional (e no iCloud do próprio profissional, item 2): as fotos marcadas como enviadas pelo cliente, os arquivos junto com os arquivos do cliente e o consentimento assinado, com a assinatura e a selfie. Tudo é apagado junto com o cliente. Excluir o cliente também remove dos nossos servidores os links que o profissional enviou a esse cliente e o que ainda estiver esperando neles.

## 5. No navegador do cliente
A página de agendamento guarda no navegador o idioma escolhido; depois de um agendamento confirmado com código, um token que permite a este navegador pular o código na próxima vez nessa página (90 dias, apagado com "Esquecer este dispositivo"), junto com o e-mail para o qual foi emitido; e, durante o agendamento, as escolhas feitas até ali (serviço, horário, nome, celular) no armazenamento da aba, que o navegador apaga quando a aba é fechada. Respostas de saúde, códigos e links pessoais nunca ficam no navegador. Não usamos cookies.

## 6. E-mails e WhatsApp
- Os e-mails do agendamento saem de agenda@mail.bellohub.app: o código de verificação; a confirmação ou o "pedido recebido"; o pedido aceito ou recusado; o horário remarcado ou cancelado; a mudança recusada; um lembrete na véspera do atendimento; e, quando o profissional não responde a um pedido em 48 horas ou antes do horário, um aviso de que não foi confirmado a tempo, com um link para escolher outro horário. Levam só os fatos do agendamento (o quê, quando, onde, o link pessoal, as regras), nunca dados de saúde.
- As respostas a esses e-mails chegam ao nosso endereço de suporte ({{OPERATOR_EMAIL}}), não ao profissional. Para falar com o profissional, use o botão do WhatsApp ou os contatos da página de agendamento.
- A página de agendamento mostra o WhatsApp do profissional. Tocar nele abre o WhatsApp com uma mensagem pronta; essa conversa é entre o cliente e o profissional, no WhatsApp e nos termos do WhatsApp, e não passa pelo Bello Hub. Se o código não chegar, o cliente pode confirmar com o profissional pelo WhatsApp: o agendamento fica como pedido não verificado, com uma referência curta, e é liberado em 24 horas se o profissional não aceitar.
- Não enviamos SMS.

## 7. Para que usamos e com qual base legal
- Para oferecer o aplicativo e as páginas de agendamento, entregar ao profissional, selados, os formulários, as fotos, os arquivos e os consentimentos assinados que o cliente envia, verificar e-mails e enviar os e-mails acima: execução de contrato (art. 7º, V).
- Para manter o serviço seguro, evitar abusos e corrigir problemas: legítimo interesse (art. 7º, IX), sempre respeitando os seus direitos.
- Para cumprir obrigações legais e regulatórias: art. 7º, II.
- Nos agendamentos e nos dados de clientes, inclusive no que o cliente envia por link, somos operadores: a base legal é a do profissional. Dados de saúde são **dados pessoais sensíveis** (art. 5º, II, e art. 11); quando tratados, é com a base que o profissional adota, normalmente o consentimento específico e destacado do cliente. Nas fotos e nos arquivos, normalmente é o consentimento que o cliente dá ao marcar a caixa antes de enviá-los (art. 11, I). O Bello Hub não fornece texto de consentimento.
- A assinatura e a selfie servem só para mostrar quem assinou um consentimento. A foto de um rosto é tratada como dado pessoal sensível, mesmo sem nenhum reconhecimento. A base que o profissional adota é normalmente o exercício regular de direitos, inclusive em contrato e em processo judicial, administrativo e arbitral (art. 11, II, "d"), ou a garantia da prevenção à fraude e à segurança do titular, nos processos de identificação (art. 11, II, "g").
Não vendemos dados pessoais e não os compartilhamos para publicidade.

## 8. Com quem compartilhamos (suboperadores)
- Google (Firebase e Google Cloud: banco de dados, funções, autenticação, hospedagem, notificações e armazenamento de arquivos), com os nossos servidores na União Europeia; e o serviço de e-mail do Google, onde fica a nossa caixa de suporte.
- Resend, que entrega os nossos e-mails, configurado na sua região europeia.
- Apple, para o "Iniciar sessão com a Apple", a entrega das notificações e a cobrança na App Store. O iCloud (onde as fichas são sincronizadas), as Chaves do iCloud e os backups do iPhone do profissional são serviços Apple do próprio profissional.
Eles tratam os dados apenas para prestar o próprio serviço e estão sujeitos a termos de tratamento de dados. Avisamos os profissionais no aplicativo antes de incluir ou trocar algum.

## 9. Transferência internacional
Nossos servidores ficam na União Europeia. Ao usar o Bello Hub no Brasil, os dados de agendamento são transferidos para a União Europeia para operar o serviço, com base no art. 33 da LGPD e nas cláusulas contratuais padrão e garantias que cada provedor oferece, observada a regulamentação da ANPD. As respostas de saúde e as fichas dos clientes nunca chegam legíveis aos nossos servidores.

## 10. Por quanto tempo guardamos
- Agendamentos, os pedidos ligados a eles e o link pessoal: até 7 dias depois do atendimento.
- Um pedido que o profissional não responde: liberado em 24 horas se não foi verificado, senão em 48 horas, e de qualquer forma no horário do atendimento.
- Lista de espera: até 7 dias depois do último dia pedido.
- Envelopes selados, inclusive fotos, arquivos e consentimentos assinados: apagados assim que o iPhone do profissional os recebe e, no máximo, 30 dias depois do envio (também do nosso armazenamento de arquivos).
- Links de formulários e de consentimentos: recebem respostas por 30 dias e são removidos 7 dias depois, ou antes, se o profissional cancelar o link.
- Token do navegador para quem volta: 90 dias. Códigos de verificação: 30 minutos.
- A impressão digital de quem volta (item 3): até o profissional excluir o cliente ou a conta.
- Registros de segurança: cerca de 13 meses.
- Excluir um cliente apaga os dados dele nos servidores, inclusive os links que o profissional enviou a esse cliente e o que ainda estiver esperando neles. Excluir a conta apaga tudo em até 30 dias e, das cópias de segurança dos nossos servidores, em até 7 dias depois disso. Os registros técnicos do servidor não têm dados pessoais.
- O profissional decide por quanto tempo guarda as fichas no iPhone e no iCloud, conforme as regras da profissão (art. 16 da LGPD).

## 11. Segurança
Os campos sensíveis são criptografados no aparelho, as conexões são criptografadas, o banco de dados recusa acesso direto e as páginas que selam formulários, fotos, arquivos e assinaturas são servidas pelo nosso próprio domínio, com uma política de conteúdo rígida; só as nossas próprias páginas podem usar a câmera. Nenhum sistema é perfeitamente seguro: se o nosso servidor fosse comprometido, uma página que sela o que o cliente envia poderia, em teoria, ser alterada. Reduzimos esse risco com os controles descritos nas nossas notas de segurança, mas não afirmamos que seja impossível. As notificações dizem só o que aconteceu (um novo agendamento, uma novidade de um cliente, um consentimento assinado), nunca quem é o cliente nem o que enviou. Em caso de incidente de segurança que possa causar risco ou dano relevante, avisamos o profissional controlador, que comunica a ANPD e os titulares nos termos do art. 48; nos dados de que somos controladores, comunicamos nós mesmos.

## 12. Inteligência artificial
O Bello Hub não envia nada das fichas a nenhum serviço de inteligência artificial. Quando o profissional importa o próprio formulário (uma foto, um PDF ou um arquivo do Word), o iPhone lê o texto e, nos iPhones com a opção Apple Intelligence ativada, o modelo da Apple no próprio iPhone sugere as perguntas; nos outros, uma regra simples faz isso. Só as linhas desse formulário são usadas, nunca nada sobre um cliente, e nada sai do iPhone. O profissional confere cada pergunta antes de salvar. O aplicativo não faz diagnóstico nem dá orientação sobre procedimentos.

## 13. Seus direitos (art. 18 da LGPD)
Você pode pedir: confirmação de que tratamos seus dados; acesso; correção de dados incompletos, inexatos ou desatualizados; anonimização, bloqueio ou eliminação de dados desnecessários ou tratados em desconformidade; portabilidade; eliminação dos dados tratados com consentimento; informação sobre com quem compartilhamos; informação sobre a possibilidade de não consentir e suas consequências; e a revogação do consentimento. O cliente pode usar a página "Suas informações" do agendamento ou falar com o profissional, que é o controlador desses dados; nós ajudamos o profissional a responder. Os profissionais podem usar o aplicativo ou escrever para {{OPERATOR_EMAIL}}. A declaração completa de acesso é fornecida em até 15 dias (art. 19). Você também pode peticionar à Autoridade Nacional de Proteção de Dados (ANPD), www.gov.br/anpd. Nunca tratamos você pior por exercer seus direitos.

## 14. Crianças e adolescentes
O serviço é para profissionais e para clientes maiores de 18 anos. O pai, a mãe ou o responsável legal pode agendar por uma pessoa menor, no melhor interesse dela (art. 14), e preenche por ela o formulário de saúde, informando o nome da pessoa menor. Um consentimento que o profissional envia por link é assinado pelo pai, pela mãe ou pelo responsável legal, que também tira a selfie quando ela é pedida (item 4); qualquer outro consentimento para o atendimento de uma pessoa menor é colhido pelo profissional, pessoalmente. Pela LGPD, os dados de uma criança (quem tem menos de 12 anos, segundo o Estatuto da Criança e do Adolescente) só podem ser tratados com o consentimento específico de um dos pais ou do responsável legal (art. 14, § 1º). O Bello Hub não é feito para menores de 18 anos: quem agenda por eles é sempre o pai, a mãe ou o responsável legal.

## 15. Mudanças
Quando mudarmos esta política de forma relevante, avisaremos no aplicativo e nesta página antes de valer, e manteremos as versões anteriores.

## 16. Encarregado e contato
{{OPERATOR_NAME}}, {{OPERATOR_ADDRESS}}. O canal do encarregado pelo tratamento de dados pessoais (art. 41) e do suporte é {{OPERATOR_EMAIL}}.
