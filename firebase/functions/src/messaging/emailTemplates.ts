// Transactional email texts: booking facts and a link, never anything clinical (docs/06 section 8, D31).
// Written natively for each language (D41: no reviewer yet, so every text is `needs_review` in spirit). `es-419` reads
// as `es-MX` and `en-GB` as `en` in British spelling (britishSpelling.ts), the same derivation the app's string catalog
// uses. `en` is American English (D65): canceled, canceling. Arabic speaks to nobody by gender (docs/07 section 4.1):
// يمكن / يُرجى + verbal noun, never a masculine or feminine command; test/unit/emailLanguage.test.ts checks every text
// with the client rules of scripts/check-strings.py.
//
// Placeholders: {code} {professional} {service} {when} {link}. `{when}` is a date and time already formatted for the
// reader in the professional's time zone.

import type { LocaleId } from '../contracts/common.js';
import { britishSpelling } from './britishSpelling.js';

export type EmailTemplateId =
  | 'verificationCode'
  | 'bookingConfirmed'
  | 'bookingPending'
  | 'bookingApproved'
  | 'bookingDeclined'
  | 'bookingCancelled'
  /** ENTRY-04: she deleted her account; the page and the links are gone, so the e-mail carries no link. */
  | 'bookingCancelledClosed'
  | 'bookingMoved'
  /** WORK-06: she undid her cancellation. */
  | 'bookingRestored'
  /** WORK-07: she changed the service (and so the length) of the visit. */
  | 'bookingUpdated'
  | 'bookingReminder'
  | 'rescheduleDeclined'
  | 'requestExpired'
  /** JOURNEY-17: the client moved her own visit on her page. */
  | 'clientMoved'
  /** JOURNEY-17: the client canceled her own visit on her page. */
  | 'clientCancelled'
  /** JOURNEY-17: the client asked to move her visit; it stays where it is until the professional answers. */
  | 'clientAskedMove';

export const EMAIL_TEMPLATE_IDS: readonly EmailTemplateId[] = [
  'verificationCode',
  'bookingConfirmed',
  'bookingPending',
  'bookingApproved',
  'bookingDeclined',
  'bookingCancelled',
  'bookingCancelledClosed',
  'bookingMoved',
  'bookingRestored',
  'bookingUpdated',
  'bookingReminder',
  'rescheduleDeclined',
  'requestExpired',
  'clientMoved',
  'clientCancelled',
  'clientAskedMove'
];

export interface EmailText {
  subject: string;
  body: string;
  /** The inbox preview of the HTML part; without one it is the first paragraph (emailHtml.ts). For the copywriter. */
  preheader?: string;
}

export type EmailTexts = Record<EmailTemplateId, EmailText>;

/** The twelve languages written by hand; the other two localizations read from these. */
export type WrittenLocale = Exclude<LocaleId, 'es-419' | 'en-GB'>;

export const EMAIL_LOCALE_FALLBACK: Record<'es-419' | 'en-GB', WrittenLocale> = { 'es-419': 'es-MX', 'en-GB': 'en' };

export const EMAIL_TEXTS: Record<WrittenLocale, EmailTexts> = {
  'pt-BR': {
    verificationCode: {
      subject: '{code} é o seu código de verificação',
      body: 'Seu código de verificação é {code}. Ele vale por 30 minutos. Se você não pediu esse código, ignore esta mensagem.'
    },
    bookingConfirmed: {
      subject: 'Seu horário com {professional} está confirmado',
      body: '{service} com {professional}: {when}.\n\nPara remarcar ou cancelar, use seu link pessoal:\n{link}\n\nGuarde esta mensagem: o link é a sua entrada.'
    },
    bookingPending: {
      subject: 'Recebemos o seu pedido para {professional}',
      body: '{professional} vai confirmar o seu pedido de {service} para {when}. Nada está marcado até a confirmação.\n\nSeu link pessoal:\n{link}'
    },
    bookingApproved: {
      subject: '{professional} confirmou o seu horário',
      body: '{service} com {professional}: {when}.\n\nPara remarcar ou cancelar, use seu link pessoal:\n{link}'
    },
    bookingDeclined: {
      subject: '{professional} não pôde confirmar o seu pedido',
      body: '{professional} não conseguiu confirmar o seu pedido de {service} para {when}. Você pode escolher outro horário aqui:\n{link}'
    },
    bookingCancelled: {
      subject: 'Seu horário com {professional} foi cancelado',
      body: '{professional} cancelou o seu horário de {service} em {when}. Você pode escolher outro horário aqui:\n{link}'
    },
    bookingCancelledClosed: {
      subject: 'Seu horário com {professional} foi cancelado',
      body: '{professional} cancelou o seu horário de {service} em {when} e não está mais recebendo agendamentos online, então o seu link pessoal não funciona mais. Para agendar de novo, fale direto com {professional}.'
    },
    bookingMoved: {
      subject: 'Seu horário com {professional} mudou',
      body: '{professional} mudou o seu horário de {service} para {when}.\n\nSe esse horário não funcionar, use seu link pessoal para remarcar ou cancelar:\n{link}'
    },
    bookingRestored: {
      subject: 'Seu horário com {professional} está de volta',
      body: '{professional} desfez o cancelamento. Seu horário de {service} continua marcado para {when}, como antes.\n\nPara remarcar ou cancelar, use seu link pessoal:\n{link}'
    },
    bookingUpdated: {
      subject: 'Seu horário com {professional} foi atualizado',
      body: '{professional} atualizou o seu horário: agora é {service}, e ele continua marcado para {when}.\n\nSe não funcionar para você, use seu link pessoal para remarcar ou cancelar:\n{link}'
    },
    bookingReminder: {
      subject: 'Amanhã: {service} com {professional}',
      body: 'Lembrete: {service} com {professional}, {when}.\n\nPrecisa remarcar ou cancelar? Use seu link pessoal:\n{link}'
    },
    rescheduleDeclined: {
      subject: '{professional} não pôde mudar o seu horário',
      body: '{professional} não conseguiu mudar o seu horário de {service} para a hora que você pediu. Seu horário continua marcado para {when}.\n\nPara ver ou pedir outra mudança, use seu link pessoal:\n{link}'
    },
    requestExpired: {
      subject: 'Seu pedido para {professional} não foi confirmado a tempo',
      body: 'Seu pedido de {service} para {when} não foi confirmado a tempo, então o horário ficou livre de novo. Você pode agendar outra vez aqui:\n{link}'
    },
    clientMoved: {
      subject: 'Você remarcou o seu horário com {professional}',
      body: 'Seu horário de {service} com {professional} agora é {when}.\n\nPara remarcar ou cancelar, use seu link pessoal:\n{link}'
    },
    clientCancelled: {
      subject: 'Você cancelou o seu horário com {professional}',
      body: 'Seu horário de {service} com {professional} em {when} está cancelado. Você pode agendar outro horário aqui:\n{link}'
    },
    clientAskedMove: {
      subject: 'Enviamos o seu pedido para {professional}',
      body: 'Você pediu para {professional} mudar o seu horário de {service}. Até {professional} responder, seu horário continua marcado para {when}.\n\nPara ver o seu pedido, use seu link pessoal:\n{link}'
    }
  },
  'pt-PT': {
    verificationCode: {
      subject: '{code} é o seu código de verificação',
      body: 'O seu código de verificação é {code}. É válido durante 30 minutos. Se não pediu este código, ignore esta mensagem.'
    },
    bookingConfirmed: {
      subject: 'A sua marcação com {professional} está confirmada',
      body: '{service} com {professional}: {when}.\n\nPara alterar ou desmarcar, use o seu link pessoal:\n{link}\n\nGuarde esta mensagem: o link é a sua entrada.'
    },
    bookingPending: {
      subject: 'Recebemos o seu pedido para {professional}',
      body: '{professional} vai confirmar o seu pedido de {service} para {when}. Nada fica marcado até à confirmação.\n\nO seu link pessoal:\n{link}'
    },
    bookingApproved: {
      subject: '{professional} confirmou a sua marcação',
      body: '{service} com {professional}: {when}.\n\nPara alterar ou desmarcar, use o seu link pessoal:\n{link}'
    },
    bookingDeclined: {
      subject: '{professional} não pôde confirmar o seu pedido',
      body: '{professional} não conseguiu confirmar o seu pedido de {service} para {when}. Pode escolher outra hora aqui:\n{link}'
    },
    bookingCancelled: {
      subject: 'A sua marcação com {professional} foi desmarcada',
      body: '{professional} desmarcou a sua marcação de {service} em {when}. Pode escolher outra hora aqui:\n{link}'
    },
    bookingCancelledClosed: {
      subject: 'A sua marcação com {professional} foi desmarcada',
      body: '{professional} desmarcou a sua marcação de {service} em {when} e deixou de aceitar marcações online, por isso o seu link pessoal já não funciona. Para marcar de novo, contacte {professional} diretamente.'
    },
    bookingMoved: {
      subject: 'A sua marcação com {professional} mudou',
      body: '{professional} alterou a sua marcação de {service} para {when}.\n\nSe esta hora não lhe servir, use o seu link pessoal para alterar ou desmarcar:\n{link}'
    },
    bookingRestored: {
      subject: 'A sua marcação com {professional} está de volta',
      body: '{professional} voltou atrás na desmarcação. A sua marcação de {service} continua marcada para {when}, como antes.\n\nPara alterar ou desmarcar, use o seu link pessoal:\n{link}'
    },
    bookingUpdated: {
      subject: 'A sua marcação com {professional} foi atualizada',
      body: '{professional} atualizou a sua marcação: agora é {service}, e continua marcada para {when}.\n\nSe não lhe der jeito, use o seu link pessoal para alterar ou desmarcar:\n{link}'
    },
    bookingReminder: {
      subject: 'Amanhã: {service} com {professional}',
      body: 'Lembrete: {service} com {professional}, {when}.\n\nPrecisa de alterar ou desmarcar? Use o seu link pessoal:\n{link}'
    },
    rescheduleDeclined: {
      subject: '{professional} não pôde alterar a sua marcação',
      body: '{professional} não conseguiu passar a sua marcação de {service} para a hora que pediu. A sua marcação mantém-se em {when}.\n\nPara a ver ou pedir outra alteração, use o seu link pessoal:\n{link}'
    },
    requestExpired: {
      subject: 'O seu pedido para {professional} não foi confirmado a tempo',
      body: 'O seu pedido de {service} para {when} não foi confirmado a tempo, por isso a hora ficou novamente livre. Pode voltar a marcar aqui:\n{link}'
    },
    clientMoved: {
      subject: 'Alterou a sua marcação com {professional}',
      body: 'A sua marcação de {service} com {professional} passou para {when}.\n\nPara alterar ou desmarcar, use o seu link pessoal:\n{link}'
    },
    clientCancelled: {
      subject: 'Desmarcou a sua marcação com {professional}',
      body: 'A sua marcação de {service} com {professional} em {when} está desmarcada. Pode marcar outra hora aqui:\n{link}'
    },
    clientAskedMove: {
      subject: 'Enviámos o seu pedido a {professional}',
      body: 'Pediu a {professional} para alterar a sua marcação de {service}. Até {professional} responder, a sua marcação mantém-se em {when}.\n\nPara ver o seu pedido, use o seu link pessoal:\n{link}'
    }
  },
  'es-MX': {
    verificationCode: {
      subject: '{code} es tu código de verificación',
      body: 'Tu código de verificación es {code}. Vale por 30 minutos. Si no lo pediste, ignora este mensaje.'
    },
    bookingConfirmed: {
      subject: 'Tu cita con {professional} está confirmada',
      body: '{service} con {professional}: {when}.\n\nPara cambiarla o cancelarla, usa tu enlace personal:\n{link}\n\nGuarda este mensaje: el enlace es tu entrada.'
    },
    bookingPending: {
      subject: 'Recibimos tu solicitud para {professional}',
      body: '{professional} confirmará tu solicitud de {service} para {when}. No hay nada agendado hasta que confirme.\n\nTu enlace personal:\n{link}'
    },
    bookingApproved: {
      subject: '{professional} confirmó tu cita',
      body: '{service} con {professional}: {when}.\n\nPara cambiarla o cancelarla, usa tu enlace personal:\n{link}'
    },
    bookingDeclined: {
      subject: '{professional} no pudo confirmar tu solicitud',
      body: '{professional} no pudo confirmar tu solicitud de {service} para {when}. Puedes elegir otro horario aquí:\n{link}'
    },
    bookingCancelled: {
      subject: 'Tu cita con {professional} fue cancelada',
      body: '{professional} canceló tu cita de {service} programada para {when}. Puedes elegir otro horario aquí:\n{link}'
    },
    bookingCancelledClosed: {
      subject: 'Tu cita con {professional} fue cancelada',
      body: '{professional} canceló tu cita de {service} programada para {when} y ya no recibe reservas en línea, así que tu enlace personal ya no funciona. Para agendar de nuevo, contacta directamente a {professional}.'
    },
    bookingMoved: {
      subject: 'Tu cita con {professional} cambió',
      body: '{professional} cambió tu cita de {service} a {when}.\n\nSi ese horario no te funciona, usa tu enlace personal para cambiarla o cancelarla:\n{link}'
    },
    bookingRestored: {
      subject: 'Tu cita con {professional} vuelve a estar confirmada',
      body: '{professional} deshizo la cancelación. Tu cita de {service} sigue programada para {when}, como antes.\n\nPara cambiarla o cancelarla, usa tu enlace personal:\n{link}'
    },
    bookingUpdated: {
      subject: 'Tu cita con {professional} se actualizó',
      body: '{professional} actualizó tu cita: ahora es {service} y sigue programada para {when}.\n\nSi no te funciona, usa tu enlace personal para cambiarla o cancelarla:\n{link}'
    },
    bookingReminder: {
      subject: 'Mañana: {service} con {professional}',
      body: 'Recordatorio: {service} con {professional}, {when}.\n\n¿Necesitas cambiarla o cancelarla? Usa tu enlace personal:\n{link}'
    },
    rescheduleDeclined: {
      subject: '{professional} no pudo cambiar tu cita',
      body: '{professional} no pudo mover tu cita de {service} al horario que pediste. Tu cita sigue el {when}.\n\nPara verla o pedir otro cambio, usa tu enlace personal:\n{link}'
    },
    requestExpired: {
      subject: 'Tu solicitud para {professional} no se confirmó a tiempo',
      body: 'Tu solicitud de {service} para {when} no se confirmó a tiempo, así que el horario quedó libre de nuevo. Puedes agendar otra vez aquí:\n{link}'
    },
    clientMoved: {
      subject: 'Cambiaste tu cita con {professional}',
      body: 'Tu cita de {service} con {professional} ahora es el {when}.\n\nPara cambiarla o cancelarla, usa tu enlace personal:\n{link}'
    },
    clientCancelled: {
      subject: 'Cancelaste tu cita con {professional}',
      body: 'Tu cita de {service} con {professional} del {when} está cancelada. Puedes agendar otro horario aquí:\n{link}'
    },
    clientAskedMove: {
      subject: 'Enviamos tu solicitud a {professional}',
      body: 'Le pediste a {professional} cambiar tu cita de {service}. Hasta que {professional} responda, tu cita sigue el {when}.\n\nPara ver tu solicitud, usa tu enlace personal:\n{link}'
    }
  },
  es: {
    verificationCode: {
      subject: '{code} es tu código de verificación',
      body: 'Tu código de verificación es {code}. Caduca en 30 minutos. Si no lo has pedido, ignora este mensaje.'
    },
    bookingConfirmed: {
      subject: 'Tu cita con {professional} está confirmada',
      body: '{service} con {professional}: {when}.\n\nPara cambiarla o cancelarla, usa tu enlace personal:\n{link}\n\nGuarda este mensaje: el enlace es tu entrada.'
    },
    bookingPending: {
      subject: 'Hemos recibido tu solicitud para {professional}',
      body: '{professional} confirmará tu solicitud de {service} para {when}. No queda reservada ninguna cita hasta que confirme.\n\nTu enlace personal:\n{link}'
    },
    bookingApproved: {
      subject: '{professional} ha confirmado tu cita',
      body: '{service} con {professional}: {when}.\n\nPara cambiarla o cancelarla, usa tu enlace personal:\n{link}'
    },
    bookingDeclined: {
      subject: '{professional} no ha podido confirmar tu solicitud',
      body: '{professional} no ha podido confirmar tu solicitud de {service} para {when}. Puedes elegir otra hora aquí:\n{link}'
    },
    bookingCancelled: {
      subject: 'Tu cita con {professional} se ha cancelado',
      body: '{professional} ha cancelado tu cita de {service} prevista para {when}. Puedes elegir otra hora aquí:\n{link}'
    },
    bookingCancelledClosed: {
      subject: 'Tu cita con {professional} se ha cancelado',
      body: '{professional} ha cancelado tu cita de {service} prevista para {when} y ya no acepta reservas online, así que tu enlace personal ya no funciona. Para reservar de nuevo, contacta directamente con {professional}.'
    },
    bookingMoved: {
      subject: 'Tu cita con {professional} ha cambiado',
      body: '{professional} ha cambiado tu cita de {service} a {when}.\n\nSi esa hora no te va bien, usa tu enlace personal para cambiarla o cancelarla:\n{link}'
    },
    bookingRestored: {
      subject: 'Tu cita con {professional} vuelve a estar confirmada',
      body: '{professional} ha deshecho la cancelación. Tu cita de {service} sigue prevista para {when}, como antes.\n\nPara cambiarla o cancelarla, usa tu enlace personal:\n{link}'
    },
    bookingUpdated: {
      subject: 'Tu cita con {professional} se ha actualizado',
      body: '{professional} ha actualizado tu cita: ahora es {service} y sigue prevista para {when}.\n\nSi no te va bien, usa tu enlace personal para cambiarla o cancelarla:\n{link}'
    },
    bookingReminder: {
      subject: 'Mañana: {service} con {professional}',
      body: 'Recordatorio: {service} con {professional}, {when}.\n\n¿Necesitas cambiarla o cancelarla? Usa tu enlace personal:\n{link}'
    },
    rescheduleDeclined: {
      subject: '{professional} no ha podido cambiar tu cita',
      body: '{professional} no ha podido mover tu cita de {service} a la hora que pediste. Tu cita sigue el {when}.\n\nPara verla o pedir otro cambio, usa tu enlace personal:\n{link}'
    },
    requestExpired: {
      subject: 'Tu solicitud para {professional} no se ha confirmado a tiempo',
      body: 'Tu solicitud de {service} para {when} no se ha confirmado a tiempo, así que esa hora vuelve a estar libre. Puedes reservar de nuevo aquí:\n{link}'
    },
    clientMoved: {
      subject: 'Has cambiado tu cita con {professional}',
      body: 'Tu cita de {service} con {professional} ahora es el {when}.\n\nPara cambiarla o cancelarla, usa tu enlace personal:\n{link}'
    },
    clientCancelled: {
      subject: 'Has cancelado tu cita con {professional}',
      body: 'Tu cita de {service} con {professional} del {when} está cancelada. Puedes reservar otra hora aquí:\n{link}'
    },
    clientAskedMove: {
      subject: 'Hemos enviado tu solicitud a {professional}',
      body: 'Has pedido a {professional} cambiar tu cita de {service}. Hasta que {professional} responda, tu cita sigue el {when}.\n\nPara ver tu solicitud, usa tu enlace personal:\n{link}'
    }
  },
  en: {
    verificationCode: {
      subject: '{code} is your verification code',
      body: 'Your verification code is {code}. It is valid for 30 minutes. If you did not ask for it, ignore this message.'
    },
    bookingConfirmed: {
      subject: 'Your appointment with {professional} is confirmed',
      body: '{service} with {professional}: {when}.\n\nTo change or cancel, use your personal link:\n{link}\n\nKeep this message: the link is your way back in.'
    },
    bookingPending: {
      subject: 'We received your request for {professional}',
      body: '{professional} will confirm your request for {service} on {when}. Nothing is booked until they confirm.\n\nYour personal link:\n{link}'
    },
    bookingApproved: {
      subject: '{professional} confirmed your appointment',
      body: '{service} with {professional}: {when}.\n\nTo change or cancel, use your personal link:\n{link}'
    },
    bookingDeclined: {
      subject: '{professional} could not confirm your request',
      body: '{professional} could not confirm your request for {service} on {when}. You can choose another time here:\n{link}'
    },
    bookingCancelled: {
      subject: 'Your appointment with {professional} was canceled',
      body: '{professional} canceled your {service} appointment on {when}. You can choose another time here:\n{link}'
    },
    bookingCancelledClosed: {
      subject: 'Your appointment with {professional} was canceled',
      body: '{professional} canceled your {service} appointment on {when} and is no longer taking bookings online, so your personal link no longer works. To book again, contact {professional} directly.'
    },
    bookingMoved: {
      subject: 'Your appointment with {professional} was moved',
      body: '{professional} moved your {service} appointment to {when}.\n\nIf that time does not work, use your personal link to change or cancel:\n{link}'
    },
    bookingRestored: {
      subject: 'Your appointment with {professional} is back on',
      body: '{professional} undid the cancellation. Your {service} appointment is on {when}, as before.\n\nTo change or cancel, use your personal link:\n{link}'
    },
    bookingUpdated: {
      subject: 'Your appointment with {professional} was updated',
      body: '{professional} updated your appointment: it is now {service}, still on {when}.\n\nIf that does not work for you, use your personal link to change or cancel:\n{link}'
    },
    bookingReminder: {
      subject: 'Tomorrow: {service} with {professional}',
      body: 'A reminder: {service} with {professional}, {when}.\n\nNeed to change or cancel? Use your personal link:\n{link}'
    },
    rescheduleDeclined: {
      subject: '{professional} could not move your appointment',
      body: '{professional} could not move your {service} to the time you asked for. Your appointment stays on {when}.\n\nTo see it or ask for another change, use your personal link:\n{link}'
    },
    requestExpired: {
      subject: 'Your request to {professional} was not confirmed in time',
      body: 'Your request for {service} on {when} was not confirmed in time, so the time is free again. You can book again here:\n{link}'
    },
    clientMoved: {
      subject: 'You moved your appointment with {professional}',
      body: 'Your {service} with {professional} is now on {when}.\n\nTo change or cancel, use your personal link:\n{link}'
    },
    clientCancelled: {
      subject: 'You canceled your appointment with {professional}',
      body: 'Your {service} with {professional} on {when} is canceled. You can book another time here:\n{link}'
    },
    clientAskedMove: {
      subject: 'We sent your request to {professional}',
      body: 'You asked {professional} to move your {service}. Until {professional} answers, your appointment stays on {when}.\n\nTo see your request, use your personal link:\n{link}'
    }
  },
  it: {
    verificationCode: {
      subject: '{code} è il tuo codice di verifica',
      body: "Il tuo codice di verifica è {code}. Vale 30 minuti. Se non l'hai richiesto, ignora questo messaggio."
    },
    bookingConfirmed: {
      subject: 'Il tuo appuntamento con {professional} è confermato',
      body: "{service} con {professional}: {when}.\n\nPer modificarlo o annullarlo usa il tuo link personale:\n{link}\n\nConserva questo messaggio: il link è la tua porta d'ingresso."
    },
    bookingPending: {
      subject: 'Abbiamo ricevuto la tua richiesta per {professional}',
      body: '{professional} confermerà la tua richiesta di {service} per {when}. Non è prenotato nulla finché non conferma.\n\nIl tuo link personale:\n{link}'
    },
    bookingApproved: {
      subject: '{professional} ha confermato il tuo appuntamento',
      body: '{service} con {professional}: {when}.\n\nPer modificarlo o annullarlo usa il tuo link personale:\n{link}'
    },
    bookingDeclined: {
      subject: '{professional} non ha potuto confermare la tua richiesta',
      body: '{professional} non ha potuto confermare la tua richiesta di {service} per {when}. Puoi scegliere un altro orario qui:\n{link}'
    },
    bookingCancelled: {
      subject: 'Il tuo appuntamento con {professional} è stato annullato',
      body: '{professional} ha annullato il tuo appuntamento di {service} previsto per {when}. Puoi scegliere un altro orario qui:\n{link}'
    },
    bookingCancelledClosed: {
      subject: 'Il tuo appuntamento con {professional} è stato annullato',
      body: '{professional} ha annullato il tuo appuntamento di {service} previsto per {when} e non accetta più prenotazioni online, quindi il tuo link personale non funziona più. Per prenotare di nuovo, contatta direttamente {professional}.'
    },
    bookingMoved: {
      subject: 'Il tuo appuntamento con {professional} è stato spostato',
      body: "{professional} ha spostato il tuo appuntamento di {service} a {when}.\n\nSe quell'orario non va bene, usa il tuo link personale per modificarlo o annullarlo:\n{link}"
    },
    bookingRestored: {
      subject: 'Il tuo appuntamento con {professional} è di nuovo confermato',
      body: '{professional} ha ripristinato il tuo appuntamento di {service}: resta fissato per {when}, come prima.\n\nPer modificarlo o annullarlo, usa il tuo link personale:\n{link}'
    },
    bookingUpdated: {
      subject: 'Il tuo appuntamento con {professional} è stato aggiornato',
      body: '{professional} ha aggiornato il tuo appuntamento: ora è {service}, sempre per {when}.\n\nSe non ti va bene, usa il tuo link personale per modificarlo o annullarlo:\n{link}'
    },
    bookingReminder: {
      subject: 'Domani: {service} con {professional}',
      body: 'Promemoria: {service} con {professional}, {when}.\n\nDevi spostarlo o annullarlo? Usa il tuo link personale:\n{link}'
    },
    rescheduleDeclined: {
      subject: '{professional} non ha potuto spostare il tuo appuntamento',
      body: '{professional} non ha potuto spostare il tuo {service} all\'orario che hai chiesto. Il tuo appuntamento resta il {when}.\n\nPer vederlo o chiedere un\'altra modifica, usa il tuo link personale:\n{link}'
    },
    requestExpired: {
      subject: 'La tua richiesta a {professional} non è stata confermata in tempo',
      body: 'La tua richiesta di {service} per {when} non è stata confermata in tempo, quindi l\'orario è di nuovo libero. Puoi prenotare di nuovo qui:\n{link}'
    },
    clientMoved: {
      subject: 'Hai spostato il tuo appuntamento con {professional}',
      body: 'Il tuo appuntamento di {service} con {professional} ora è il {when}.\n\nPer modificarlo o annullarlo usa il tuo link personale:\n{link}'
    },
    clientCancelled: {
      subject: 'Hai annullato il tuo appuntamento con {professional}',
      body: 'Il tuo appuntamento di {service} con {professional} del {when} è annullato. Puoi prenotare un altro orario qui:\n{link}'
    },
    clientAskedMove: {
      subject: 'Abbiamo inviato la tua richiesta a {professional}',
      body: 'Hai chiesto a {professional} di spostare il tuo appuntamento di {service}. Finché {professional} non risponde, il tuo appuntamento resta il {when}.\n\nPer vedere la tua richiesta usa il tuo link personale:\n{link}'
    }
  },
  fr: {
    verificationCode: {
      subject: '{code} est votre code de vérification',
      body: "Votre code de vérification est {code}. Il est valable 30 minutes. Si vous ne l'avez pas demandé, ignorez ce message."
    },
    bookingConfirmed: {
      subject: 'Votre rendez-vous avec {professional} est confirmé',
      body: "{service} avec {professional} : {when}.\n\nPour le modifier ou l'annuler, utilisez votre lien personnel :\n{link}\n\nConservez ce message : le lien est votre porte d'entrée."
    },
    bookingPending: {
      subject: 'Nous avons reçu votre demande pour {professional}',
      body: "{professional} va confirmer votre demande de {service} pour {when}. Rien n'est réservé tant que la confirmation n'est pas arrivée.\n\nVotre lien personnel :\n{link}"
    },
    bookingApproved: {
      subject: '{professional} a confirmé votre rendez-vous',
      body: "{service} avec {professional} : {when}.\n\nPour le modifier ou l'annuler, utilisez votre lien personnel :\n{link}"
    },
    bookingDeclined: {
      subject: "{professional} n'a pas pu confirmer votre demande",
      body: "{professional} n'a pas pu confirmer votre demande de {service} pour {when}. Vous pouvez choisir un autre horaire ici :\n{link}"
    },
    bookingCancelled: {
      subject: 'Votre rendez-vous avec {professional} a été annulé',
      body: '{professional} a annulé votre rendez-vous de {service} prévu pour {when}. Vous pouvez choisir un autre horaire ici :\n{link}'
    },
    bookingCancelledClosed: {
      subject: 'Votre rendez-vous avec {professional} a été annulé',
      body: '{professional} a annulé votre rendez-vous de {service} prévu pour {when} et ne prend plus de réservations en ligne : votre lien personnel ne fonctionne donc plus. Pour reprendre rendez-vous, contactez directement {professional}.'
    },
    bookingMoved: {
      subject: 'Votre rendez-vous avec {professional} a été déplacé',
      body: "{professional} a déplacé votre rendez-vous de {service} à {when}.\n\nSi cet horaire ne vous convient pas, utilisez votre lien personnel pour le modifier ou l'annuler :\n{link}"
    },
    bookingRestored: {
      subject: 'Votre rendez-vous avec {professional} est rétabli',
      body: '{professional} a rétabli votre rendez-vous de {service} : il reste prévu pour {when}, comme avant.\n\nPour le modifier ou l’annuler, utilisez votre lien personnel :\n{link}'
    },
    bookingUpdated: {
      subject: 'Votre rendez-vous avec {professional} a été mis à jour',
      body: '{professional} a mis à jour votre rendez-vous : c’est désormais {service}, toujours pour {when}.\n\nSi cela ne vous convient pas, utilisez votre lien personnel pour le modifier ou l’annuler :\n{link}'
    },
    bookingReminder: {
      subject: 'Demain : {service} avec {professional}',
      body: 'Petit rappel : {service} avec {professional}, {when}.\n\nBesoin de le déplacer ou de l’annuler ? Utilisez votre lien personnel :\n{link}'
    },
    rescheduleDeclined: {
      subject: '{professional} n\'a pas pu déplacer votre rendez-vous',
      body: '{professional} n\'a pas pu déplacer votre {service} à l\'horaire demandé. Votre rendez-vous reste le {when}.\n\nPour le voir ou demander un autre changement, utilisez votre lien personnel :\n{link}'
    },
    requestExpired: {
      subject: 'Votre demande à {professional} n\'a pas été confirmée à temps',
      body: 'Votre demande de {service} pour {when} n\'a pas été confirmée à temps : le créneau est de nouveau libre. Vous pouvez réserver à nouveau ici :\n{link}'
    },
    clientMoved: {
      subject: 'Vous avez déplacé votre rendez-vous avec {professional}',
      body: 'Votre rendez-vous de {service} avec {professional} est maintenant le {when}.\n\nPour le modifier ou l\'annuler, utilisez votre lien personnel :\n{link}'
    },
    clientCancelled: {
      subject: 'Vous avez annulé votre rendez-vous avec {professional}',
      body: 'Votre rendez-vous de {service} avec {professional} du {when} est annulé. Vous pouvez réserver un autre créneau ici :\n{link}'
    },
    clientAskedMove: {
      subject: 'Votre demande a été envoyée à {professional}',
      body: 'Vous avez demandé à {professional} de déplacer votre rendez-vous de {service}. Tant que {professional} n\'a pas répondu, votre rendez-vous reste le {when}.\n\nPour voir votre demande, utilisez votre lien personnel :\n{link}'
    }
  },
  de: {
    verificationCode: {
      subject: '{code} ist Ihr Bestätigungscode',
      body: 'Ihr Bestätigungscode lautet {code}. Er ist 30 Minuten gültig. Wenn Sie ihn nicht angefordert haben, ignorieren Sie diese Nachricht.'
    },
    bookingConfirmed: {
      subject: 'Ihr Termin bei {professional} ist bestätigt',
      body: '{service} bei {professional}: {when}.\n\nZum Ändern oder Absagen nutzen Sie Ihren persönlichen Link:\n{link}\n\nBewahren Sie diese Nachricht auf: Der Link ist Ihr Zugang.'
    },
    bookingPending: {
      subject: 'Wir haben Ihre Anfrage für {professional} erhalten',
      body: '{professional} bestätigt Ihre Anfrage für {service} am {when}. Bis zur Bestätigung ist nichts gebucht.\n\nIhr persönlicher Link:\n{link}'
    },
    bookingApproved: {
      subject: '{professional} hat Ihren Termin bestätigt',
      body: '{service} bei {professional}: {when}.\n\nZum Ändern oder Absagen nutzen Sie Ihren persönlichen Link:\n{link}'
    },
    bookingDeclined: {
      subject: '{professional} konnte Ihre Anfrage nicht bestätigen',
      body: '{professional} konnte Ihre Anfrage für {service} am {when} nicht bestätigen. Hier können Sie eine andere Zeit wählen:\n{link}'
    },
    bookingCancelled: {
      subject: 'Ihr Termin bei {professional} wurde abgesagt',
      body: '{professional} hat Ihren Termin für {service} am {when} abgesagt. Hier können Sie eine andere Zeit wählen:\n{link}'
    },
    bookingCancelledClosed: {
      subject: 'Ihr Termin bei {professional} wurde abgesagt',
      body: '{professional} hat Ihren Termin für {service} am {when} abgesagt und nimmt keine Online-Buchungen mehr an. Ihr persönlicher Link funktioniert deshalb nicht mehr. Für einen neuen Termin wenden Sie sich bitte direkt an {professional}.'
    },
    bookingMoved: {
      subject: 'Ihr Termin bei {professional} wurde verschoben',
      body: '{professional} hat Ihren Termin für {service} auf {when} verschoben.\n\nWenn diese Zeit nicht passt, ändern oder sagen Sie den Termin über Ihren persönlichen Link ab:\n{link}'
    },
    bookingRestored: {
      subject: 'Ihr Termin bei {professional} findet wieder statt',
      body: '{professional} hat die Absage zurückgenommen. Ihr Termin für {service} bleibt wie zuvor am {when}.\n\nZum Ändern oder Absagen nutzen Sie Ihren persönlichen Link:\n{link}'
    },
    bookingUpdated: {
      subject: 'Ihr Termin bei {professional} wurde aktualisiert',
      body: '{professional} hat Ihren Termin aktualisiert: Er ist jetzt für {service}, weiterhin am {when}.\n\nFalls das nicht passt, ändern oder sagen Sie ihn über Ihren persönlichen Link ab:\n{link}'
    },
    bookingReminder: {
      subject: 'Morgen: {service} bei {professional}',
      body: 'Zur Erinnerung: {service} bei {professional}, {when}.\n\nMöchten Sie den Termin verschieben oder absagen? Nutzen Sie Ihren persönlichen Link:\n{link}'
    },
    rescheduleDeclined: {
      subject: '{professional} konnte Ihren Termin nicht verschieben',
      body: '{professional} konnte Ihren Termin für {service} nicht auf die gewünschte Zeit verschieben. Ihr Termin bleibt am {when}.\n\nUm ihn anzusehen oder eine andere Änderung anzufragen, nutzen Sie Ihren persönlichen Link:\n{link}'
    },
    requestExpired: {
      subject: 'Ihre Anfrage bei {professional} wurde nicht rechtzeitig bestätigt',
      body: 'Ihre Anfrage für {service} am {when} wurde nicht rechtzeitig bestätigt, daher ist die Zeit wieder frei. Hier können Sie neu buchen:\n{link}'
    },
    clientMoved: {
      subject: 'Sie haben Ihren Termin bei {professional} verschoben',
      body: 'Ihr Termin für {service} bei {professional} ist jetzt am {when}.\n\nZum Ändern oder Absagen nutzen Sie Ihren persönlichen Link:\n{link}'
    },
    clientCancelled: {
      subject: 'Sie haben Ihren Termin bei {professional} abgesagt',
      body: 'Ihr Termin für {service} bei {professional} am {when} ist abgesagt. Hier können Sie eine andere Zeit buchen:\n{link}'
    },
    clientAskedMove: {
      subject: 'Ihre Anfrage ist bei {professional}',
      body: 'Sie haben {professional} gebeten, Ihren Termin für {service} zu verschieben. Bis {professional} antwortet, bleibt Ihr Termin am {when}.\n\nUm Ihre Anfrage anzusehen, nutzen Sie Ihren persönlichen Link:\n{link}'
    }
  },
  tr: {
    verificationCode: {
      subject: '{code} doğrulama kodunuzdur',
      body: 'Doğrulama kodunuz: {code}. 30 dakika geçerlidir. Siz istemediyseniz bu mesajı yok sayın.'
    },
    bookingConfirmed: {
      subject: '{professional} ile randevunuz onaylandı',
      body: '{service}, {professional}: {when}.\n\nDeğiştirmek veya iptal etmek için kişisel bağlantınızı kullanın:\n{link}\n\nBu mesajı saklayın: bağlantı sizin girişinizdir.'
    },
    bookingPending: {
      subject: '{professional} için talebinizi aldık',
      body: '{professional}, {when} için {service} talebinizi onaylayacak. Onaylanana kadar hiçbir şey ayrılmış değildir.\n\nKişisel bağlantınız:\n{link}'
    },
    bookingApproved: {
      subject: '{professional} randevunuzu onayladı',
      body: '{service}, {professional}: {when}.\n\nDeğiştirmek veya iptal etmek için kişisel bağlantınızı kullanın:\n{link}'
    },
    bookingDeclined: {
      subject: '{professional} talebinizi onaylayamadı',
      body: '{professional}, {when} için {service} talebinizi onaylayamadı. Başka bir zamanı buradan seçebilirsiniz:\n{link}'
    },
    bookingCancelled: {
      subject: '{professional} ile randevunuz iptal edildi',
      body: '{professional}, {when} tarihli {service} randevunuzu iptal etti. Başka bir zamanı buradan seçebilirsiniz:\n{link}'
    },
    bookingCancelledClosed: {
      subject: '{professional} ile randevunuz iptal edildi',
      body: '{professional}, {when} tarihli {service} randevunuzu iptal etti ve artık online randevu almıyor; bu nedenle kişisel bağlantınız artık çalışmıyor. Yeniden randevu için doğrudan {professional} ile iletişime geçin.'
    },
    bookingMoved: {
      subject: '{professional} ile randevunuz değişti',
      body: '{professional}, {service} randevunuzu {when} olarak değiştirdi.\n\nBu zaman uygun değilse kişisel bağlantınızla değiştirebilir veya iptal edebilirsiniz:\n{link}'
    },
    bookingRestored: {
      subject: '{professional} ile randevunuz yeniden geçerli',
      body: '{professional} iptali geri aldı. {service} randevunuz eskisi gibi {when} için geçerli.\n\nDeğiştirmek veya iptal etmek için kişisel bağlantınızı kullanın:\n{link}'
    },
    bookingUpdated: {
      subject: '{professional} ile randevunuz güncellendi',
      body: '{professional} randevunuzu güncelledi: artık {service}, yine {when} için.\n\nSize uygun değilse, değiştirmek veya iptal etmek için kişisel bağlantınızı kullanın:\n{link}'
    },
    bookingReminder: {
      subject: 'Yarın: {professional} ile {service}',
      body: 'Hatırlatma: {professional} ile {service}, {when}.\n\nErtelemeniz veya iptal etmeniz mi gerekiyor? Kişisel bağlantınızı kullanın:\n{link}'
    },
    rescheduleDeclined: {
      subject: '{professional} randevunuzu taşıyamadı',
      body: '{professional}, {service} randevunuzu istediğiniz saate taşıyamadı. Randevunuz {when} olarak kalıyor.\n\nGörmek veya başka bir değişiklik istemek için kişisel bağlantınızı kullanın:\n{link}'
    },
    requestExpired: {
      subject: '{professional} için talebiniz zamanında onaylanmadı',
      body: '{when} için {service} talebiniz zamanında onaylanmadı; bu saat yeniden boş. Buradan yeniden randevu alabilirsiniz:\n{link}'
    },
    clientMoved: {
      subject: '{professional} ile randevunuzu değiştirdiniz',
      body: '{professional} ile {service} randevunuz artık {when}.\n\nDeğiştirmek veya iptal etmek için kişisel bağlantınızı kullanın:\n{link}'
    },
    clientCancelled: {
      subject: '{professional} ile randevunuzu iptal ettiniz',
      body: '{professional} ile {when} tarihli {service} randevunuz iptal edildi. Buradan başka bir saat için randevu alabilirsiniz:\n{link}'
    },
    clientAskedMove: {
      subject: 'Talebiniz {professional} adlı uzmana iletildi',
      body: '{service} randevunuzun taşınmasını istediniz. {professional} yanıt verene kadar randevunuz {when} olarak kalıyor.\n\nTalebinizi görmek için kişisel bağlantınızı kullanın:\n{link}'
    }
  },
  id: {
    verificationCode: {
      subject: '{code} adalah kode verifikasi Anda',
      body: 'Kode verifikasi Anda adalah {code}. Berlaku selama 30 menit. Jika Anda tidak memintanya, abaikan pesan ini.'
    },
    bookingConfirmed: {
      subject: 'Janji temu Anda dengan {professional} sudah dikonfirmasi',
      body: '{service} dengan {professional}: {when}.\n\nUntuk mengubah atau membatalkan, gunakan tautan pribadi Anda:\n{link}\n\nSimpan pesan ini: tautan ini adalah jalan masuk Anda.'
    },
    bookingPending: {
      subject: 'Permintaan Anda untuk {professional} sudah kami terima',
      body: '{professional} akan mengonfirmasi permintaan {service} Anda untuk {when}. Belum ada yang terjadwal sampai dikonfirmasi.\n\nTautan pribadi Anda:\n{link}'
    },
    bookingApproved: {
      subject: '{professional} mengonfirmasi janji temu Anda',
      body: '{service} dengan {professional}: {when}.\n\nUntuk mengubah atau membatalkan, gunakan tautan pribadi Anda:\n{link}'
    },
    bookingDeclined: {
      subject: '{professional} belum bisa mengonfirmasi permintaan Anda',
      body: '{professional} belum bisa mengonfirmasi permintaan {service} Anda untuk {when}. Anda dapat memilih waktu lain di sini:\n{link}'
    },
    bookingCancelled: {
      subject: 'Janji temu Anda dengan {professional} dibatalkan',
      body: '{professional} membatalkan janji temu {service} Anda pada {when}. Anda dapat memilih waktu lain di sini:\n{link}'
    },
    bookingCancelledClosed: {
      subject: 'Janji temu Anda dengan {professional} dibatalkan',
      body: '{professional} membatalkan janji temu {service} Anda pada {when} dan tidak lagi menerima pemesanan online, jadi tautan pribadi Anda tidak berlaku lagi. Untuk membuat janji lagi, hubungi {professional} langsung.'
    },
    bookingMoved: {
      subject: 'Janji temu Anda dengan {professional} diubah',
      body: '{professional} memindahkan janji temu {service} Anda ke {when}.\n\nJika waktu itu tidak cocok, gunakan tautan pribadi Anda untuk mengubah atau membatalkan:\n{link}'
    },
    bookingRestored: {
      subject: 'Janji temu Anda dengan {professional} berlaku lagi',
      body: '{professional} mengembalikan janji temu {service} Anda: tetap pada {when}, seperti sebelumnya.\n\nUntuk mengubah atau membatalkan, gunakan tautan pribadi Anda:\n{link}'
    },
    bookingUpdated: {
      subject: 'Janji temu Anda dengan {professional} diperbarui',
      body: '{professional} memperbarui janji temu Anda: sekarang {service}, tetap pada {when}.\n\nJika tidak cocok, gunakan tautan pribadi Anda untuk mengubah atau membatalkan:\n{link}'
    },
    bookingReminder: {
      subject: 'Besok: {service} dengan {professional}',
      body: 'Pengingat: {service} dengan {professional}, {when}.\n\nPerlu menjadwalkan ulang atau membatalkan? Gunakan tautan pribadi Anda:\n{link}'
    },
    rescheduleDeclined: {
      subject: '{professional} belum bisa memindahkan janji temu Anda',
      body: '{professional} belum bisa memindahkan janji temu {service} Anda ke waktu yang Anda minta. Janji temu Anda tetap pada {when}.\n\nUntuk melihatnya atau meminta perubahan lain, gunakan tautan pribadi Anda:\n{link}'
    },
    requestExpired: {
      subject: 'Permintaan Anda kepada {professional} tidak dikonfirmasi tepat waktu',
      body: 'Permintaan {service} Anda untuk {when} tidak dikonfirmasi tepat waktu, jadi waktu itu kembali kosong. Anda dapat memesan lagi di sini:\n{link}'
    },
    clientMoved: {
      subject: 'Anda memindahkan janji temu dengan {professional}',
      body: 'Janji temu {service} Anda dengan {professional} sekarang pada {when}.\n\nUntuk mengubah atau membatalkan, gunakan tautan pribadi Anda:\n{link}'
    },
    clientCancelled: {
      subject: 'Anda membatalkan janji temu dengan {professional}',
      body: 'Janji temu {service} Anda dengan {professional} pada {when} sudah dibatalkan. Anda dapat memesan waktu lain di sini:\n{link}'
    },
    clientAskedMove: {
      subject: 'Permintaan Anda sudah dikirim ke {professional}',
      body: 'Anda meminta {professional} memindahkan janji temu {service} Anda. Sampai {professional} menjawab, janji temu Anda tetap pada {when}.\n\nUntuk melihat permintaan Anda, gunakan tautan pribadi Anda:\n{link}'
    }
  },
  hi: {
    verificationCode: {
      subject: '{code} आपका सत्यापन कोड है',
      body: 'आपका सत्यापन कोड {code} है। यह 30 मिनट तक मान्य है। अगर आपने इसे नहीं माँगा है, तो इस संदेश को अनदेखा करें।'
    },
    bookingConfirmed: {
      subject: '{professional} के साथ आपकी अपॉइंटमेंट पक्की हो गई है',
      body: '{service}, {professional} के साथ: {when}।\n\nबदलने या रद्द करने के लिए अपना निजी लिंक इस्तेमाल करें:\n{link}\n\nयह संदेश सँभालकर रखें: यह लिंक ही आपका रास्ता है।'
    },
    bookingPending: {
      subject: '{professional} के लिए आपका अनुरोध मिल गया',
      body: '{professional}, {when} के लिए आपके {service} अनुरोध की पुष्टि करेंगे। पुष्टि होने तक कुछ भी बुक नहीं है।\n\nआपका निजी लिंक:\n{link}'
    },
    bookingApproved: {
      subject: '{professional} ने आपकी अपॉइंटमेंट की पुष्टि की',
      body: '{service}, {professional} के साथ: {when}।\n\nबदलने या रद्द करने के लिए अपना निजी लिंक इस्तेमाल करें:\n{link}'
    },
    bookingDeclined: {
      subject: '{professional} आपके अनुरोध की पुष्टि नहीं कर सके',
      body: '{professional}, {when} के लिए आपके {service} अनुरोध की पुष्टि नहीं कर सके। आप यहाँ दूसरा समय चुन सकते हैं:\n{link}'
    },
    bookingCancelled: {
      subject: '{professional} के साथ आपकी अपॉइंटमेंट रद्द हो गई',
      body: '{professional} ने {when} की आपकी {service} अपॉइंटमेंट रद्द कर दी है। आप यहाँ दूसरा समय चुन सकते हैं:\n{link}'
    },
    bookingCancelledClosed: {
      subject: '{professional} के साथ आपकी अपॉइंटमेंट रद्द हो गई',
      body: '{professional} ने {when} की आपकी {service} अपॉइंटमेंट रद्द कर दी है और अब ऑनलाइन बुकिंग नहीं लेते, इसलिए आपका निजी लिंक अब काम नहीं करता। फिर से बुक करने के लिए सीधे {professional} से संपर्क करें।'
    },
    bookingMoved: {
      subject: '{professional} के साथ आपकी अपॉइंटमेंट बदल गई',
      body: '{professional} ने आपकी {service} अपॉइंटमेंट {when} पर कर दी है।\n\nअगर यह समय ठीक न हो, तो अपने निजी लिंक से इसे बदलें या रद्द करें:\n{link}'
    },
    bookingRestored: {
      subject: '{professional} के साथ आपकी अपॉइंटमेंट फिर से तय है',
      body: '{professional} ने रद्दीकरण वापस ले लिया है। आपकी {service} अपॉइंटमेंट पहले की तरह {when} को है।\n\nबदलने या रद्द करने के लिए अपना निजी लिंक इस्तेमाल करें:\n{link}'
    },
    bookingUpdated: {
      subject: '{professional} के साथ आपकी अपॉइंटमेंट अपडेट हुई',
      body: '{professional} ने आपकी अपॉइंटमेंट अपडेट की है: अब सेवा {service} है, और अपॉइंटमेंट पहले की तरह {when} को ही है।\n\nअगर यह ठीक न लगे, तो बदलने या रद्द करने के लिए अपना निजी लिंक इस्तेमाल करें:\n{link}'
    },
    bookingReminder: {
      subject: 'कल: {professional} के साथ {service}',
      body: 'याद दिला रहे हैं: {professional} के साथ {service}, {when}।\n\nसमय बदलना या रद्द करना है? अपना निजी लिंक इस्तेमाल करें:\n{link}'
    },
    rescheduleDeclined: {
      subject: '{professional} आपकी अपॉइंटमेंट का समय नहीं बदल सके',
      body: '{professional} आपकी {service} अपॉइंटमेंट को आपके माँगे समय पर नहीं बदल सके। आपकी अपॉइंटमेंट {when} पर ही है।\n\nइसे देखने या कोई और बदलाव माँगने के लिए अपना निजी लिंक इस्तेमाल करें:\n{link}'
    },
    requestExpired: {
      subject: '{professional} के लिए आपके अनुरोध की समय पर पुष्टि नहीं हुई',
      body: '{when} के लिए आपके {service} अनुरोध की समय पर पुष्टि नहीं हुई, इसलिए वह समय फिर से खाली है। आप यहाँ फिर से बुक कर सकते हैं:\n{link}'
    },
    clientMoved: {
      subject: 'आपने {professional} के साथ अपनी अपॉइंटमेंट बदल दी',
      body: '{professional} के साथ आपकी {service} अपॉइंटमेंट अब {when} पर है।\n\nबदलने या रद्द करने के लिए अपना निजी लिंक इस्तेमाल करें:\n{link}'
    },
    clientCancelled: {
      subject: 'आपने {professional} के साथ अपनी अपॉइंटमेंट रद्द कर दी',
      body: '{professional} के साथ {when} की आपकी {service} अपॉइंटमेंट रद्द हो गई है। आप यहाँ दूसरा समय बुक कर सकते हैं:\n{link}'
    },
    clientAskedMove: {
      subject: 'आपका अनुरोध {professional} को भेज दिया गया है',
      body: 'आपने {professional} से अपनी {service} अपॉइंटमेंट का समय बदलने को कहा है। जब तक {professional} जवाब नहीं देते, आपकी अपॉइंटमेंट {when} पर ही है।\n\nअपना अनुरोध देखने के लिए अपना निजी लिंक इस्तेमाल करें:\n{link}'
    }
  },
  ar: {
    verificationCode: {
      subject: '{code} هو رمز التحقق الخاص بك',
      body: 'رمز التحقق الخاص بك هو {code}. صالح لمدة 30 دقيقة. إذا لم يكن هذا الطلب منك، يمكن تجاهل هذه الرسالة.'
    },
    bookingConfirmed: {
      subject: 'تم تأكيد موعدك مع {professional}',
      body: '{service} مع {professional}: {when}.\n\nلتغيير الموعد أو إلغائه، يمكن استخدام رابطك الشخصي:\n{link}\n\nيُرجى الاحتفاظ بهذه الرسالة: الرابط هو مدخلك.'
    },
    bookingPending: {
      subject: 'استلمنا طلبك لدى {professional}',
      body: 'سيؤكد {professional} طلب {service} الخاص بك في {when}. لا يوجد حجز قبل التأكيد.\n\nرابطك الشخصي:\n{link}'
    },
    bookingApproved: {
      subject: 'أكّد {professional} موعدك',
      body: '{service} مع {professional}: {when}.\n\nلتغيير الموعد أو إلغائه، يمكن استخدام رابطك الشخصي:\n{link}'
    },
    bookingDeclined: {
      subject: 'تعذّر على {professional} تأكيد طلبك',
      body: 'تعذّر على {professional} تأكيد طلب {service} الخاص بك في {when}. يمكنك اختيار وقت آخر هنا:\n{link}'
    },
    bookingCancelled: {
      subject: 'تم إلغاء موعدك مع {professional}',
      body: 'ألغى {professional} موعد {service} الخاص بك في {when}. يمكنك اختيار وقت آخر هنا:\n{link}'
    },
    bookingCancelledClosed: {
      subject: 'تم إلغاء موعدك مع {professional}',
      body: 'ألغى {professional} موعد {service} الخاص بك في {when} ولم يعد يستقبل الحجوزات عبر الإنترنت، لذا لم يعد رابطك الشخصي يعمل. لحجز موعد جديد، يُرجى التواصل مع {professional} مباشرةً.'
    },
    bookingMoved: {
      subject: 'تم تغيير موعدك مع {professional}',
      body: 'نقل {professional} موعد {service} الخاص بك إلى {when}.\n\nإذا لم يناسبك هذا الوقت، يمكن استخدام رابطك الشخصي لتغييره أو إلغائه:\n{link}'
    },
    bookingRestored: {
      subject: 'عاد موعدك مع {professional}',
      body: 'تراجع {professional} عن الإلغاء. موعد {service} الخاص بك قائم في {when} كما كان.\n\nللتغيير أو الإلغاء، يمكن استخدام رابطك الشخصي:\n{link}'
    },
    bookingUpdated: {
      subject: 'تم تحديث موعدك مع {professional}',
      body: 'حدّث {professional} موعدك: الخدمة الآن {service}، والموعد كما هو في {when}.\n\nإن لم يناسبك ذلك، يمكن استخدام رابطك الشخصي للتغيير أو الإلغاء:\n{link}'
    },
    bookingReminder: {
      subject: 'غدًا: {service} مع {professional}',
      body: 'تذكير: {service} مع {professional}، {when}.\n\nتغيير الموعد أو إلغاؤه؟ يمكن استخدام رابطك الشخصي:\n{link}'
    },
    rescheduleDeclined: {
      subject: 'تعذّر على {professional} تغيير موعدك',
      body: 'تعذّر على {professional} نقل موعد {service} إلى الوقت المطلوب. يبقى موعدك في {when}.\n\nلعرضه أو طلب تغيير آخر، يمكن استخدام رابطك الشخصي:\n{link}'
    },
    requestExpired: {
      subject: 'لم يُؤكَّد طلبك لدى {professional} في الوقت المناسب',
      body: 'لم يُؤكَّد طلب {service} الخاص بك في {when} في الوقت المناسب، لذلك أصبح هذا الوقت متاحًا من جديد. يمكن الحجز مرة أخرى من هنا:\n{link}'
    },
    clientMoved: {
      subject: 'تم نقل موعدك مع {professional} بناءً على طلبك',
      body: 'أصبح موعد {service} مع {professional} في {when}.\n\nلتغيير الموعد أو إلغائه، يمكن استخدام رابطك الشخصي:\n{link}'
    },
    clientCancelled: {
      subject: 'تم إلغاء موعدك مع {professional} بناءً على طلبك',
      body: 'تم إلغاء موعد {service} مع {professional} في {when}. يمكن حجز وقت آخر من هنا:\n{link}'
    },
    clientAskedMove: {
      subject: 'تم إرسال طلبك إلى {professional}',
      body: 'وصل إلى {professional} طلب نقل موعد {service}. إلى أن يصل الرد، يبقى موعدك في {when}.\n\nلعرض الطلب، يمكن استخدام رابطك الشخصي:\n{link}'
    }
  }
};

/**
 * The words around the parts every booking e-mail may add (owner, 2026-10-11): the heading of where she works, the
 * names of the two map apps (each language's own name for Apple's), and the button to the personal link. Client-facing
 * register, like the bodies above.
 */
export interface EmailLabels {
  place: string;
  appleMaps: string;
  googleMaps: string;
  changeOrCancel: string;
  /** The button to the booking page (a time to choose), in place of its address in the HTML part. */
  chooseTime: string;
  /** D116: under "Where" for a home visit, when her page has a WhatsApp number. `{professional}` is her name. */
  homeVisit: string;
  /** D116: the same without a WhatsApp number on her page. */
  homeVisitNoWhatsApp: string;
}

export const EMAIL_LABELS: Record<WrittenLocale, EmailLabels> = {
  'pt-BR': { place: 'Onde', appleMaps: 'Mapas da Apple', googleMaps: 'Google Maps', changeOrCancel: 'Remarcar ou cancelar', chooseTime: 'Escolher um horário', homeVisit: 'Em domicílio. {professional} vai te chamar no WhatsApp para pegar o endereço.', homeVisitNoWhatsApp: 'Em domicílio. {professional} vai entrar em contato para pegar o endereço.' },
  'pt-PT': { place: 'Onde', appleMaps: 'Mapas da Apple', googleMaps: 'Google Maps', changeOrCancel: 'Alterar ou desmarcar', chooseTime: 'Escolher um horário', homeVisit: 'Ao domicílio. {professional} vai enviar-lhe mensagem no WhatsApp a pedir a morada.', homeVisitNoWhatsApp: 'Ao domicílio. {professional} vai entrar em contacto consigo para pedir a morada.' },
  'es-MX': { place: 'Dónde', appleMaps: 'Mapas de Apple', googleMaps: 'Google Maps', changeOrCancel: 'Cambiar o cancelar', chooseTime: 'Elegir un horario', homeVisit: 'A domicilio. {professional} te escribirá por WhatsApp para pedirte la dirección.', homeVisitNoWhatsApp: 'A domicilio. {professional} te contactará para pedirte la dirección.' },
  es: { place: 'Dónde', appleMaps: 'Mapas de Apple', googleMaps: 'Google Maps', changeOrCancel: 'Cambiar o cancelar', chooseTime: 'Elegir una hora', homeVisit: 'A domicilio. {professional} te escribirá por WhatsApp para pedirte la dirección.', homeVisitNoWhatsApp: 'A domicilio. {professional} se pondrá en contacto contigo para pedirte la dirección.' },
  en: { place: 'Where', appleMaps: 'Apple Maps', googleMaps: 'Google Maps', changeOrCancel: 'Change or cancel', chooseTime: 'Choose a time', homeVisit: 'At your home. {professional} will message you on WhatsApp for your address.', homeVisitNoWhatsApp: 'At your home. {professional} will message you for your address.' },
  it: { place: 'Dove', appleMaps: 'Mappe di Apple', googleMaps: 'Google Maps', changeOrCancel: 'Sposta o annulla', chooseTime: 'Scegli un orario', homeVisit: 'A domicilio. {professional} ti scriverà su WhatsApp per chiederti l\'indirizzo.', homeVisitNoWhatsApp: 'A domicilio. {professional} ti contatterà per chiederti l\'indirizzo.' },
  fr: { place: 'Où', appleMaps: "Plans d'Apple", googleMaps: 'Google Maps', changeOrCancel: 'Déplacer ou annuler', chooseTime: 'Choisir un créneau', homeVisit: 'À domicile. {professional} vous écrira sur WhatsApp pour vous demander votre adresse.', homeVisitNoWhatsApp: 'À domicile. {professional} vous contactera pour vous demander votre adresse.' },
  de: { place: 'Wo', appleMaps: 'Apple Karten', googleMaps: 'Google Maps', changeOrCancel: 'Verschieben oder absagen', chooseTime: 'Termin wählen', homeVisit: 'Bei Ihnen zu Hause. {professional} fragt Sie per WhatsApp noch nach Ihrer Adresse.', homeVisitNoWhatsApp: 'Bei Ihnen zu Hause. {professional} fragt Sie noch nach Ihrer Adresse.' },
  tr: { place: 'Nerede', appleMaps: 'Apple Haritalar', googleMaps: 'Google Haritalar', changeOrCancel: 'Ertele veya iptal et', chooseTime: 'Saat seç', homeVisit: 'Evinizde. {professional}, adresinizi almak için size WhatsApp\'tan yazacak.', homeVisitNoWhatsApp: 'Evinizde. {professional}, adresinizi almak için sizinle iletişime geçecek.' },
  id: { place: 'Lokasi', appleMaps: 'Apple Maps', googleMaps: 'Google Maps', changeOrCancel: 'Jadwalkan ulang atau batalkan', chooseTime: 'Pilih waktu', homeVisit: 'Di rumah Anda. {professional} akan mengirim pesan WhatsApp untuk menanyakan alamat Anda.', homeVisitNoWhatsApp: 'Di rumah Anda. {professional} akan menghubungi Anda untuk menanyakan alamat.' },
  hi: { place: 'कहाँ', appleMaps: 'Apple Maps', googleMaps: 'Google Maps', changeOrCancel: 'बदलें या रद्द करें', chooseTime: 'समय चुनें', homeVisit: 'आपके घर पर। {professional} आपका पता पूछने के लिए WhatsApp पर संदेश भेजेंगे।', homeVisitNoWhatsApp: 'आपके घर पर। {professional} आपका पता पूछने के लिए आपसे संपर्क करेंगे।' },
  ar: { place: 'المكان', appleMaps: 'خرائط Apple', googleMaps: 'خرائط Google', changeOrCancel: 'تغيير الموعد أو إلغاؤه', chooseTime: 'اختيار موعد', homeVisit: 'في منزلك. ستصلك رسالة من {professional} عبر واتساب لطلب عنوانك.', homeVisitNoWhatsApp: 'في منزلك. ستصلك رسالة من {professional} لطلب عنوانك.' }
};

export function emailLabelsFor(locale: LocaleId): EmailLabels {
  const written: WrittenLocale = locale === 'es-419' || locale === 'en-GB' ? EMAIL_LOCALE_FALLBACK[locale] : locale;
  const labels = EMAIL_LABELS[written];
  if (locale !== 'en-GB') return labels;
  return {
    place: britishSpelling(labels.place),
    appleMaps: labels.appleMaps,
    googleMaps: labels.googleMaps,
    changeOrCancel: britishSpelling(labels.changeOrCancel),
    chooseTime: britishSpelling(labels.chooseTime),
    homeVisit: britishSpelling(labels.homeVisit),
    homeVisitNoWhatsApp: britishSpelling(labels.homeVisitNoWhatsApp)
  };
}

export function emailTextsFor(locale: LocaleId): EmailTexts {
  const written: WrittenLocale = locale === 'es-419' || locale === 'en-GB' ? EMAIL_LOCALE_FALLBACK[locale] : locale;
  const texts = EMAIL_TEXTS[written];
  if (locale !== 'en-GB') return texts;
  return Object.fromEntries(
    EMAIL_TEMPLATE_IDS.map((id) => {
      const { subject, body, preheader } = texts[id];
      const british: EmailText = { subject: britishSpelling(subject), body: britishSpelling(body) };
      if (preheader !== undefined) british.preheader = britishSpelling(preheader);
      return [id, british];
    })
  ) as EmailTexts;
}
