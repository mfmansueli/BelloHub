//
//  FormsWrittenByVersion1.swift
//  BelloHubTests
//

/// Her forms, a link and an answer exactly as the first shipped version wrote them in the vault (printed by that
/// version's own code, synthetic data). Never edited: it stands for what is already on her iPhone.
enum FormsWrittenByVersion1 {
    static let form = """
        {"createdAt":811692800,"details":"About two minutes.","firstCreatedAt":811692800,\
        "formID":"00000000-0000-4000-8000-000000000001",\
        "indicators":[{"id":"00000000-0000-4000-8000-000000000900","name":"Total",\
        "ranges":[{"id":"00000000-0000-4000-8000-000000000901","name":"Low","note":"","start":0},\
        {"id":"00000000-0000-4000-8000-000000000902","name":"High","note":"Ask about products","start":2}]}],\
        "questions":[{"id":"00000000-0000-4000-8000-000000000010","isRequired":true,"kind":"single",\
        "options":[{"id":"00000000-0000-4000-8000-000000000011","text":"Comfortable","values":[]},\
        {"id":"00000000-0000-4000-8000-000000000012","text":"Tight",\
        "values":[{"indicatorID":"00000000-0000-4000-8000-000000000900","points":2}]}],\
        "text":"How does your skin feel?"},{"id":"00000000-0000-4000-8000-000000000020","isRequired":false,\
        "kind":"text","options":[],"text":"Anything else?"}],"scoresPoints":true,\
        "templateKey":"skinFollowUp","title":"Skin follow-up","updatedAt":811692800,"usedAt":811692800,\
        "version":2}
        """

    static let link = """
        {"answerID":"00000000-0000-4000-8000-000000000040","answeredAt":811692800,\
        "clientID":"00000000-0000-4000-8000-000000000500","createdAt":811692800,"expiresAt":812902400,\
        "id":"00000000-0000-4000-8000-000000000030","questionCount":2,"sharedAt":811692800,\
        "sharedVia":"whatsApp","target":{"custom":{"formID":"00000000-0000-4000-8000-000000000001",\
        "version":2}},"title":"Skin follow-up"}
        """

    static let healthLink = """
        {"clientID":"00000000-0000-4000-8000-000000000500","createdAt":811692800,"expiresAt":812902400,\
        "id":"00000000-0000-4000-8000-000000000031","questionCount":5,"target":{"health":{"version":1}},\
        "title":""}
        """

    static let response = """
        {"clientID":"00000000-0000-4000-8000-000000000500","decision":"updateField",\
        "formID":"00000000-0000-4000-8000-000000000001","id":"00000000-0000-4000-8000-000000000040",\
        "linkID":"00000000-0000-4000-8000-000000000030","receivedAt":811692800,"reviewedAt":811692800,\
        "sourceItemID":"item-1","submittedAt":811692800,"version":2}
        """

    static let responseSealed = """
        {"answers":[{"questionID":"00000000-0000-4000-8000-000000000010",\
        "value":{"choices":["00000000-0000-4000-8000-000000000012"]}},\
        {"questionID":"00000000-0000-4000-8000-000000000020","value":{"text":"Sun lately"}}],\
        "fieldUpdates":[{"after":{"key":"routine","kind":"text","name":"Home routine","value":"Gel"},\
        "at":811692800,"before":{"key":"routine","kind":"text","name":"Home routine","value":"Soap"}}],\
        "note":"Asked about sun"}
        """
}
