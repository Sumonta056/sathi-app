import SathiCore
import SwiftUI

struct TodoPopupCard: View {
    let popup: TodoPopup
    let todo: Todo?
    var maxHeight: CGFloat
    @State var edited: TodoEditForm?
    @State var confirmingDelete: Bool
    @State var failure: String?
    @FocusState private var focus: TodoPopupField?
    @EnvironmentObject var e: Engine

    init(
        popup: TodoPopup,
        todo: Todo?,
        form: TodoEditForm? = nil,
        confirmingDelete: Bool = false,
        failure: String? = nil,
        maxHeight: CGFloat = .infinity
    ) {
        self.popup = popup
        self.todo = todo
        self.maxHeight = maxHeight
        _edited = State(initialValue: form)
        _confirmingDelete = State(initialValue: confirmingDelete)
        _failure = State(initialValue: failure)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            content
                .padding(UIMetrics.todoPopupPadding)
                .padding(.top, UIMetrics.todoPopupContentTop)
                .modifier(TodoPopupScroll(maxHeight: maxHeight))
            Rectangle().fill(Night.divider).frame(height: UIMetrics.dividerHeight)
            TodoPopupFooter(kind: footerKind, canSave: form.isValid && !e.todoPopupSaving, busy: e.todoPopupSaving, actions: footerActions)
                .padding(UIMetrics.todoPopupFooterPadding)
        }
        .background(shape.fill(Night.card))
        .overlay(shape.strokeBorder(Night.fieldBorder, lineWidth: UIMetrics.todoBorder))
        .clipShape(shape)
        .onAppear(perform: focusTitle)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: UIMetrics.todoPopupGroupSpacing) {
            group(Copywriter.todoTitleLabel) {
                TextField(Copywriter.todoNewPlaceholder, text: titleText, axis: .vertical)
                    .lineLimit(1 ... UIMetrics.todoPopupTitleMaxLines)
                    .font(Typography.tracker(UIMetrics.todoRowTitleFont, .semibold))
                    .foregroundStyle(Night.text)
                    .focused($focus, equals: .title)
                    .modifier(TodoPopupFieldBox(focused: focus == .title))
                    .onSubmit(save)
                    .disabled(!canEdit)
                    .accessibilityIdentifier("todos.popup.title")
            }
            group(Copywriter.todoDescriptionLabel) {
                TextField(Copywriter.todoDescriptionPlaceholder, text: field(\.notes), axis: .vertical)
                    .lineLimit(UIMetrics.todoPopupNotesLines...)
                    .font(Typography.tracker(UIMetrics.todoFieldFont, .medium))
                    .foregroundStyle(Night.text)
                    .focused($focus, equals: .notes)
                    .modifier(TodoPopupFieldBox(focused: focus == .notes))
                    .onSubmit(save)
                    .disabled(!canEdit)
                    .accessibilityIdentifier("todos.popup.notes")
            }
            if popup.todoID != nil, let url = TodoPopupLink.shows(todo?.url) {
                group(Copywriter.todoLinkLabel) { TodoPopupLink(url: url) }
            }
            facts
            if let failure {
                Text(verbatim: failure)
                    .font(Typography.hint)
                    .foregroundStyle(Night.tracker)
            }
            Group {
                group(Copywriter.todoDue) {
                    TodoPopupDue(hasDate: field(\.hasDate), date: field(\.date), minutes: field(\.minutes))
                }
                group(Copywriter.todoList) {
                    TodoEditListChips(lists: chipLists, selection: field(\.listID))
                }
                group(Copywriter.todoTagsLabel) {
                    TodoEditTagChips(tags: field(\.tags), newColors: field(\.newTagColors))
                }
            }
            .disabled(!canEdit)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    static func focusesTitle(canEdit: Bool) -> Bool { canEdit }

    static func oneLine(_ text: String) -> String {
        text.components(separatedBy: .newlines).joined()
    }

    private var titleText: Binding<String> {
        let title = field(\.title)
        return Binding(get: { title.wrappedValue }, set: { title.wrappedValue = Self.oneLine($0) })
    }

    private func focusTitle() {
        let wanted: TodoPopupField? = Self.focusesTitle(canEdit: canEdit) ? .title : nil
        DispatchQueue.main.async { focus = wanted }
    }

    private var chipLists: [TodoList] {
        canEdit ? e.todoOrderedLists.filter(\.canEdit) : e.todoOrderedLists.filter { $0.id == form.listID }
    }

    @ViewBuilder private var facts: some View {
        let priority = todo.flatMap { Copywriter.todoPriorityText($0.priority) }
        if let todo, todo.repeats || priority != nil {
            HStack(spacing: UIMetrics.todoChipSpacing) {
                if todo.repeats { Text(verbatim: Copywriter.todoRepeats) }
                if let priority { Text(verbatim: priority) }
            }
            .font(Typography.tracker(UIMetrics.todoRowMetaFont, .semibold))
            .foregroundStyle(Night.muted)
        }
    }

    private func group(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: UIMetrics.todoPopupLabelSpacing) {
            Text(verbatim: title)
                .font(Typography.tracker(UIMetrics.todoGroupFont, .heavy))
                .tracking(UIMetrics.todoGroupTracking)
                .textCase(.uppercase)
                .foregroundStyle(Night.label)
            content()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: UIMetrics.todoPopupRadius, style: .continuous)
    }
}
