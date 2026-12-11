#!/usr/bin/env python3
"""Fails when a layout-round fix is undone anywhere in the app (owner, 2026-11-28: every improvement covers every
screen). Each rule names the shared piece to use instead. Run by check-warnings.sh; run alone with
scripts/check-ui-patterns.sh.

Rules: 1 destructive swipe tint (SwipePalette), 2 focus ring (.fieldBorder), 3 circle photo (Avatar), 4 menu picker
(MenuRow), 5 word after a Spacer (ListRowContent / LabelValueLayout), 6 segmented picker (SegmentedChoiceRow), 7 swipe
Delete that asks (SwipeDeleteButton), 8 question next to what asked (anchoredConfirmation, anchor: .row,
confirmationRow), 9 every sheet and full-screen cover one surface edge to edge (belloSheet, belloFullScreenCover),
10 a label and its value or a title and its end only through the shared rows (LabeledValueRow, SectionHeader,
FieldHeader, CardMetaLine, LineWithAction), 11 a section title only through SectionHeader (D139a), 12 a stepper row only through StepperRow (D139m), 13 a switch row only through ToggleRow (D139n),
14 a phone number only as people write it (PhoneFormatter.shown), 15 one search (belloSearch, D151), 16 one bar (the
soft edge and the veil are set once in the design system, D152), 17 a sheet's own header stays (pinnedHeader, D152),
18 the four large tab titles (inlineLarge, D153), 19 an icon tile names its area, never a color (D158),
20 a row of a list of people only through PersonRow (D160), 21 registering or continuing a visit is Icon.register,
never the pencil (D167), 22 a symbol only through Icon (D167), 23 the mist through screenMist (D270), 24 choices
as a checked list, not option cards (D274), 25 a failure as a notice, not a system alert (D275), 26 an editor's Cancel
and Save through editorToolbar (D271)."""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
APP = ROOT / "BelloHub"
# The shared row components own their own HStacks (rule 5).
SHARED_ROWS = ("DesignSystem/Components/ListRowContent.swift", "DesignSystem/Components/LabelValueLayout.swift")
# What counts as a word at the end of a row: a text, a status chip, a button or link with words.
WORD_AFTER = r"\bText\(|Chip\(|\.belloLink|\.belloChip"
# The system segmented control, which no file uses since D187 (rule 6).
SEGMENTED = r"\.pickerStyle\(\s*(?:\.segmented|SegmentedPickerStyle\(\))\s*\)"
# The one owner of the system question, which opens it next to what asked (rule 8).
CONFIRMATION_OWNER = "DesignSystem/Components/AnchoredConfirmation.swift"
SWIPE_DELETE_OWNER = "DesignSystem/Components/SwipeDeleteButton.swift"
# Raw switches a screen may keep (rule 13), each with why: a row with two controls (the words open an editor, the
# switch is its own control), which stacks the switch under the words at the accessibility sizes itself.
TOGGLE_ALLOWED = {
    "Screens/Services/AddOns/Rows/AddOnRow.swift": "two controls; stacks at the accessibility sizes",
    "Screens/Availability/Rows/WeekdayRow.swift": "two controls; stacks at the accessibility sizes",
}
# The shared rows that may lay out a pair themselves (rule 10, D139a); everything else under Screens/ uses them. One
# exception: a service row's price may be a word ("On request") beside the name, which no shared row draws.
PAIR_OWNERS = ("Screens/Shared/Fields/MenuRow.swift", "Screens/Shared/Fields/LabeledFieldRow.swift",
               "Screens/Shared/Choice/ChoiceRow.swift", "Screens/Services/Rows/ServiceRow.swift")
# The one search (rule 15), and the one screen that keeps its field open because it is empty before she types.
SEARCH_OWNERS = ("DesignSystem/Styles/View+BelloSearch.swift", "Screens/Shared/Workplace/AddressSearchSheet.swift")
# An icon on a wash of its own is an icon tile, which names its area (rule 19). What a screen may still draw by hand,
# each with why.
WASH_ICON_ALLOWED = {
    "Screens/Locked/LockedView.swift": "the seal of a whole screen, not a row's tile",
    "Screens/Treatment/Steps/OrganizingStepView.swift": "the seal of a whole screen, not a row's tile",
    "Screens/Treatment/Steps/ListeningStepView.swift": "the microphone of a whole screen, not a row's tile",
    "Screens/Calendar/Day/RememberChip.swift": "a chip that says a state (something to remember)",
    "Screens/Welcome/Loop/WelcomeLoopPauseButton.swift": "a round media control (pause and play), not a row's tile",
}
WASH_ICON = (r"\bImage\(icon:[^\n]*(?:\n[ \t]*(?:\.|//)[^\n]*){0,7}?\n[ \t]*\.background\(\s*(?:\n\s*)?"
             r"Palette\.\w*(?:Wash|Fill|Bg)\b")
# `tone: .neutral` is also the tone of a line of words, which is not an icon tile.
RAW_TINT = (r"\btint:\s*\.(?:rose|sage|peach|neutral|sand|coral)\b|\btone:\s*\.(?:rose|sage|peach|sand|coral)\b"
            r"|\bAreaPalette\.")
# A row with a person's picture is PersonRow (rule 20). The rest are not lists of people: one person's own card, or a
# visit with its time at the end.
PERSON_ROW_ALLOWED = (
    "Screens/Shared/Avatar/", "Screens/Shared/FormLink/FormSendContentView.swift", "Screens/Shared/Client/ClientSummaryHeader.swift",
)
PERSON_ROW = r"\bListRowContent\((?:[^\n]*\n){1,4}?\s*(?:Photo)?Avatar\("
# Registering or continuing a visit drawn with the pencil (rule 21): the action's case beside the icon in a table or a
# switch, or a register text within the same control, before or after its icon.
REGISTER_TEXT = (r'"(?:clientRecord\.(?:register|action\.register)|visitDetail\.draft\.continue|beforeVisit\.noteThatDay'
                 r'|appointment\.register\.now|home\.(?:records\.(?:continue|register)|quick\.registerVisit'
                 r'|toSort\.records?|today\.unfinished)|alerts\.records\.(?:draft|unwritten)\.title)"')
EDIT_ICON = r"\.(?:pencil|compose)\b"
REGISTER_PENCIL = (
    rf"\.(?:registerVisit|continueRecord|register)\s*:\s*{EDIT_ICON}",
    rf"{REGISTER_TEXT}[^\n]*(?:\n[^\n]*){{0,2}}?{EDIT_ICON}",
    rf"{EDIT_ICON}[^\n]*(?:\n[^\n]*){{0,2}}?{REGISTER_TEXT}",
)
# A symbol named by its text (rule 22); Icon.swift is the one place that may.
ICON_OWNER = "DesignSystem/Tokens/Icon.swift"
RAW_SYMBOL = r'(?<!var )\bsystem(?:Name|Image):(?![^\n]*\.symbolName)'
# What only the design system may set on a bar or a scroll edge (rule 16).
BAR_SETTING = r"\.(?:scrollEdgeEffectStyle|toolbarBackground|toolbarBackgroundVisibility)\(|\bUINavigationBar(?:Appearance)?\b"
# The tabs with a large title (rule 18).
LARGE_TITLE_TABS = ("Screens/Clients/ClientsView.swift", "Screens/Calendar/CalendarContentView.swift",
                    "Screens/Alerts/AlertsContentView.swift", "Screens/More/MoreView.swift")
# A stored phone number handed to the screen as it is kept (rule 14).
RAW_PHONE = (r"[pP]hone(?:E164)?\)?\.map\(\s*BidiIsolate\.wrapLeftToRight\s*\)"
             r"|BidiIsolate\.wrapLeftToRight\(\s*(?:\w+\.)*\w*[pP]hone(?:E164)?\s*\)")
# The one owner of the sheet presentation, which gives every sheet the app's background (rule 9).
SHEET_OWNER = "DesignSystem/Components/BelloSheet.swift"
BARE_PRESENTATION = re.compile(r"(?<!\w)\.?(sheet|fullScreenCover)\(\s*(?:isPresented|item)\s*:")
# Views that hold a whole screen, a list or a group of controls: a question on one points at its middle (rule 8).
CONTAINERS = {"ScrollView", "List", "Form", "VStack", "LazyVStack", "HStack", "LazyHStack", "ZStack", "Group",
              "NavigationStack", "NavigationSplitView", "TabView", "GeometryReader", "ScrollViewReader", "Section",
              "ForEach", "Grid", "LazyVGrid", "LazyHGrid", "ViewThatFits", "if", "switch"}
CONTAINER_SUFFIXES = ("View", "Card", "Section", "Content", "Stack", "Grid")


# The brand's mist behind a screen by hand (rule 23): `screenMist()` says it once (D270). The screens that still pair it
# by hand, moved by their tracks (master build plan W3 to W5); a new file may not.
MIST_BY_HAND = re.compile(r"\.background\s*\{\s*MistBackdrop\(\)\s*\}")
MIST_BY_HAND_ALLOWED = (
    "Screens/Alerts/AlertsContentView.swift",
    "Screens/Appearance/AppearanceView.swift",
    "Screens/Clients/Profile/Cover/ClientCoverSkeleton.swift",
    "Screens/FollowUps/FollowUpsContentView.swift",
    "Screens/Home/Card/HomeActionRow.swift",
    "Screens/Home/HomeContentView.swift",
    "Screens/Home/Offers/HomeOfferCard.swift",
    "Screens/More/MoreView.swift",
    "Screens/Onboarding/OnboardingView.swift",
    "Screens/Plan/PlanContentView.swift",
    "Screens/SendQueue/SendQueueContentView.swift",
    "Screens/Shared/Agenda/ToClose/VisitToCloseButtons.swift",
    "Screens/Shared/Settings/ProfileHeaderLabel.swift",
    "Screens/SignIn/SignInView.swift",
    "Screens/Welcome/WelcomeView.swift",
)
# Option cards (rule 24): a checked list is InlineChoiceList / InlineChoiceRow (D274). ChoiceCard leaves in W7; these
# callers move with their tracks (A: policy, workplace; D: cancel, no-show, block time; E and onboarding: profession).
CHOICE_CARD_ALLOWED = (
    "Screens/Appointments/Cancel/CancelAppointmentContentView.swift",
    "Screens/Appointments/NoShow/NoShowMarkContentView.swift",
    "Screens/BookingSettings/CancelPolicy/CancelPolicyView.swift",
    "Screens/BookingSettings/NoShowPolicy/NoShowPolicyView.swift",
    "Screens/BookingSettings/Workplace/WorkplaceView.swift",
    "Screens/Calendar/BlockTime/BlockTimeVisitsSection.swift",
    "Screens/Shared/Professions/ProfessionChoiceGrid.swift",
    "Screens/Shared/Workplace/WorkplaceModeCards.swift",
)
# System alerts (rule 25): a failure is a FailureNotice / failureNotice (D275). Alerts that name something stay (the
# first three); the rest are failure alerts that their tracks turn into the notice (C1: clients; C2: Alerts and the
# appointment; B: saved options; forms review).
ALERT_NAMING = (
    "Screens/Services/Categories/NewServiceCategoryAlert.swift",
    "Screens/Services/Categories/ServiceCategoryRenameAlert.swift",
    "Screens/Clients/Form/ClientTagList.swift",
)
ALERT_FAILURE_NOT_YET_MOVED = (
    "Screens/Alerts/AlertsContentView.swift",
    "Screens/Alerts/Sections/UnprovenBookingsCard.swift",
    "Screens/Appointments/AppointmentContentView.swift",
    "Screens/Appointments/Edit/EditAppointmentContent.swift",
    "Screens/Clients/ClientsView.swift",
    "Screens/Clients/Form/ClientDeleteDataRow.swift",
    "Screens/Clients/Form/ClientEditView.swift",
    "Screens/Clients/Form/ClientMergeSheet.swift",
    "Screens/Clients/Form/NewClientView.swift",
    "Screens/Clients/Knowledge/ClientKnowledgeView.swift",
    "Screens/Clients/Profile/ClientProfileView.swift",
    "Screens/Forms/Review/FormResponseReviewContentView.swift",
    "Screens/Personalization/SavedAnswerListView.swift",
    "Screens/Personalization/Sheets/SavedOptionEditing.swift",
)
# An editor's Cancel, its question and the swipe lock by hand (rule 26): `editorToolbar` owns all three (D271). The
# editors that still build them, moved by their tracks; a sheet with its own header (SheetHeader) keeps its question.
EDITOR_BY_HAND = re.compile(r"\.interactiveDismissDisabled\(|\.discardChangesDialog\(")
EDITOR_BY_HAND_ALLOWED = (
    "Screens/Account/Sheets/DeleteAccountSheet.swift",
    "Screens/Calendar/NewAppointment/NewAppointmentContent.swift",
    "Screens/Clients/Form/ClientEditView.swift",
    "Screens/Clients/Form/NewClientView.swift",
    "Screens/Clients/Import/ImportClientsFlowView.swift",
    "Screens/Clients/Knowledge/ClientKnowledgeView.swift",
    "Screens/Clients/Profile/Info/ClientFieldFillSheet.swift",
    "Screens/Clients/Profile/Info/ClientNoteSheet.swift",
    "Screens/Credentials/Sheets/CredentialEditorSheet.swift",
    "Screens/Forms/Builder/FormBuilderContentView.swift",
    "Screens/Forms/Builder/Requests/FormRequestEditorSheet.swift",
    "Screens/Forms/Consent/ConsentEditorView.swift",
    "Screens/Forms/Indicators/FormIndicatorEditorSheet.swift",
    "Screens/Forms/Questions/FormQuestionEditorSheet.swift",
    "Screens/Forms/Review/FormResponseReviewContentView.swift",
    "Screens/Forms/Review/Sheets/FormRememberSheet.swift",
    "Screens/Health/Sheets/ClientFileSheet.swift",
    "Screens/Health/Sheets/ConsentRecordSheet.swift",
    "Screens/Health/Sheets/PatchTestSheet.swift",
    "Screens/LanguageRegion/LanguageRegionContentView.swift",
    "Screens/Personalization/Sheets/SavedAnswerEditSheet.swift",
    "Screens/Products/Sheets/ProductEditorSheet.swift",
    "Screens/QuickReplies/Sheets/QuickReplyEditorSheet.swift",
    "Screens/Records/Export/ExportRecordContentView.swift",
    "Screens/Records/History/RecordCorrectionSheet.swift",
    "Screens/Records/Incident/IncidentContentView.swift",
    "Screens/Records/Incident/IncidentDetailContentView.swift",
    "Screens/Records/Visit/VisitDaySheet.swift",
    "Screens/RecordTemplate/Sheets/FieldAnswersSheet.swift",
    "Screens/RecordTemplate/Sheets/FieldEditorSheet.swift",
    "Screens/Shared/Change/ChangeConfirmSheet.swift",
    "Screens/Shared/RememberAlways/RememberWriteSheet.swift",
    "Screens/Tags/Sheets/TagEditorSheet.swift",
)


def blocks(text, opener):
    """The body of each `opener ... {` block, with the line it starts on."""
    for match in re.finditer(opener, text):
        start, depth, i = match.end(), 1, match.end()
        while i < len(text) and depth:
            depth += {"{": 1, "}": -1}.get(text[i], 0)
            i += 1
        yield text.count("\n", 0, match.start()) + 1, text[start:i]


def functions(text):
    """Each `func name(...) { ... }` of the file by name: a swipe often builds its buttons in a function of its own."""
    found = {}
    for match in re.finditer(r"\bfunc\s+(\w+)\s*(?:<[^>]*>)?\(", text):
        brace = text.find("{", match.end())
        if brace < 0:
            continue
        depth, i = 1, brace + 1
        while i < len(text) and depth:
            depth += {"{": 1, "}": -1}.get(text[i], 0)
            i += 1
        found.setdefault(match.group(1), text[brace:i])
    return found


# A destructive button whose action only sets what to delete: the dialog that state presents asks first.
ASKING_DESTRUCTIVE = re.compile(r"role:\s*\.destructive\s*\)\s*\{\s*[\w.]+\s*=(?!=)")


def without_comments(text):
    """The text with each `// ...` comment blanked (same length), so a word in a comment is not read as code."""
    return re.sub(r"(^|[ \t])//[^\n]*", lambda m: m.group(1) + " " * (len(m.group(0)) - len(m.group(1))), text,
                  flags=re.M)


def back_over_group(text, close):
    """The index of the opener of the group that ends at `close` (a `)`, `}` or `]`)."""
    pairs = {")": "(", "}": "{", "]": "["}
    depth, i = 0, close
    while i >= 0:
        if text[i] in pairs:
            depth += 1
        elif text[i] in pairs.values():
            depth -= 1
            if depth == 0:
                return i
        i -= 1
    return 0


def chain_head(text, dot):
    """The first word of the expression a `.modifier(` at `dot` is chained on: `ScrollView` for
    `ScrollView { ... }.padding().modifier(`, `list` for `list.modifier(`; None when it cannot tell."""
    i = dot
    while True:
        j = i - 1
        while j >= 0 and text[j] in " \t\n":
            j -= 1
        if j < 0:
            return None
        if text[j] in ")}]":
            i = back_over_group(text, j)
            continue
        if text[j] == ":":
            # A labelled trailing closure (`} label: {`): step over the label to the call it belongs to.
            j -= 1
            while j >= 0 and (text[j].isalnum() or text[j] == "_"):
                j -= 1
            i = j + 1
            continue
        k = j
        while k >= 0 and (text[k].isalnum() or text[k] in "_$"):
            k -= 1
        word = text[k + 1:j + 1]
        if not word:
            return None
        if k >= 0 and text[k] == ".":
            i = k
            continue
        return word


def first_word_of_property(text, name):
    """The first word of the body of `var name: some View { ... }` in the file, or None."""
    match = re.search(rf"\bvar\s+{re.escape(name)}\s*:\s*some\s+View\s*\{{\s*(?:return\s+)?(\w+)", text)
    return match.group(1) if match else None


def is_container(text, head):
    if head is None:
        return False
    if head[0].islower() and head not in CONTAINERS:
        head = first_word_of_property(text, head) or ""
    return head in CONTAINERS or head.endswith(CONTAINER_SUFFIXES)


def call_arguments(text, open_paren):
    """The text between `(` at `open_paren` and its `)`."""
    depth, i = 0, open_paren
    while i < len(text):
        depth += {"(": 1, ")": -1}.get(text[i], 0)
        if depth == 0:
            return text[open_paren + 1:i]
        i += 1
    return text[open_paren + 1:]


def question_names(texts):
    """The ways to ask: the shared `anchoredConfirmation` and every helper built on it, named `...Dialog` (a View
    extension, or a ViewModifier given to `.modifier(`) or `...Questions`."""
    names, modifiers = {"anchoredConfirmation"}, set()
    for text in texts:
        names.update(re.findall(r"\bfunc\s+(\w+Dialog)\s*[<(]", text))
        modifiers.update(re.findall(r"\bstruct\s+(\w+(?:Dialog|Questions))\b[^{]*:\s*ViewModifier", text))
    return names, modifiers


def check(path, text):
    rel = path.relative_to(ROOT)
    # 1. A destructive swipe without its own tint takes the tab bar's tint: white on near-white in dark mode.
    for line, body in blocks(text, r"\.swipeActions\([^)]*\)\s*\{"):
        if "role: .destructive" in body and "SwipePalette" not in body:
            yield f"{rel}:{line}: destructive swipe without .tint(SwipePalette.destructive)"
    # 7. A swipe Delete that asks first is SwipeDeleteButton, with no destructive role: with the role the system list
    #    drops the row before her answer, so a Cancel left a row the data still had off the list and the list's next
    #    update stopped the app (0ca7f207, DeleteSwipeCancelUITests). A delete that removes at once may keep the role.
    funcs = functions(text)
    for line, body in blocks(text, r"\.swipeActions(?:\([^)]*\))?\s*\{"):
        called = [funcs[name] for name in re.findall(r"\b(\w+)\(", body) if name in funcs]
        if any(ASKING_DESTRUCTIVE.search(part) for part in [body] + called):
            yield f"{rel}:{line}: a swipe Delete that asks first has the destructive role; use SwipeDeleteButton"
    # 2. Focus shows on the field's own border (.fieldBorder), never a second ring outside it.
    for match in re.finditer(r"\.padding\(-3\)", text):
        yield f"{rel}:{text.count(chr(10), 0, match.start()) + 1}: focus ring outside the field; use .fieldBorder"
    # 3. A photo in a circle goes through Avatar, which clips after framing (a photo clipped first spilled out).
    if "DesignSystem/Components/Avatar.swift" not in str(rel):
        for match in re.finditer(r"scaledToFill\(\)[^\n]*clipShape\(Circle\(\)\)", text):
            yield f"{rel}:{text.count(chr(10), 0, match.start()) + 1}: photo clipped before its frame; use Avatar"
    # 4. A menu is the shared MenuRow: the system picker's capsule beside a label wrapped both into a narrow column and
    #    the card cut the label's second line ("Fuso horário do negócio", ROW-1).
    for match in re.finditer(r"\.pickerStyle\(\.menu\)", text):
        yield f"{rel}:{text.count(chr(10), 0, match.start()) + 1}: menu picker beside its label; use MenuRow"
    # 5. A word after a Spacer beside other text is squeezed letter by letter ("Pri / mei / ra", ROW-1): a row's words
    #    go under its title (ListRowContent), a label and its value share a line only while both fit (LabelValueLayout).
    if not any(name in str(rel) for name in SHARED_ROWS):
        for line, body in blocks(text, r"\bHStack(?:\([^)]*\))?\s*\{"):
            before, spacer, after = body.partition("Spacer(")
            if spacer and re.search(r"\bText\(", before) and re.search(WORD_AFTER, after):
                yield f"{rel}:{line}: a word beside text after a Spacer; use ListRowContent or LabelValueLayout"
    # 6. A segmented control is the shared SegmentedChoiceRow, whose one form is SegmentGrid's rounded-square track
    #    (D187, owner 2026-12-05): the system segment is a capsule, cuts a word that does not fit ("Wochen…",
    #    "Seman…") and keeps 13 pt words at every text size (SEG-1). No file uses the system one.
    for match in re.finditer(SEGMENTED, text):
        yield f"{rel}:{text.count(chr(10), 0, match.start()) + 1}: segmented picker; use SegmentedChoiceRow"
    # 8. A question opens next to what asked: on iOS 26 a confirmation dialog is a popover pointing at the view it is
    #    on, and on Account's ScrollView "Sign out of Bello Hub?" pointed at the middle of the screen (owner,
    #    2026-11-28). Every question goes through `anchoredConfirmation` (or a `...Dialog` built on it), on the
    #    control that asks, never on a screen, a list, a card or a stack; a question a swipe or a menu asks is handed
    #    down to the rows (`anchor: .row`), and a list with a swipe Delete marks its rows (`confirmationRow`).
    code = without_comments(text)
    if CONFIRMATION_OWNER not in str(rel):
        for match in re.finditer(r"\.confirmationDialog\(", code):
            yield (f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: .confirmationDialog; use anchoredConfirmation "
                   "on the control that asks")
    names, modifiers = QUESTIONS
    calls = [rf"\.({'|'.join(sorted(names))})\(", rf"\.modifier\(\s*(?:\w+\.)?({'|'.join(sorted(modifiers))})\("]
    for pattern in calls:
        for match in re.finditer(pattern, code):
            arguments = call_arguments(code, code.index("(", match.start()))
            if re.search(r"\banchor:\s*\.row\b", arguments) or match.group(1) == "anchoredConfirmation" and \
                    code[max(0, match.start() - 7):match.start()] == "content":
                continue
            head = chain_head(code, match.start())
            if is_container(code, head):
                yield (f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: question on {head}, which points at its "
                       "middle; put it on the control that asks (or anchor: .row for a swipe or a menu)")
    # 9. A sheet is one surface from edge to edge: the import result showed the sheet's grey in strips down both sides
    #    of a narrower column (owner, 2026-11-29, SHEET-1). Every sheet and full-screen cover goes through
    #    belloSheet / belloFullScreenCover, which set the sheet's own background to Palette.bg once (a system screen
    #    such as the share sheet: systemSheet / systemFullScreenCover); no screen sets it by hand.
    if SHEET_OWNER not in str(rel):
        for match in BARE_PRESENTATION.finditer(code):
            kind = match.group(1)
            yield (f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: bare .{kind}; use bello{kind[0].upper()}"
                   f"{kind[1:]} (or system{kind[0].upper()}{kind[1:]} for a system screen)")
        for match in re.finditer(r"\.presentationBackground\(\s*Palette\.bg\s*\)", code):
            yield (f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: sheet background set by hand; belloSheet "
                   "sets it for every sheet")
    # 10. A label and its value, a title and its action or note, a card's first line and its chip, a line and its
    #     action: one shared row each (D139a, owner 2026-11-30). The record's Details drew its label smaller than its
    #     value and Habits its value bolder, in one screen, because each screen built the pair by hand.
    if str(rel).startswith("BelloHub/Screens/") and not any(owner in str(rel) for owner in PAIR_OWNERS):
        for match in re.finditer(r"\bLabelValueLayout\b", code):
            yield (f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: LabelValueLayout in a screen; use "
                   "LabeledValueRow, SectionHeader, FieldHeader, CardMetaLine or LineWithAction")
    # 11. A section title is SectionHeader: 44 screens set Typography.section on a hand-built title, each with its own
    #     spacing. A line that stands out without being a header takes Typography.emphasis.
    if str(rel).startswith("BelloHub/Screens/"):
        for match in re.finditer(r"\bTypography\.section\b", code):
            yield (f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: Typography.section in a screen; use "
                   "SectionHeader (or Typography.emphasis for a line that is not a header)")
    # 12. A stepper with its words is StepperRow: beside the stepper a title broke inside a word at AX3 (D139m). A bare
    #     stepper with its label hidden (a points field's − +) has no words to break.
    if str(rel).startswith("BelloHub/Screens/"):
        for match in re.finditer(r"\bStepper\(", code):
            if ".labelsHidden()" not in code[match.end():match.end() + 200]:
                yield (f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: a Stepper with its words; use StepperRow")
    # 13. A switch with its words is ToggleRow, which puts the switch under the words at the accessibility sizes: beside
    #     it "Acompanhantes por agendamento" broke inside a word at AX3 (D139n). A button-style toggle (the camera's
    #     flash) is an icon button, not a row.
    if str(rel).startswith("BelloHub/Screens/") and not any(owner in str(rel) for owner in TOGGLE_ALLOWED):
        for match in re.finditer(r"\bToggle\(", code):
            if ".toggleStyle(.button)" not in code[match.end():match.end() + 400]:
                yield (f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: a raw Toggle row; use ToggleRow")
    # 14. A phone number is PhoneFormatter.shown: five screens showed the stored "+5511981234410" (CL-17).
    if str(rel).startswith("BelloHub/Screens/"):
        for match in re.finditer(RAW_PHONE, code):
            yield (f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: a stored phone number on screen; use "
                   "PhoneFormatter.shown")
    # 15. One search in the whole app (D151): the system's, behind the glass at the top trailing corner.
    if not any(owner in str(rel) for owner in SEARCH_OWNERS):
        for match in re.finditer(r"\.searchable\(", code):
            yield f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: .searchable; use belloSearch"
    # 16. One bar: the soft scroll edge and the veil under a title are set once (D152); a screen that sets its own
    #     looks different from the rest.
    if "BelloHub/DesignSystem/" not in str(rel):
        for match in re.finditer(BAR_SETTING, code):
            yield (f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: a bar or a scroll edge set by a screen; the "
                   "design system sets it once (BarVeil, belloScrollEdge)")
    # 17. A sheet that draws its own header keeps it in sight while the content scrolls (D152): four sheets scrolled
    #     the title and the close button away.
    if str(rel).startswith("BelloHub/Screens/"):
        headers = len(re.findall(r"\bSheetHeader\(", code))
        if headers and ".pinnedHeader" not in code:
            yield f"{rel}:1: a SheetHeader that scrolls away; put it in .pinnedHeader"
    # 18. The four tabs with a title have it large, on the row of the bar's buttons (D153).
    if any(str(rel).endswith(tab) for tab in LARGE_TITLE_TABS) and ".toolbarTitleDisplayMode(.inlineLarge)" not in code:
        yield f"{rel}:1: a tab's title is not inlineLarge (D153)"
    # 20. One row for every list of people (D160): each screen had its own picture size and its own room.
    if str(rel).startswith("BelloHub/Screens/") and not any(owner in str(rel) for owner in PERSON_ROW_ALLOWED):
        for match in re.finditer(PERSON_ROW, code):
            yield (f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: a person's row drawn by hand; use PersonRow")
    # 19. An icon tile names its area and never a color (D158): each screen chose a color, so a booking request was
    #     green on Home and orange in Alerts.
    if str(rel).startswith("BelloHub/Screens/"):
        for match in re.finditer(RAW_TINT, code):
            yield (f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: an icon's color named by a screen; name its "
                   "area (IconTile.Area)")
        if not any(owner in str(rel) for owner in WASH_ICON_ALLOWED):
            for match in re.finditer(WASH_ICON, code):
                yield (f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: an icon on a wash drawn by hand; use "
                       "IconTile with its area")
    # 21. One thing, one icon (D167): the pencil edits, the clipboard with the pen registers. The appointment showed
    #     the pencil for the same action Home and the record showed with the clipboard.
    seen = set()
    for pattern in REGISTER_PENCIL:
        for match in re.finditer(pattern, code):
            line = code.count(chr(10), 0, match.start()) + 1
            if line not in seen:
                seen.add(line)
                yield f"{rel}:{line}: registering a visit with the pencil; use Icon.register (the pencil only edits)"
    # 22. A symbol named by its text is a second icon for the same thing (D167).
    if ICON_OWNER not in str(rel):
        for match in re.finditer(RAW_SYMBOL, code):
            yield f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: a symbol by its name; add it to Icon"
    screens = str(rel).startswith("BelloHub/Screens/")
    # 23. One mist (D270): the brand's mist behind a screen is screenMist(), so the clouds and the inks on them never
    #     part.
    if screens and not any(owner in str(rel) for owner in MIST_BY_HAND_ALLOWED):
        for match in MIST_BY_HAND.finditer(code):
            yield f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: the mist by hand; use .screenMist()"
    # 24. Choices are a checked list (D274): no option cards.
    if screens and not any(owner in str(rel) for owner in CHOICE_CARD_ALLOWED):
        for match in re.finditer(r"\bChoiceCard\(", code):
            yield f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: an option card; use InlineChoiceList"
    # 25. A failure is a notice where it happened, never a system alert (D275); naming and confirming stay native.
    if screens and not any(owner in str(rel) for owner in ALERT_NAMING + ALERT_FAILURE_NOT_YET_MOVED):
        for match in re.finditer(r"\.alert\(\s*(?:Text\(|isPresented)", code):
            yield (f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: a system alert; a failure is FailureNotice "
                   "(or .failureNotice), a question anchoredConfirmation")
    # 26. One way to save (D271): an editor's Cancel, its question and the swipe lock come with editorToolbar.
    if screens and not any(owner in str(rel) for owner in EDITOR_BY_HAND_ALLOWED):
        for match in EDITOR_BY_HAND.finditer(code):
            yield f"{rel}:{code.count(chr(10), 0, match.start()) + 1}: an editor's Cancel by hand; use .editorToolbar"
    if SWIPE_DELETE_OWNER not in str(rel) and "SwipeDeleteButton(" in code and ".confirmationRow(" not in code:
        yield (f"{rel}:1: a swipe Delete whose rows are not marked: add .confirmationRow(id) so its question opens "
               "from the row")


SOURCES = {path: path.read_text(encoding="utf-8") for path in sorted(APP.rglob("*.swift"))}
QUESTIONS = question_names(without_comments(text) for text in SOURCES.values())
problems = []
for path, source in SOURCES.items():
    problems.extend(check(path, source))
for problem in problems:
    print(f"error: {problem}")
sys.exit(1 if problems else 0)
