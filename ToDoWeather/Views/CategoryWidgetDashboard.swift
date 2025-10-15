//
//  CategoryWidgetDashboard.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import SwiftUI

struct CategoryWidgetDashboard: View {
    let tasks: [TaskItem]
    let onCategoryTap: (TaskCategory?) -> Void
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Quick Stats at the top
                QuickStatsView(tasks: tasks)
                
                // Header with Add Button
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(String(localized: "category_overview"))
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text(String(localized: "organize_tasks_by_category"))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 12) {
                        Text("\(tasks.filter { !$0.isCompleted }.count) \(String(localized: "pending"))")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(.blue)
                            )
                        
                        NavigationLink(destination: AddTaskView()) {
                            Image(systemName: "plus")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 32, height: 32)
                                .background(
                                    Circle()
                                        .fill(.blue)
                                )
                        }
                        .accessibilityLabel("Add new task")
                        .accessibilityHint("Tap to create a new task")
                    }
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Category overview with \(tasks.filter { !$0.isCompleted }.count) pending tasks")
                
                // All Tasks Widget (Full Width)
                AllTasksWidgetCard(
                    tasks: tasks,
                    onTap: { onCategoryTap(nil) } // This will show all tasks (no category filter)
                )
                
                // Category Grid
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                    ForEach(TaskCategory.allCases, id: \.self) { category in
                        CategoryWidgetCard(
                            category: category,
                            tasks: tasksForCategory(category),
                            onTap: { onCategoryTap(category) }
                        )
                    }
                }
            }
            .padding()
            .padding(.bottom, 100) // Extra padding to avoid tab bar overlap
        }
        .background(Color(.systemGray6).opacity(0.5))
        .cornerRadius(16)
    }
    
    private func tasksForCategory(_ category: TaskCategory) -> [TaskItem] {
        return tasks.filter { $0.category == category }
    }
}

struct AllTasksWidgetCard: View {
    let tasks: [TaskItem]
    let onTap: () -> Void
    
    private var pendingTasks: [TaskItem] {
        tasks.filter { !$0.isCompleted }
    }
    
    private var completedTasks: [TaskItem] {
        tasks.filter { $0.isCompleted }
    }
    
    private var overdueTasks: [TaskItem] {
        pendingTasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return dueDate < Date()
        }
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Icon and Title
                HStack(spacing: 12) {
                    Image(systemName: "list.bullet.rectangle")
                        .font(.title)
                        .foregroundColor(.blue)
                        .frame(width: 40, height: 40)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(10)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(String(localized: "all_tasks"))
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text(String(localized: "view_all_tasks"))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                // Task Count
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(pendingTasks.count)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    Text(String(localized: "pending_tasks"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(16)
            .background(.ultraThinMaterial)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    //.stroke(Color(red: 0.8, green: 0.6, blue: 0.9), lineWidth: 3)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.blue.opacity(0.6),
                                Color.purple.opacity(0.4),
                                Color.cyan.opacity(0.3)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 3
                    )
                    
            )
            .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("All tasks: \(pendingTasks.count) pending tasks")
        .accessibilityHint("Tap to view all tasks")
    }
}

struct CategoryWidgetCard: View {
    let category: TaskCategory
    let tasks: [TaskItem]
    let onTap: () -> Void
    
    private var pendingTasks: [TaskItem] {
        tasks.filter { !$0.isCompleted }
    }
    
    private var completedTasks: [TaskItem] {
        tasks.filter { $0.isCompleted }
    }
    
    private var overdueTasks: [TaskItem] {
        pendingTasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return dueDate < Date()
        }
    }
    
    private var categoryColor: Color {
        switch category.color {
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
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                // Category Header with Icon and Name
                HStack(spacing: 8) {
                    Spacer()
                    
                    Image(systemName: category.icon)
                        .font(.title3)
                        .foregroundColor(categoryColor)
                        .frame(width: 24, height: 24)
                    
                    Text(category.localizedName)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    Spacer()
                }
                
                // Task Counts
                VStack(spacing: 4) {
                    HStack {
                        Text("\(pendingTasks.count)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        Text(String(localized: "pending"))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if !completedTasks.isEmpty {
                        HStack {
                            Text("\(completedTasks.count)")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.secondary)
                            Text(String(localized: "completed"))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    if !overdueTasks.isEmpty {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.caption)
                                .foregroundColor(.red)
                            Text("\(overdueTasks.count) \(String(localized: "overdue"))")
                                .font(.caption)
                                .foregroundColor(.red)
                                .fontWeight(.medium)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                
                Spacer()
            }
            .padding(12)
            .frame(height: 120)
            .background(.ultraThinMaterial)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    //.stroke(Color(red: 0.8, green: 0.6, blue: 0.9), lineWidth: 3)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.blue.opacity(0.6),
                                Color.purple.opacity(0.4),
                                Color.cyan.opacity(0.3)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 3
                    )
            )
            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(category.localizedName) category: \(pendingTasks.count) pending, \(completedTasks.count) completed")
        .accessibilityHint("Tap to filter tasks by \(category.localizedName) category")
    }
}

struct QuickStatsView: View {
    let tasks: [TaskItem]
    
    private var pendingTasks: [TaskItem] {
        tasks.filter { !$0.isCompleted }
    }
    
    private var overdueTasks: [TaskItem] {
        pendingTasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return dueDate < Date()
        }
    }
    
    private var todayTasks: [TaskItem] {
        pendingTasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return Calendar.current.isDateInToday(dueDate)
        }
    }
    
    var body: some View {
        HStack(spacing: 16) {
            StatItem(
                icon: "clock",
                title: String(localized: "today"),
                value: "\(todayTasks.count)",
                color: .orange
            )
            
            StatItem(
                icon: "exclamationmark.triangle",
                title: String(localized: "overdue"),
                value: "\(overdueTasks.count)",
                color: .red
            )
            
            StatItem(
                icon: "calendar",
                title: String(localized: "this_week"),
                value: "\(tasksThisWeek.count)",
                color: .blue
            )
            
            StatItem(
                icon: "checkmark.circle",
                title: String(localized: "completed"),
                value: "\(tasks.filter { $0.isCompleted }.count)",
                color: .green
            )
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Quick stats: \(todayTasks.count) due today, \(overdueTasks.count) overdue, \(tasksThisWeek.count) this week, \(tasks.filter { $0.isCompleted }.count) completed")
    }
    
    private var tasksThisWeek: [TaskItem] {
        let calendar = Calendar.current
        let now = Date()
        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        let endOfWeek = calendar.dateInterval(of: .weekOfYear, for: now)?.end ?? now
        
        return pendingTasks.filter { task in
            guard let dueDate = task.dueDate else { return false }
            return dueDate >= startOfWeek && dueDate <= endOfWeek
        }
    }
}

struct StatItem: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value)")
    }
}

#Preview {
    CategoryWidgetDashboard(
        tasks: [],
        onCategoryTap: { _ in }
    )
    .padding()
}
