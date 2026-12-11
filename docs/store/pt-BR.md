# App Store metadata: Português (Brasil) (`pt-BR`)

App Store Connect localization: **Portuguese (Brazil)**. Markets: Brasil (wave 2, D65).
Rewritten for 1.0 on 2026-12-11 by bellohub-marketing-writer (branch copy/track-masters) for the build that closes the master build plan (docs/plans/master-build-plan-2026-12.md, W8). Adapted from the English master (`en.md`): same idea, claims and order, in this market's words.
State: `needs_review` (D41). **Paste it only when the W8 release candidate is the build under review:** several claims rest on tracks not built yet (claim table in `en.md`). Terms follow `docs/strings/glossary.csv` and docs/07 §4; screen names are the app's own (`Localizable.xcstrings`). Counts are Unicode characters, computed by script; recount if you edit.

| Field | Text | Length |
|---|---|---|
| Name | Bello Hub: Agenda e Clientes | 28 / 30 |
| Subtitle | Agendamento, fichas e anamnese | 30 / 30 |
| Keywords | esteticista,salão,manicure,unhas,cílios,sobrancelha,barbearia,micropigmentação,consentimento,lash | 97 / 100 |
| Promotional text | “Tem horário amanhã?” Agora é só mandar o seu link. O cliente agenda em qualquer navegador e preenche o formulário de saúde; cada ficha fica privada no seu iPhone. | 163 / 170 |

## Description (3895 / 4000)

```text
Você não está mais sozinha. Bello Hub, com você em cada etapa.

“Tem horário amanhã?” chega bem na hora em que você está com as mãos ocupadas. Um cliente de sempre conta de uma alergia que você vai precisar lembrar daqui a seis semanas. O Bello Hub responde a primeira mensagem com o seu link de agendamento e deixa a segunda informação na sua frente no próximo atendimento.

Para quem trabalha por conta própria com beleza e estética: estética, cabelo, manicure e pedicure, cílios e sobrancelhas, maquiagem, barbearia, tatuagem e micropigmentação, massoterapia. No estúdio, no salão ou em domicílio.

SEU DIA NA PALMA DA MÃO
• Os atendimentos de hoje, os pedidos para responder e os lembretes para enviar, no Início
• Agenda do dia e da semana com os seus horários livres; expediente, intervalos e folgas configurados uma vez
• Para enviar: lembretes, cuidados pós-atendimento, um “como ficou?” no dia seguinte e aniversários, cada um na hora certa. Um toque abre a conversa do cliente com o texto pronto, e você envia
• Seus atendimentos também no Calendário da Apple, com os nomes ocultos se preferir

UM LINK QUE AGENDA ENQUANTO VOCÊ ATENDE
• Seus clientes agendam pelo seu link em qualquer navegador: sem app, sem senha
• Seus serviços por categoria, com opções e pacotes; em domicílio, o endereço chega junto com o agendamento
• Agendamento direto ou com a sua aprovação, com as suas regras de cancelamento
• Confirmação por e-mail e lembrete na véspera
• Lista de espera para o horário que vagou, e proteção contra faltas sem aviso com o limite que você define
• Veja a página inteira antes de colocá-la no ar e compartilhe o link ou o QR code

UMA FICHA QUE LEMBRA DE CADA CLIENTE
• Antes de começar: o que você anotou, como uma alergia, e o último atendimento, numa tela só
• Histórico de atendimentos, anotações, hábitos e planos de tratamento
• Fotos de antes e depois guardadas com o atendimento, não na sua galeria
• Transforme um antes e depois em post (lado a lado, carrossel, evolução ou story) com seu nome e seu @, e salve ou compartilhe
• Retornos pelo intervalo de cada serviço, e a lista de quem não voltou
• Importe dos contatos ou de uma planilha; exporte uma ficha em PDF, ou todos os seus dados

FORMULÁRIOS E CONSENTIMENTOS
• O formulário de saúde (anamnese), preenchido antes do atendimento, chega selado no seu iPhone
• Com o Bello Hub Pro, seus próprios formulários e consentimentos: do zero, de um modelo ou do seu formulário de papel, que o iPhone lê para você conferir
• Com o Pro, o cliente assina seus consentimentos pelo link ou ali mesmo no seu iPhone, e você guarda o PDF assinado para compartilhar ou imprimir

PRIVACIDADE DESDE O INÍCIO
• Suas fichas ficam no seu iPhone e no seu iCloud, criptografadas pelo app, e abrem num iPhone novo com a mesma Conta Apple
• O formulário de saúde é selado no navegador do cliente: o Bello Hub não consegue lê-lo
• Bloqueio com Face ID; a tela bloqueada nunca mostra o nome de um cliente
• Sem anúncios, sem rastreamento, sem analytics
• O Bello Hub organiza o que você registra. Nunca dá orientação médica

BELLO HUB PRO
O Pro traz clientes sem limite, agendamento online de clientes novos dia e noite e seus próprios formulários e consentimentos. O formulário de saúde é sempre gratuito.
Seus 10 primeiros cadastros de clientes são grátis; clientes excluídos também contam. Depois disso, o Bello Hub Pro, mensal ou anual, remove o limite, e nada do que você já tem é bloqueado. O pagamento é cobrado na sua Conta Apple quando você confirma a compra. A assinatura renova automaticamente, a não ser que você desative a renovação pelo menos 24 horas antes do fim do período atual. Gerencie ou cancele nos ajustes da sua conta da App Store.

Ajuda: https://bellohub.app/help
Acessibilidade: https://bellohub.app/accessibility
Termos de Uso: https://bellohub.app/terms
Política de Privacidade: https://bellohub.app/privacy
```

## What's new in 1.0 (346 / 4000)

App Store Connect does not ask for release notes on a first version; keep this for the first update's notes or the launch e-mail.

```text
Boas-vindas ao Bello Hub. Esta primeira versão traz sua agenda, um link de agendamento que o cliente usa em qualquer navegador, lembretes prontos para enviar, uma ficha privada de cada cliente com fotos de antes e depois, formulários e consentimentos que o cliente preenche e assina, e o Bello Hub Pro quando seus 10 cadastros gratuitos acabarem.
```

## TestFlight: what to test (1766 / 4000)

> Kept from ST-01 (2026-11-27), not part of the listing. Step 6 still says More › Integrations, which track E removes (W5): refresh this block on the release candidate with the release checklist (W8, R2-07).

```text
Obrigado por testar o Bello Hub. Faça estes passos, nesta ordem, e conte para a gente onde você hesitou ou o que esperava encontrar:

1. Entre com a Apple e conclua a configuração: o que você faz, região, serviços e horários.
2. Em Mais > Página de agendamento, escolha o seu endereço e toque em Entrar no ar. Abra o seu link (bellohub.app/seu-nome) no Safari ou em outro celular e agende como cliente: primeiro chega um código por e-mail, depois a confirmação.
3. Em Alertas, aprove ou recuse um pedido de agendamento. Teste um pedido para remarcar e a lista de espera.
4. Cadastre um cliente à mão ou pelos contatos. Na ficha dele, toque em Enviar ficha de saúde, preencha como cliente e veja a ficha chegar em Alertas.
5. Abra o atendimento: confira o Antes de começar, tire fotos de antes e depois e salve o registro. Marque como concluído e toque em Desfazer.
6. Ative o Bloqueio com Face ID em Mais > Privacidade e segurança, e o Calendário da Apple em Mais > Integrações.
7. Tem um segundo iPhone com a mesma Conta Apple? Entre no Bello Hub nele e confira se os seus clientes estão lá.
8. Depois do 10º cliente, assine o Bello Hub Pro com a sua conta Sandbox (compras no TestFlight não são cobradas).
9. Se você usa VoiceOver, Controle por Voz ou texto grande, faça um dia normal com eles e conte o que atrapalhou.
10. Ao terminar: Mais > Conta > Excluir conta apaga a sua conta e os dados dela no servidor.

Bom saber sobre esta versão:
• O acesso é só com a Apple.
• Suas fichas ficam neste iPhone e no seu iCloud, criptografadas pelo app.
• As mensagens abrem o WhatsApp com o texto pronto; quem envia é você.
• Anotações por voz e IA não estão nesta versão.
• Os e-mails de agendamento saem de agenda@mail.bellohub.app. Se algum não chegar, avise a gente.
```

## Bello Hub Pro (subscription localization)

No free trial and no introductory offer (D33, D42): the first 10 client registrations are free, then the plan.

| Field | Text | Length |
|---|---|---|
| Group display name | Bello Hub Pro | 13 / 30 |
| Monthly: display name | Mensal | 6 / 30 |
| Yearly: display name | Anual | 5 / 30 |
| Description (both plans) | Cadastros de clientes ilimitados | 32 / 45 |

> Live in App Store Connect since 2026-11-25. Pro now also opens her own forms and consents (D121, D178); a new description waits for the owner (README, "1.0 listing").

## Screenshot captions (1.0)

One line over each screenshot, in this order. What each screen shows, and the captures still to add, are in `README.md` "Screenshots for 1.0".

| # | Screen | Caption | Length |
|---|---|---|---|
| 1 | booking-page | “Tem horário amanhã?” Mande o seu link. | 39 |
| 2 | booking-request | Agendamentos a qualquer hora. Você decide. | 42 |
| 3 | home | Seu dia na palma da mão | 23 |
| 4 | before-you-start | O que você anotou, antes de começar | 35 |
| 5 | client-profile | Lembre de cada cliente | 22 |
| 6 | send-queue | Lembrete escrito. É só tocar e enviar. | 38 |
| 7 | consent-sign | Consentimento assinado pelo link ou aqui | 40 |
| 8 | post-editor | Antes e depois, pronto para postar | 34 |
| 9 | calendar | Cada agendamento, cada horário livre | 36 |
| 10 | privacy | Suas fichas ficam no seu iPhone | 31 |
