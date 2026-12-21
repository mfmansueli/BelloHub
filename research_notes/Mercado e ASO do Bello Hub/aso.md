# ASO e App Store Connect

## O que já existe e quais são as oportunidades?

### Takeaway
O projeto já tem metadados detalhados em inglês e português brasileiro, além de várias outras localizações. São rascunhos a validar, não dados que comprovem a demanda ou a performance dos termos.

### Cited Findings
- O rascunho em inglês propõe “Bello Hub: Bookings & Clients”, “Calendar and client records” e 99 caracteres de termos sobre profissionais e funcionalidades. Estado declarado: `needs_review`. — [Rascunho inglês](../../docs/store/en.md)
- O rascunho brasileiro propõe “Bello Hub: Agenda e Clientes”, “Link de agendamento e fichas”, e termos incluindo esteticista, manicure, cílios, anamnese e lash. Estado declarado: `needs_review`. — [Rascunho brasileiro](../../docs/store/pt-BR.md)
- A prioridade documentada é inglês primeiro, Brasil em segundo e os demais mercados depois. — [Mercados](../../docs/16-MARKETS.md)
- As orientações locais exigem associar promessas ao build e não anunciar voz, envio automático por WhatsApp ou pagamentos como se fossem funcionalidades atuais. — [Marketing](../../docs/MARKETING.md)

### Inferences
- Testar grupos de intenção: agenda/agendamento online; ficha/anamnese/histórico; profissão (esteticista, manicure, lash). Em inglês, appointment scheduling, client records e esthetician são hipóteses iniciais. Não se trata de volumes ou posições verificadas.
- Uma proposta de primeira sequência de capturas: agenda e horários; link de agendamento; ficha e histórico. Comparar criativos que começam por agenda contra ficha quando houver tráfego suficiente.

### Gaps
- Não foi acessada a performance do App Store Connect, nem os volumes de busca, posição ou dificuldade por termo. Sem isso não é possível afirmar quais palavras vencerão ou pontuar uma página ainda não observada.

## Quais regras da Apple orientam os metadados?

### Takeaway
Nome e subtítulo têm limite de 30 caracteres cada; a Apple recomenda termos específicos e não duplicados, localizados para cada mercado. O limite de palavras-chave requer atenção especial com acentos.

### Cited Findings
- Nome e subtítulo permitem até 30 caracteres; texto promocional até 170 e não influencia classificação de busca. Até dez screenshots e as primeiras uma a três imagens podem aparecer na busca, conforme a orientação. — [Apple: página do produto](https://developer.apple.com/app-store/product-page/)
- A busca considera relevância textual (nome, subtítulo, palavras-chave e categoria principal), além de comportamento como downloads e avaliações. A Apple recomenda não repetir palavras já presentes em nome, subtítulo ou categoria e não usar nomes de concorrentes. — [Apple: busca](https://developer.apple.com/app-store/search/)
- A documentação técnica especifica campo de palavras-chave com até 100 bytes, embora a página geral diga 100 caracteres. — [Apple: referência técnica](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/); [Apple: página do produto](https://developer.apple.com/app-store/product-page/)
- Apple oferece testes de ícone, screenshots e previews em Product Page Optimization; páginas customizadas podem variar capturas, vídeo e texto promocional. — [Apple: página do produto](https://developer.apple.com/app-store/product-page/)

### Inferences
- O campo brasileiro documentado como 99 caracteres tem acentos e ultrapassa 100 bytes em UTF-8; conferir a validação efetiva no App Store Connect, inclusive em árabe e híndi. A discrepância das páginas Apple impede concluir qual contador a interface aplicará sem teste.
- Não repetir marcas de concorrentes em keywords; a análise de concorrência serve para identificar intenção e linguagem, não para copiar marcas.

### Gaps
- Não foi testado o contador efetivo do App Store Connect nem checadas as métricas de cada localização.

## Como concorrentes se apresentam na App Store?

### Takeaway
As páginas observadas enfatizam reserva e gestão; isso oferece ao Bello Hub uma hipótese de diferenciação em memória e continuidade do atendimento, a validar com profissionais.

### Cited Findings
- Booksy Biz nos EUA usa “Booking & Payments” e “Get booked, get paid, grow”, e descreve reserva e gestão para profissionais independentes. O resultado consultado mostra 4,5 estrelas e 14 mil avaliações, números sujeitos a mudança e arredondamento. — [Booksy Biz](https://apps.apple.com/us/app/booksy-biz-for-businesses/id725335996)
- Trinks Profissional no Brasil apresenta agenda, dados de clientes, lembretes via WhatsApp e recebimentos. O resultado consultado mostra 4,8 estrelas e 7,2 mil avaliações, números sujeitos a mudança e arredondamento. — [Trinks Profissional](https://apps.apple.com/br/app/trinks-profissional/id1514616279)

### Inferences
- Concorrentes são fortes em prova social; enfatizar o benefício concreto da ficha privada junto à agenda pode ajudar a dar clareza à proposta, sem alegar exclusividade não comprovada.

### Gaps
- Essas avaliações não medem participação de mercado. Não foram avaliadas as imagens das páginas ou palavras-chave ocultas dos concorrentes.
