# -*- coding: utf-8 -*-
# Every product word of the canvas, in one place. Change a word here, run build.py, done.
W = dict(
    agendamento='Agendamento',
    atend='Atendimento',
    atends='Atendimentos',
    ficha='Ficha do cliente',
    sobre_m='Sobre Marina',
    info='Sobre',
    registrar='Registrar atendimento',
    sempre='Lembrar sempre',
    proxima='Lembrar na próxima vez',
    importante='Importante saber',
    lembrar='Lembrar',
    ultima='Última vez',
    form='Formulário',
    forms='Formulários',
    saude='Formulário de saúde',
    saude_min='formulário de saúde',
    personalizar='O que anotar',
    personalizar_sub='Sobre o cliente e em cada atendimento',
    aba_info='Sobre o cliente',
    aba_reg='Em cada atendimento',
    aba_info_linha='Você preenche uma vez. Aparece em Sobre, na ficha.',
    aba_reg_linha='Você preenche em cada dia. Aparece no Histórico.',
    opcoes='Opções salvas',
    opcoes_sub='Para anotar com um toque',
    ver='Para ver',
)
# Old words: allowed only on "hoje" captures, on "não muda" screens and in the page's own text.
OLD = ['Ficha e atendimento', 'Respostas salvas', 'Ficha de saúde', 'ficha de saúde', 'Guardar na ficha', 'Guardado na ficha',
       'Campos da ficha', 'Campo da ficha', 'campo da ficha', 'campos da ficha', 'Campo do atendimento', 'campo do atendimento',
       'Novo campo da ficha', 'Novo campo do atendimento', 'na ficha ·', 'Para revisar', 'Da ficha', 'Do atendimento',
       'Nada na ficha', 'a cliente', 'feito', 'Feito', '—', '–' + ' ', 'Personalizar ficha', 'Registro do atendimento', 'Nova ficha',
       'Registro de atendimento', 'Registros de atendimento', 'registro de atendimento', 'Guardar em Informações', 'Guardado em Informações', 'Informações', 'Guardar em Sobre',
       'Campo do registro', 'Abrir registro', 'Registro salvo', 'Aba Registro', 'O que lembrar']
# Examples that left the canvas: never on any drawn screen.
GONE = ['Protetor em casa', 'Tempo de máscara', 'Música', 'música', 'Copos', 'Ana Costa', 'de Ana', 'níquel', 'Níquel', 'Perfume', 'perfume', 'Sala mais quente', 'Limpeza de pele<', 'Antes da limpeza de']
