//
//  EditTaskView.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

//import SwiftUI
//import SwiftData
//
//struct EditTaskView: View {
//    @Environment(\.dismiss) private var dismiss
//    @Environment(\.modelContext) private var context
//    
//    @Bindable var task: TaskItem   // so edits bind directly
//    
//    var body: some View {
//        Form {
//            Section(header: Text("Task Info")) {
//                TextField("Title", text: $task.title)
//                TextField("Details", text: $task.details)
//            }
//            
//            Button("Save Changes") {
//                try? context.save()
//                dismiss()
//            }
//            .disabled(task.title.isEmpty)
//        }
//        .navigationTitle("Edit Task")
//    }
//}


//toggle to complete added
//import SwiftUI
//import SwiftData
//
//struct EditTaskView: View {
//    @Environment(\.dismiss) private var dismiss
//    @Environment(\.modelContext) private var context
//    
//    @Bindable var task: TaskItem   // SwiftData model passed in
//    
//    var body: some View {
//        Form {
//            TextField("Title", text: $task.title)
//            TextField("Details", text: $task.details)
//            
//            Toggle("Completed", isOn: $task.isCompleted)
//        }
//        .navigationTitle("Edit Task")
//        .toolbar {
//            ToolbarItem(placement: .navigationBarTrailing) {
//                Button("Save") {
//                    try? context.save()
//                    dismiss()
//                }
//            }
//        }
//    }
//}


//new
import SwiftUI
import SwiftData

struct EditTaskView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query private var existingTasks: [TaskItem]

    @State private var title: String
    @State private var details: String
    @State private var isCompleted: Bool
    @State private var category: TaskCategory
    @State private var dueDate: Date
    @State private var hasDueDate: Bool
    @State private var validationError: String? = nil
    @State private var isSaving: Bool = false

    private let task: TaskItem

    init(task: TaskItem) {
        self.task = task
        _title = State(initialValue: task.title)
        _details = State(initialValue: task.details ?? "")
        _isCompleted = State(initialValue: task.isCompleted)
        _category = State(initialValue: task.category)
        _dueDate = State(initialValue: task.dueDate ?? Date())
        _hasDueDate = State(initialValue: task.dueDate != nil)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                headerView
                taskInfoCard
                categoryAndDueDateCard
                saveButton
            }
        }
        .background(
            LinearGradient(
                colors: [
                    Color.blue.opacity(0.4),
                    Color.purple.opacity(0.3),
                    Color.cyan.opacity(0.2),
                    Color(.systemBackground)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Header View
    
    private var headerView: some View {
        VStack(spacing: 8) {
            Text(String(localized: "edit_task_title"))
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(.primary)
            
            Text(String(localized: "task_info_header"))
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)
        }
        .padding(.top, 10)
    }
    
    // MARK: - Task Info Card
    
    private var taskInfoCard: some View {
        VStack(spacing: 20) {
            titleSection
            detailsSection
            completedToggle
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial.opacity(0.7))
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
        .padding(.horizontal, 20)
    }
    
    // MARK: - Title Section
    
    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(String(localized: "task_title_label"))
                .font(.headline)
                .foregroundColor(.primary)
            
            TextField(String(localized: "enter_task_title_placeholder"), text: $title)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(
                                    title.isEmpty ? Color.clear : 
                                    (validationError != nil ? Color.red : Color.blue), 
                                    lineWidth: title.isEmpty ? 0 : 2
                                )
                        )
                )
                .onChange(of: title) { _, newValue in
                    validateInput()
                    // Add haptic feedback for typing
                    if !newValue.isEmpty {
                        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                        impactFeedback.impactOccurred()
                    }
                }
                .animation(.easeInOut(duration: 0.2), value: title.isEmpty)
                .animation(.easeInOut(duration: 0.2), value: validationError)
                .accessibilityLabel("Task title")
                .accessibilityHint("Edit the title for this task")
            
            if let error = validationError {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.red)
                        .font(.caption)
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                }
                .accessibilityLabel("Validation error: \(error)")
            }
        }
    }
    
    // MARK: - Details Section
    
    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(String(localized: "details_optional_label"))
                .font(.headline)
                .foregroundColor(.primary)
            
            TextField(String(localized: "add_details_placeholder"), text: $details, axis: .vertical)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .lineLimit(3...6)
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.ultraThinMaterial)
                )
                .onChange(of: details) { _, newValue in
                    validateInput()
                }
                .accessibilityLabel("Task details")
                .accessibilityHint("Edit additional details for this task (optional)")
            
            HStack {
                Spacer()
                Text("\(details.count)/500 \(String(localized: "characters_count"))")
                    .font(.caption)
                    .foregroundColor(details.count > 500 ? .red : .secondary)
            }
        }
    }
    
    // MARK: - Completed Toggle
    
    private var completedToggle: some View {
        HStack {
            Text(String(localized: "completed_label"))
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Spacer()
            
            Toggle("", isOn: $isCompleted)
                .onChange(of: isCompleted) { _, newValue in
                    // Add haptic feedback
                    let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                    impactFeedback.impactOccurred()
                }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.ultraThinMaterial)
        )
        .accessibilityLabel("Mark task as completed")
        .accessibilityValue(isCompleted ? "Completed" : "Not completed")
        .accessibilityHint("Toggle to mark this task as completed or incomplete")
    }
    
    // MARK: - Category and Due Date Card
    
    private var categoryAndDueDateCard: some View {
        VStack(spacing: 12) {
            categorySection
            dueDateSection
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial.opacity(0.7))
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
        .padding(.horizontal, 20)
    }
    
    // MARK: - Category Section
    
    private var categorySection: some View {
        HStack {
            Text(String(localized: "task_filter_label"))
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Spacer()
            
            Picker("Category", selection: $category) {
                ForEach(TaskCategory.allCases, id: \.self) { categoryOption in
                    HStack {
                        Image(systemName: categoryOption.icon)
                            .foregroundColor(Color(categoryOption.color))
                        Text(categoryOption.localizedName)
                    }
                    .tag(categoryOption)
                }
            }
            .pickerStyle(.menu)
            .font(.subheadline)
            .accentColor(.primary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.ultraThinMaterial)
        )
    }
    
    
    // MARK: - Due Date Section
    
    private var dueDateSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !isCompleted {
                Toggle(String(localized: "set_due_date"), isOn: $hasDueDate)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .onChange(of: hasDueDate) { _, newValue in
                        // Add haptic feedback
                        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                        impactFeedback.impactOccurred()
                    }
                
                if hasDueDate {
                    DatePicker(String(localized: "due_date"), selection: $dueDate, in: Date()..., displayedComponents: [.date, .hourAndMinute])
                        .datePickerStyle(.compact)
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.ultraThinMaterial)
                        )
                }
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    Text(String(localized: "due_date"))
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    if let currentDueDate = task.dueDate {
                        HStack {
                            Image(systemName: "calendar")
                                .foregroundColor(.orange)
                                .font(.system(size: 16))
                            VStack(alignment: .leading) {
                                Text(String(localized: "original_due_date"))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text(formatDueDateForDisplay(currentDueDate))
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                            }
                            Spacer()
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.ultraThinMaterial)
                        )
                    } else {
                        HStack {
                            Image(systemName: "calendar.badge.minus")
                                .foregroundColor(.secondary)
                                .font(.system(size: 16))
                            Text(String(localized: "no_due_date_set"))
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.ultraThinMaterial)
                        )
                    }
                    
                    Text(String(localized: "modify_due_date_message"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .italic()
                }
            }
        }
    }
    
    // MARK: - Save Button
    
    private var saveButton: some View {
        Button(action: {
            // Add haptic feedback
            let impactFeedback = UIImpactFeedbackGenerator(style: .heavy)
            impactFeedback.impactOccurred()
            Task {
                await saveChangesAsync()
            }
        }) {
            HStack(spacing: 12) {
                if isSaving {
                    ProgressView()
                        .scaleEffect(0.8)
                        .tint(.white)
                } else {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .scaleEffect(isSaving ? 0.8 : 1.0)
                }
                
                Text(isSaving ? String(localized: "saving_changes") : String(localized: "save_changes_button"))
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                LinearGradient(
                    colors: !isValidInput ? [.gray, .gray.opacity(0.8)] : [.blue, .blue.opacity(0.8)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(16)
            .shadow(color: !isValidInput ? .clear : .blue.opacity(0.3), radius: 8, x: 0, y: 4)
        }
        .disabled(!isValidInput || isSaving)
        .scaleEffect(isSaving ? 0.98 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: isSaving)
        .animation(.easeInOut(duration: 0.2), value: isValidInput)
        .padding(.horizontal, 20)
        .padding(.bottom, 30)
    }

    // MARK: - Validation
    
    private var isValidInput: Bool {
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)
        return !trimmedTitle.isEmpty && 
               trimmedTitle.count <= AppConstants.Validation.maxTaskTitleLength && 
               details.count <= AppConstants.Validation.maxTaskDetailsLength &&
               !isDuplicateTask(trimmedTitle) &&
               !isSaving
    }
    
    private func validateInput() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)
        
        if trimmedTitle.isEmpty {
            validationError = AppConstants.Validation.titleRequired
        } else if trimmedTitle.count > AppConstants.Validation.maxTaskTitleLength {
            validationError = AppConstants.Validation.titleTooLong
        } else if details.count > AppConstants.Validation.maxTaskDetailsLength {
            validationError = AppConstants.Validation.detailsTooLong
        } else if isDuplicateTask(trimmedTitle) {
            validationError = AppConstants.Validation.duplicateTask
        } else {
            validationError = nil
        }
    }
    
    private func isDuplicateTask(_ title: String) -> Bool {
        return existingTasks.contains { $0.id != task.id && $0.title.lowercased() == title.lowercased() }
    }
    
    // MARK: - Helper Functions
    
    private func saveChangesAsync() async {
        guard !isSaving else { return }
        
        isSaving = true
        
        // Simulate a small delay to show loading state
        try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        // Update the task with new values
        task.title = title.trimmingCharacters(in: .whitespaces)
        task.details = details.trimmingCharacters(in: .whitespaces).isEmpty ? nil : details
        task.isCompleted = isCompleted
        task.category = category
        task.dueDate = hasDueDate ? dueDate : nil
        
        do { 
            try context.save()
            Logger.dataOperation("save", entity: "TaskItem", success: true)
            dismiss()
        } catch { 
            Logger.error(AppError.dataSaveFailed, context: "EditTaskView.saveChanges", category: .data)
            // In a real app, you might want to show an alert to the user
        }
        
        isSaving = false
    }
    
    private func formatDueDateForDisplay(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}