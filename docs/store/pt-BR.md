# App Store metadata: Português (Brasil) (`pt-BR`)

App Store Connect localization: **Portuguese (Brazil)**. Markets: Brasil (wave 2, D65).
Written by bellohub-marketing-writer in wave 5 ST-01 (2026-11-27), adapted from the English master (`en.md`).
State: `needs_review` (D41: no native reader yet). True to the launch build with iCloud sync on (D102, LP-08): records stay on
the iPhone and in her own iCloud, encrypted, and in its backup; the backup key is not a feature (D63). Terms follow `docs/strings/glossary.csv` and
docs/07 §4. Every count below was computed by script (characters as App Store Connect counts them); recount if you edit.

| Field | Text | Length |
|---|---|---|
| Name | Bello Hub: Agenda e Clientes | 28 / 30 |
| Subtitle | Link de agendamento e fichas | 28 / 30 |
| Keywords | esteticista,salão,manicure,unhas,cílios,sobrancelha,barbearia,micropigmentação,cabelo,anamnese,lash | 99 / 100 |
| Promotional text | “Tem horário amanhã?” Agora é só mandar o seu link. Seus clientes agendam em qualquer navegador; cada atendimento, foto e anotação fica numa ficha privada no seu iPhone. | 169 / 170 |

## Description (3536 / 4000)

```text
Você não está mais sozinha. Bello Hub, com você em cada etapa.

“Tem horário amanhã?” chega bem na hora em que você está com as mãos ocupadas. Um cliente de sempre conta de uma alergia que você vai precisar lembrar daqui a seis semanas. O Bello Hub responde a primeira mensagem com o seu link de agendamento e deixa a segunda informação na sua frente no próximo atendimento.

Para quem trabalha por conta própria com beleza e estética: estética, cabelo, manicure e pedicure, cílios e sobrancelhas, maquiagem, barbearia, tatuagem e micropigmentação, massoterapia. No estúdio, no salão ou em domicílio.

SEU DIA NA PALMA DA MÃO
• Os atendimentos de hoje, os pedidos para responder e os lembretes para enviar, no Início
• Agenda do dia e da semana com os seus horários livres; expediente, intervalos e folgas configurados uma vez
• Lembretes prontos na véspera: cada um abre o WhatsApp com o texto escrito, e você só toca em enviar
• Seus atendimentos também no Calendário da Apple, com os nomes ocultos se preferir
• Marcou um atendimento como concluído sem querer? Toque em Desfazer

UM LINK QUE AGENDA ENQUANTO VOCÊ ATENDE
• Seus clientes agendam pelo seu link em qualquer navegador: sem app, sem senha
• Agendamento direto ou com a sua aprovação, com as suas regras de cancelamento
• Confirmação por e-mail e lembrete na véspera
• Lista de espera para o horário que vagou, e proteção contra faltas sem aviso com o limite que você define
• Compartilhe o link ou o QR code onde os seus clientes encontram você

UMA FICHA QUE LEMBRA DE CADA CLIENTE
• Antes de começar: o que você anotou, como uma alergia, e o último atendimento, numa tela só
• Histórico de atendimentos, anotações, hábitos e planos de tratamento
• Fotos de antes e depois guardadas com o atendimento, nunca na sua galeria
• Ficha de saúde preenchida antes do atendimento, que chega selada no seu iPhone
• O registro do atendimento pode ser editado por 24 horas; depois disso, as mudanças entram como correções com data
• Retornos pelo intervalo de cada serviço, e a lista de quem não voltou
• Importe dos contatos ou de uma planilha; exporte uma ficha em PDF, ou todos os seus dados

PRIVACIDADE DESDE O INÍCIO
• Suas fichas ficam no seu iPhone e no seu iCloud, criptografadas pelo app, e abrem num iPhone novo com a mesma Conta Apple
• A ficha de saúde é selada no navegador do cliente: o Bello Hub não consegue ler
• Bloqueio com Face ID; a tela bloqueada nunca mostra o nome de um cliente
• Sem anúncios, sem rastreamento, sem analytics
• O Bello Hub organiza o que você registra. Nunca dá orientação médica

PARA CADA JEITO DE USAR O IPHONE
VoiceOver com rotores, Controle por Voz, os maiores tamanhos de texto, Texto em Negrito, Aumentar Contraste, Mostrar Bordas, Reduzir Movimento e Modo Escuro.

NADA DE DINHEIRO NO MEIO
O Bello Hub não recebe pagamentos nem emite notas. Mostrar o preço dos seus serviços é opcional.

BELLO HUB PRO
Seus 10 primeiros cadastros de clientes são grátis; clientes excluídos também contam. Depois disso, o Bello Hub Pro, mensal ou anual, remove o limite, e nada do que você já tem é bloqueado. O pagamento é cobrado na sua Conta Apple quando você confirma a compra. A assinatura renova automaticamente, a não ser que você desative a renovação pelo menos 24 horas antes do fim do período atual. Gerencie ou cancele nos ajustes da sua conta da App Store.

Ajuda: https://bellohub.app/help
Acessibilidade: https://bellohub.app/accessibility
Termos de Uso: https://bellohub.app/terms
Política de Privacidade: https://bellohub.app/privacy
```

## What's new in 1.0 (313 / 4000)

App Store Connect does not ask for release notes on a first version; keep this for the first update's notes or the launch e-mail.

```text
Boas-vindas ao Bello Hub. Esta primeira versão traz a sua agenda, um link de agendamento que os seus clientes abrem em qualquer navegador, uma ficha privada de cada cliente com fotos de antes e depois, a ficha de saúde preenchida antes do atendimento e o Bello Hub Pro para quando os 10 cadastros grátis acabarem.
```

## TestFlight: what to test (1766 / 4000)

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

## Screenshot captions

One line over each screenshot, in this order. The raw screens come from `LocalizationScreenshotUITests`
(`<localization>-<screen>.png`); number 7 needs a Before you start capture the test does not take yet (ST-02).

| # | Screen | Caption | Length |
|---|---|---|---|
| 1 | booking-page | “Tem horário amanhã?” Mande o seu link. | 39 |
| 2 | booking-request | Agendamentos a qualquer hora. Você decide. | 42 |
| 3 | home | Seu dia na palma da mão | 23 |
| 4 | calendar (week) | Cada agendamento, cada horário livre | 36 |
| 5 | client | Lembre de cada cliente | 22 |
| 6 | privacy | Suas fichas ficam no seu iPhone | 31 |
| 7 | before you start (new capture) | O que você anotou, antes de começar | 35 |
