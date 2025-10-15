//
//  TaskRow.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

//import SwiftUI
//
//struct TaskRow: View {
//    let task: TaskItem
//    
//    var body: some View {
//        HStack {
//            Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
//                .foregroundColor(task.isCompleted ? .green : .gray)
//            VStack(alignment: .leading) {
//                Text(task.title)
//                    .font(.headline)
//                if !task.details.isEmpty {
//                    Text(task.details)
//                        .font(.subheadline)
//                        .foregroundColor(.secondary)
//                }
//            }
//        }
//    }
//}


//Navigates to edit screen
// import SwiftUI
//
//struct TaskRow: View {
//    let task: TaskItem
//    let onToggle: () -> Void   // Callback for toggling completion
//    
//    var body: some View {
//        HStack {
//            Button(action: onToggle) {
//                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
//                    .foregroundColor(task.isCompleted ? .green : .gray)
//                    .imageScale(.large)
//            }
//            .buttonStyle(.plain) // prevents default button styling
//            
//            VStack(alignment: .leading) {
//                Text(task.title)
//                    .font(.headline)
////                if !task.details.isEmpty {
////                    Text(task.details)
////                        .font(.subheadline)
////                        .foregroundColor(.secondary)
////                }
//                if let details = task.details, !details.isEmpty {
//                    Text(details)
//                        .font(.subheadline)
//                        .foregroundColor(.secondary)
//                }
//
//            }
//            
//            Spacer()
//            
//            // Edit button / NavigationLink
//            NavigationLink(destination: EditTaskView(task: task)) {
//                Image(systemName: "pencil")
//                    .foregroundColor(.blue)
//            }
//        }
//    }
//}

//no pencil icon
import SwiftUI

struct TaskRow: View {
    let task: TaskItem
    let onToggle: () -> Void
    let isDeleting: Bool

    var body: some View {
        HStack(spacing: 16) {
            toggleButton
            
            NavigationLink(destination: EditTaskView(task: task)) {
                taskContent
            }
            .disabled(isDeleting)
            .accessibilityLabel(isDeleting ? "Task is being deleted" : "Edit task: \(task.title)")
            .accessibilityHint(isDeleting ? "Task is being deleted" : "Tap to edit this task")
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            task.isCompleted ? 
                            LinearGradient(colors: [.green.opacity(0.3), .clear], startPoint: .leading, endPoint: .trailing) :
                            LinearGradient(colors: [Color.gray.opacity(0.2)], startPoint: .leading, endPoint: .trailing),
                            lineWidth: task.isCompleted ? 2 : 1
                        )
                )
                .shadow(
                    color: task.isCompleted ? .green.opacity(0.1) : .black.opacity(0.05), 
                    radius: task.isCompleted ? 12 : 8, 
                    x: 0, 
                    y: task.isCompleted ? 4 : 2
                )
        )
        .scaleEffect(isDeleting ? 0.95 : 1.0)
        .opacity(isDeleting ? 0.6 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isDeleting)
        .animation(.easeInOut(duration: 0.3), value: task.isCompleted)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(isDeleting ? "Deleting task: \(task.title)" : "\(task.isCompleted ? "Completed" : "Pending") task: \(task.title)\(task.details?.isEmpty == false ? ", \(task.details!)" : "")")
        .contextMenu {
            Button(action: {
                onToggle()
            }) {
                Label(task.isCompleted ? "Mark Incomplete" : "Mark Complete", 
                      systemImage: task.isCompleted ? "circle" : "checkmark.circle")
            }
        }
    }
    
    
    
    // MARK: - Toggle Button
    
    private var toggleButton: some View {
        Button(action: {
            // Add haptic feedback
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
            onToggle()
        }) {
            if isDeleting {
                ProgressView()
                    .scaleEffect(0.8)
                    .tint(.blue)
            } else {
                ZStack {
                    // Background circle
                    Circle()
                        .fill(
                            task.isCompleted ? 
                            LinearGradient(colors: [.green, .green.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing) :
                            LinearGradient(colors: [.gray.opacity(0.2), .gray.opacity(0.1)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 36, height: 36)
                        .scaleEffect(task.isCompleted ? 1.0 : 0.9)
                    
                    // Checkmark or circle
                    Image(systemName: task.isCompleted ? "checkmark" : "circle")
                        .foregroundColor(task.isCompleted ? .white : .gray)
                        .font(.system(size: 18, weight: .semibold))
                        .scaleEffect(task.isCompleted ? 1.0 : 0.8)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(isDeleting)
        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: task.isCompleted)
        .accessibilityLabel(isDeleting ? "Deleting task" : (task.isCompleted ? "Mark as incomplete" : "Mark as complete"))
        .accessibilityValue(task.isCompleted ? "Completed" : "Not completed")
        .accessibilityHint(isDeleting ? "Task is being deleted" : "Tap to toggle task completion status")
    }
    
    // MARK: - Task Content
    
    private var taskContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            titleRow
            detailsText
            quickLinksMenu
            categoryAndDueDateRow
            createdDateText
        }
    }
    
    // MARK: - Title Row
    
    private var titleRow: some View {
        HStack {
            Text(task.title)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(task.isCompleted ? .secondary : .primary)
                .strikethrough(task.isCompleted)
                .accessibilityLabel("Task title: \(task.title)")
            
            if isDeleting {
                Spacer()
                Text(String(localized: "deleting_task"))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    // MARK: - Details Text
    
    @ViewBuilder
    private var detailsText: some View {
                    if let details = task.details, !details.isEmpty {
            Text(details)
                .font(.system(size: 15, weight: .regular, design: .rounded))
                .foregroundColor(task.isCompleted ? .secondary.opacity(0.7) : .secondary)
                .strikethrough(task.isCompleted)
                .lineLimit(2)
                .accessibilityLabel("Task details: \(details)")
        }
    }
    
    // MARK: - Quick Links Menu
    
    @ViewBuilder
    private var quickLinksMenu: some View {
        let links = task.category.quickLinks
        if !links.isEmpty && !task.isCompleted {
            HStack {
                Menu {
                    // Create nested menus based on category
                    switch task.category {
                    case .shopping:
                        Menu("Shopping & Retail") {
                            ForEach(links.prefix(11)) { link in
                                if let url = URL(string: link.url) {
                                    Link(destination: url) {
                                        Label(link.title, systemImage: link.systemImage)
                                    }
                                }
                            }
                        }
                        Menu("Pet Supplies") {
                            ForEach(links.dropFirst(11)) { link in
                                if let url = URL(string: link.url) {
                                    Link(destination: url) {
                                        Label(link.title, systemImage: link.systemImage)
                                    }
                                }
                            }
                        }
                    case .work:
                        Menu("Professional Tools") {
                            ForEach(links.prefix(4)) { link in
                                if let url = URL(string: link.url) {
                                    Link(destination: url) {
                                        Label(link.title, systemImage: link.systemImage)
                                    }
                                }
                            }
                        }
                    case .travel:
                        Menu("Travel & Booking") {
                            ForEach(links.prefix(9)) { link in
                                if let url = URL(string: link.url) {
                                    Link(destination: url) {
                                        Label(link.title, systemImage: link.systemImage)
                                    }
                                }
                            }
                        }
                        Menu("Flights") {
                            ForEach(links.dropFirst(9)) { link in
                                if let url = URL(string: link.url) {
                                    Link(destination: url) {
                                        Label(link.title, systemImage: link.systemImage)
                                    }
                                }
                            }
                        }
                    case .health:
                        Menu("Medical Services") {
                            ForEach(links.prefix(2)) { link in
                                if let url = URL(string: link.url) {
                                    Link(destination: url) {
                                        Label(link.title, systemImage: link.systemImage)
                                    }
                                }
                            }
                        }
                        Menu("Fitness & Gyms") {
                            ForEach(links.dropFirst(2)) { link in
                                if let url = URL(string: link.url) {
                                    Link(destination: url) {
                                        Label(link.title, systemImage: link.systemImage)
                                    }
                                }
                            }
                        }
                    case .finance:
                        Menu("Major Banks") {
                            ForEach(links.prefix(11)) { link in
                                if let url = URL(string: link.url) {
                                    Link(destination: url) {
                                        Label(link.title, systemImage: link.systemImage)
                                    }
                                }
                            }
                        }
                        Menu("Financial Advisors") {
                            ForEach(links.dropFirst(11)) { link in
                                if let url = URL(string: link.url) {
                                    Link(destination: url) {
                                        Label(link.title, systemImage: link.systemImage)
                                    }
                                }
                            }
                        }
                    case .education:
                        Menu("Pre-primary - Secondary") {
                            ForEach(links.prefix(3)) { link in
                                if let url = URL(string: link.url) {
                                    Link(destination: url) {
                                        Label(link.title, systemImage: link.systemImage)
                                    }
                                }
                            }
                        }
                        Menu("Tertiary") {
                            ForEach(links.dropFirst(3)) { link in
                                if let url = URL(string: link.url) {
                                    Link(destination: url) {
                                        Label(link.title, systemImage: link.systemImage)
                                    }
                                }
                            }
                        }    
                    case .home:
                        Menu("Home & Services") {
                            ForEach(links.prefix(9)) { link in
                                if let url = URL(string: link.url) {
                                    Link(destination: url) {
                                        Label(link.title, systemImage: link.systemImage)
                                    }
                                }
                            }
                        }
                    case .personal:
                        Menu("Beauty & Wellness") {
                            ForEach(links.prefix(2)) { link in
                                if let url = URL(string: link.url) {
                                    Link(destination: url) {
                                        Label(link.title, systemImage: link.systemImage)
                                    }
                                }
                            }
                        }
                        Menu("Pet Services") {
                            ForEach(links.dropFirst(2).prefix(4)) { link in
                                if let url = URL(string: link.url) {
                                    Link(destination: url) {
                                        Label(link.title, systemImage: link.systemImage)
                                    }
                                }
                            }
                        }
                        Menu("Entertainment") {
                            ForEach(links.dropFirst(6)) { link in
                                if let url = URL(string: link.url) {
                                    Link(destination: url) {
                                        Label(link.title, systemImage: link.systemImage)
                                    }
                                }
                            }
                        }
                    default:
                        // For categories without sub-headings, show all links
                        ForEach(links) { link in
                            if let url = URL(string: link.url) {
                                Link(destination: url) {
                                    Label(link.title, systemImage: link.systemImage)
                                }
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "link")
                            .font(.caption)
                        Text(String(localized: "quick_links"))
                            .font(.caption)
                            .fontWeight(.medium)
                        Image(systemName: "chevron.down")
                            .font(.caption2)
                    }
                    .foregroundColor(.blue)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color.blue.opacity(0.1))
                    )
                }
                Spacer()
            }
            .padding(.top, 4)
        }
    }
    
    // MARK: - Category and Due Date Row
    
    private var categoryAndDueDateRow: some View {
        HStack(alignment: .top, spacing: 8) {
            categoryBadge
            if let dueDate = task.dueDate {
                dueDateBadge(dueDate: dueDate)
            }
            Spacer()
        }
    }
    
    // MARK: - Category Badge
    
    private var categoryBadge: some View {
        HStack(spacing: 6) {
            Image(systemName: task.category.icon)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(categoryColor)
            Text(task.category.localizedName)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(categoryColor)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(categoryColor.opacity(0.1))
        )
        .accessibilityLabel("Category: \(task.category.localizedName)")
    }
    
    // MARK: - Due Date Badge
    
    private func dueDateBadge(dueDate: Date) -> some View {
        HStack(spacing: 6) {
            Image(systemName: isOverdue(dueDate) ? "exclamationmark.circle.fill" : "calendar")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(isOverdue(dueDate) ? .red : .orange)
            Text(formatDueDate(dueDate))
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(isOverdue(dueDate) ? .red : .orange)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(isOverdue(dueDate) ? .red.opacity(0.1) : .orange.opacity(0.1))
        )
        .accessibilityLabel("Due date: \(formatDueDate(dueDate))")
    }
    
    // MARK: - Created Date Text
    
    private var createdDateText: some View {
        Text(String(localized: "created_on") + " \(formatCreatedDateForBottom(task.createdAt))")
            .font(.caption2)
            .foregroundColor(.secondary)
            .opacity(0.7)
            .accessibilityLabel("Created on \(formatCreatedDateForBottom(task.createdAt))")
    }
    
    // MARK: - Helper Functions
    
    private var categoryColor: Color {
        switch task.category.color {
        case "blue": return .blue
        case "orange": return .orange
        case "green": return .green
        case "red": return .red
        case "yellow": return .yellow
        case "brown": return .brown
        case "purple": return .purple
        case "indigo": return .indigo
        case "gray": return .gray
        default: return .blue
        }
    }
    
    private func formatDueDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        let calendar = Calendar.current
        
        if calendar.isDateInToday(date) {
            formatter.dateFormat = "h:mm a"
            return "Today \(formatter.string(from: date))"
        } else if calendar.isDateInTomorrow(date) {
            formatter.dateFormat = "h:mm a"
            return "Tomorrow \(formatter.string(from: date))"
        } else if calendar.isDateInYesterday(date) {
            formatter.dateFormat = "h:mm a"
            return "Yesterday \(formatter.string(from: date))"
        } else {
            formatter.dateFormat = "MMM d, h:mm a"
            return formatter.string(from: date)
        }
    }
    
    private func isOverdue(_ date: Date) -> Bool {
        return date < Date() && !task.isCompleted
    }
    
    private func formatCreatedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        let calendar = Calendar.current
        
        if calendar.isDateInToday(date) {
            formatter.dateFormat = "h:mm a"
            return "Today \(formatter.string(from: date))"
        } else if calendar.isDateInYesterday(date) {
            formatter.dateFormat = "h:mm a"
            return "Yesterday \(formatter.string(from: date))"
        } else {
            let daysAgo = calendar.dateComponents([.day], from: date, to: Date()).day ?? 0
            if daysAgo < 7 {
                formatter.dateFormat = "EEEE"
                return formatter.string(from: date)
            } else {
                formatter.dateFormat = "MMM d"
                return formatter.string(from: date)
            }
        }
    }
    
    private func formatCreatedDateForBottom(_ date: Date) -> String {
        let formatter = DateFormatter()
        let calendar = Calendar.current
        
        if calendar.isDateInToday(date) {
            formatter.dateFormat = "h:mm a"
            return "Today at \(formatter.string(from: date))"
        } else if calendar.isDateInYesterday(date) {
            formatter.dateFormat = "h:mm a"
            return "Yesterday at \(formatter.string(from: date))"
        } else {
            let daysAgo = calendar.dateComponents([.day], from: date, to: Date()).day ?? 0
            if daysAgo < 7 {
                formatter.dateFormat = "EEEE 'at' h:mm a"
                return formatter.string(from: date)
            } else {
                formatter.dateFormat = "MMM d, yyyy 'at' h:mm a"
                return formatter.string(from: date)
            }
        }
    }
}

