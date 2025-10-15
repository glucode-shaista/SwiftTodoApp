//
//  TaskListView.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//


//import SwiftUI
//import SwiftData
//
//struct TaskListView: View {
//    @Environment(\.modelContext) private var context
//    @Query(sort: \TaskItem.createdAt, order: .reverse) private var tasks: [TaskItem]
//
//    @State private var newTaskTitle = ""
//
//    var body: some View {
//        NavigationStack {
//            VStack {
//                // Weather Forecast Section
//                WeatherForecastView()
//                    .frame(height: 250)
//                    .padding(.bottom, 8)
//
//                // Add Task Field
//                HStack {
//                    TextField("New task...", text: $newTaskTitle)
//                        .textFieldStyle(RoundedBorderTextFieldStyle())
//
//                    Button(action: addTask) {
//                        Image(systemName: "plus.circle.fill")
//                            .font(.title2)
//                    }
//                    .disabled(newTaskTitle.isEmpty)
//                }
//                .padding()
//
//                // Task List
//                List {
//                    ForEach(tasks) { task in
//                        HStack {
//                            Button(action: {
//                                task.isCompleted.toggle()
//                                try? context.save()
//                            }) {
//                                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
//                                    .foregroundColor(task.isCompleted ? .green : .gray)
//                            }
//
//                            VStack(alignment: .leading) {
//                                Text(task.title)
//                                    .strikethrough(task.isCompleted, color: .gray)
//                                if let details = task.details {
//                                    Text(details)
//                                        .font(.caption)
//                                        .foregroundColor(.secondary)
//                                }
//                            }
//                        }
//                    }
//                    .onDelete { indexSet in
//                        for index in indexSet {
//                            context.delete(tasks[index])
//                        }
//                        try? context.save()
//                    }
//                }
//            }
//            .navigationTitle("Tasks + Weather")
//        }
//    }
//
//    private func addTask() {
//        let newTask = TaskItem(title: newTaskTitle)
//        context.insert(newTask)
//        try? context.save()
//        newTaskTitle = ""
//    }
//}



//import SwiftUI
//import SwiftData
//
//struct TaskListView: View {
//    @Environment(\.modelContext) private var context
//    
//    // Fetch tasks from SwiftData, sorted by creation date
//    @Query(sort: \TaskItem.createdAt, order: .reverse) private var tasks: [TaskItem]
//    
//    var body: some View {
//        NavigationView {
//            List {
//                // To Do Section
//                Section(header: Text("To Do")) {
//                    let todoTasks = tasks.filter { !$0.isCompleted }
//                    if todoTasks.isEmpty {
//                        Text("No pending tasks 🎉")
//                            .foregroundStyle(.secondary)
//                    } else {
//                        ForEach(todoTasks) { task in
//                            TaskRow(task: task)
//                                .onTapGesture { toggleTask(task) }
//                        }
//                        .onDelete { indexSet in
//                            deleteTask(at: indexSet, from: todoTasks)
//                        }
//                    }
//                }
//                
//                // Completed Section
//                Section(header: Text("Completed")) {
//                    let doneTasks = tasks.filter { $0.isCompleted }
//                    if doneTasks.isEmpty {
//                        Text("No completed tasks yet")
//                            .foregroundStyle(.secondary)
//                    } else {
//                        ForEach(doneTasks) { task in
//                            TaskRow(task: task)
//                                .onTapGesture { toggleTask(task) }
//                        }
//                        .onDelete { indexSet in
//                            deleteTask(at: indexSet, from: doneTasks)
//                        }
//                    }
//                }
//            }
//            .navigationTitle("My Tasks")
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    NavigationLink(destination: AddTaskView()) {
//                        Label("Add Task", systemImage: "plus")
//                    }
//                }
//            }
//        }
//    }
//    
//    // MARK: - Helpers
//    private func toggleTask(_ task: TaskItem) {
//        task.isCompleted.toggle()
//        try? context.save()
//    }
//    
//    private func deleteTask(at offsets: IndexSet, from tasks: [TaskItem]) {
//        for index in offsets {
//            context.delete(tasks[index])
//        }
//        try? context.save()
//    }
//}

//navigates to edit screen
//import SwiftUI
//import SwiftData
//
//struct TaskListView: View {
//    @Environment(\.modelContext) private var context
//    
//    @Query(sort: \TaskItem.createdAt, order: .reverse) private var tasks: [TaskItem]
//    
//    var body: some View {
//        NavigationView {
//            List {
//                // To Do Section
//                Section(header: Text("To Do")) {
//                    let todoTasks = tasks.filter { !$0.isCompleted }
//                    if todoTasks.isEmpty {
//                        Text("No pending tasks 🎉")
//                            .foregroundStyle(.secondary)
//                    } else {
//                        ForEach(todoTasks) { task in
//                            NavigationLink(destination: EditTaskView(task: task)) {
//                                TaskRow(task: task)
//                            }
//                        }
//                        .onDelete { indexSet in
//                            deleteTask(at: indexSet, from: todoTasks)
//                        }
//                    }
//                }
//                
//                // Completed Section
//                Section(header: Text("Completed")) {
//                    let doneTasks = tasks.filter { $0.isCompleted }
//                    if doneTasks.isEmpty {
//                        Text("No completed tasks yet")
//                            .foregroundStyle(.secondary)
//                    } else {
//                        ForEach(doneTasks) { task in
//                            NavigationLink(destination: EditTaskView(task: task)) {
//                                TaskRow(task: task)
//                            }
//                        }
//                        .onDelete { indexSet in
//                            deleteTask(at: indexSet, from: doneTasks)
//                        }
//                    }
//                }
//            }
//            .navigationTitle("My Tasks")
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    NavigationLink(destination: AddTaskView()) {
//                        Label("Add Task", systemImage: "plus")
//                    }
//                }
//            }
//        }
//    }
//    
//    // MARK: - Helpers
//    private func deleteTask(at offsets: IndexSet, from tasks: [TaskItem]) {
//        for index in offsets {
//            context.delete(tasks[index])
//        }
//        try? context.save()
//    }
//}


//
//import SwiftUI
//import SwiftData
//
//struct TaskListView: View {
//    @Environment(\.modelContext) private var context
//    @Query(sort: \TaskItem.createdAt, order: .reverse) private var tasks: [TaskItem]
//
//    var body: some View {
//        NavigationStack {
//            List {
//                Section(header: Text("To Do")) {
//                    let todoTasks = tasks.filter { !$0.isCompleted }
//                    if todoTasks.isEmpty {
//                        Text("No pending tasks 🎉").foregroundStyle(.secondary)
//                    } else {
//                        ForEach(todoTasks) { task in
//                            TaskRow(task: task, onToggle: { toggleCompletion(for: task) })
//                        }
//                        .onDelete { indexSet in
//                            deleteTask(at: indexSet, from: todoTasks)
//                        }
//                    }
//                }
//
//                Section(header: Text("Completed")) {
//                    let doneTasks = tasks.filter { $0.isCompleted }
//                    if doneTasks.isEmpty {
//                        Text("No completed tasks yet").foregroundStyle(.secondary)
//                    } else {
//                        ForEach(doneTasks) { task in
//                            TaskRow(task: task, onToggle: { toggleCompletion(for: task) })
//                        }
//                        .onDelete { indexSet in
//                            deleteTask(at: indexSet, from: doneTasks)
//                        }
//                    }
//                }
//            }
//            .navigationTitle("My Tasks")
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    NavigationLink(destination: AddTaskView()) {
//                        Label("Add Task", systemImage: "plus")
//                    }
//                }
//            }
//        }
//    }
//
//    // MARK: - Helpers
//    private func deleteTask(at offsets: IndexSet, from tasks: [TaskItem]) {
//        for index in offsets { context.delete(tasks[index]) }
//        try? context.save()
//    }
//
//    private func toggleCompletion(for task: TaskItem) {
//        task.isCompleted.toggle()
//        try? context.save()
//    }
//}

//new
//import SwiftUI
//import SwiftData
//
//struct TaskListView: View {
//    @Environment(\.modelContext) private var context
//    @Query(sort: \TaskItem.createdAt, order: .reverse) private var tasks: [TaskItem]
//
//    var body: some View {
//        NavigationStack {
//            let todoTasks = tasks.filter { !$0.isCompleted }
//            let doneTasks = tasks.filter { $0.isCompleted }
//            
//            List {
//                // To Do Section
//                Section(header: Text("To Do")) {
//                    if todoTasks.isEmpty {
//                        Text("No pending tasks 🎉").foregroundStyle(.secondary)
//                    } else {
//                        ForEach(todoTasks) { task in
//                            TaskRow(task: task, onToggle: { toggleCompletion(for: task) })
//                        }
//                        .onDelete { indexSet in
//                            deleteTask(at: indexSet, from: todoTasks)
//                        }
//                    }
//                }
//
//                // Completed Section
//                Section(header: Text("Completed")) {
//                    if doneTasks.isEmpty {
//                        Text("No completed tasks yet").foregroundStyle(.secondary)
//                    } else {
//                        ForEach(doneTasks) { task in
//                            TaskRow(task: task, onToggle: { toggleCompletion(for: task) })
//                        }
//                        .onDelete { indexSet in
//                            deleteTask(at: indexSet, from: doneTasks)
//                        }
//                    }
//                }
//            }
//            .navigationTitle("My Tasks")
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    NavigationLink(destination: AddTaskView()) {
//                        Label("Add Task", systemImage: "plus")
//                    }
//                }
//            }
//        }
//    }
//
//    // MARK: - Helpers
//    private func deleteTask(at offsets: IndexSet, from tasks: [TaskItem]) {
//        for index in offsets {
//            context.delete(tasks[index])
//        }
//        try? context.save()
//    }
//
//    private func toggleCompletion(for task: TaskItem) {
//        task.isCompleted.toggle()
//        try? context.save()
//    }
//}

//update
//import SwiftUI
//import SwiftData
//
//struct TaskListView: View {
//    @Environment(\.modelContext) private var context
//    @Query(sort: \TaskItem.createdAt, order: .reverse) private var tasks: [TaskItem]
//
//    var body: some View {
//        NavigationStack {
//            List {
//                // To Do Section
//                Section(header: Text("To Do")) {
//                    let todoTasks = tasks.filter { !$0.isCompleted }
//                    if todoTasks.isEmpty {
//                        Text("No pending tasks")
//                            .foregroundStyle(.secondary)
//                    } else {
//                        ForEach(todoTasks) { task in
//                            TaskRow(task: task, onToggle: { toggleCompletion(for: task) })
//                                .padding(.vertical, 4)
//                        }
//                        .onDelete { indexSet in
//                            deleteTask(at: indexSet, from: todoTasks)
//                        }
//                    }
//                }
//
//                // Completed Section
//                Section(header: Text("Completed")) {
//                    let doneTasks = tasks.filter { $0.isCompleted }
//                    if doneTasks.isEmpty {
//                        Text("No completed tasks yet")
//                            .foregroundStyle(.secondary)
//                    } else {
//                        ForEach(doneTasks) { task in
//                            TaskRow(task: task, onToggle: { toggleCompletion(for: task) })
//                                .padding(.vertical, 4)
//                        }
//                        .onDelete { indexSet in
//                            deleteTask(at: indexSet, from: doneTasks)
//                        }
//                    }
//                }
//            }
//            .navigationTitle("My Tasks")
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    NavigationLink(destination: AddTaskView()) {
//                        Label("Add Task", systemImage: "plus")
//                    }
//                }
//            }
//        }
//    }
//
//    // MARK: - Helpers
//    private func deleteTask(at offsets: IndexSet, from tasks: [TaskItem]) {
//        for index in offsets {
//            context.delete(tasks[index])
//        }
//        saveContext()
//    }
//
//    private func toggleCompletion(for task: TaskItem) {
//        task.isCompleted.toggle()
//        saveContext()
//    }
//
//    private func saveContext() {
//        do {
//            try context.save()
//        } catch {
//            print("Failed to save context: \(error)")
//        }
//    }
//}


//added 2 tabs todo and completed tasks
import SwiftUI
import SwiftData

struct TaskListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \TaskItem.createdAt, order: .reverse) private var tasks: [TaskItem]

    @State private var selectedTab: TaskFilter = .todo
    @State private var deletingTaskIds: Set<UUID> = []
    @State private var selectedCategory: TaskCategory? = nil
    @State private var sortBy: TaskSortOption = .dueDate
    @State private var showFilters: Bool = false
    @State private var showWidgets: Bool = true
    @State private var searchText: String = ""
    
    // Pagination and lazy loading
    @State private var currentPage: Int = 0
    @State private var isLoadingMore: Bool = false
    private let itemsPerPage: Int = AppConstants.UI.defaultItemsPerPage

    var body: some View {
        NavigationStack {
            if showWidgets {
                widgetDashboardView
            } else {
                taskListView
            }
        }
    }
    
    // MARK: - Widget Dashboard View
    
    private var widgetDashboardView: some View {
        VStack(spacing: 0) {
            dashboardHeader
            CategoryWidgetDashboard(
                tasks: tasks,
                onCategoryTap: { category in
                    selectedCategory = category
                    showWidgets = false
                }
            )
            .padding(.horizontal)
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
    
    private var dashboardHeader: some View {
        HStack {
            Text(String(localized: "task_dashboard"))
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Spacer()
            
            Button(action: { showWidgets = false }) {
                Image(systemName: "list.bullet")
                    .font(.title2)
                    .foregroundColor(.blue)
            }
            .accessibilityLabel("Show task list")
            .accessibilityHint("Switch to detailed task list view")
        }
        .padding(.horizontal)
        .padding(.top)
    }
    
    // MARK: - Task List View
    
    private var taskListView: some View {
            VStack {
            taskListHeader
            filterBar
            taskListContent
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
    
    private var taskListHeader: some View {
        VStack(spacing: 20) {
            // Title and Add Task Button Row
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text(String(localized: "my_tasks"))
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
//                    HStack(spacing: 12) {
//                        HStack(spacing: 4) {
//                            Circle()
//                                .fill(.orange)
//                                .frame(width: 8, height: 8)
//                            Text("\(tasks.filter { !$0.isCompleted }.count) pending")
//                                .font(.system(size: 16, weight: .medium, design: .rounded))
//                                .foregroundColor(.secondary)
//                        }
//                        
//                        HStack(spacing: 4) {
//                            Circle()
//                                .fill(.green)
//                                .frame(width: 8, height: 8)
//                            Text("\(tasks.filter { $0.isCompleted }.count) completed")
//                                .font(.system(size: 16, weight: .medium, design: .rounded))
//                                .foregroundColor(.secondary)
//                        }
//                    }
                }
                
                Spacer()
                
                NavigationLink(destination: AddTaskView()) {
                    HStack(spacing: 10) {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .semibold))
                        Text(String(localized: "add_task"))
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            colors: [.blue, .blue.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .accessibilityLabel("Add new task")
                .accessibilityHint("Tap to create a new task")
            }
            
            // Search Bar
            searchBar
            
            // Segmented Control and Widget Button Row
            HStack {
                Picker("Tasks", selection: $selectedTab) {
                    Text(String(localized: "to_do")).tag(TaskFilter.todo)
                    Text(String(localized: "completed")).tag(TaskFilter.completed)
                }
                .pickerStyle(.segmented)
                .accessibilityLabel("Task filter")
                .accessibilityHint("Switch between viewing pending tasks and completed tasks")
                .onChange(of: selectedTab) { _, _ in
                    resetPagination()
                }
                
                Spacer()
                
                Button(action: { showWidgets = true }) {
                    Image(systemName: "grid.circle")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
                .accessibilityLabel("Show widgets")
                .accessibilityHint("Switch to widget dashboard view")
            }
        }
        .padding(.horizontal)
        .padding(.top, 20)
    }
    
    private var searchBar: some View {
        HStack {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                    .font(.system(size: 16, weight: .medium))
                
                TextField(String(localized: "search_tasks"), text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .onChange(of: searchText) { _, _ in
                        resetPagination()
                    }
                
                if !searchText.isEmpty {
                    Button(action: {
                        searchText = ""
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                            .font(.system(size: 16))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.2)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
        }
    }
    
    private var filterBar: some View {
        HStack {
            categoryFilter
            Spacer()
            sortMenu
        }
        .padding(.horizontal)
        .padding(.bottom, 8)
    }
    
    private var categoryFilter: some View {
        Menu {
            Button(String(localized: "all_categories")) {
                selectedCategory = nil
                resetPagination()
            }
            ForEach(TaskCategory.allCases, id: \.self) { category in
                Button(action: { 
                    selectedCategory = category
                    resetPagination()
                }) {
                    HStack {
                        Image(systemName: category.icon)
                            .foregroundColor(categoryColor(for: category))
                        Text(category.localizedName)
                        if selectedCategory == category {
                            Spacer()
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            HStack {
                Image(systemName: selectedCategory?.icon ?? "tag")
                    .foregroundColor(selectedCategory != nil ? categoryColor(for: selectedCategory!) : .secondary)
                Text(selectedCategory?.localizedName ?? String(localized: "all_categories"))
                    .font(.caption)
                Image(systemName: "chevron.down")
                    .font(.caption2)
            }
            .padding(.horizontal, 8)
                                .padding(.vertical, 4)
            .background(Color(.systemGray6))
            .cornerRadius(8)
        }
        .accessibilityLabel("Filter by category")
        .accessibilityHint("Tap to select a category filter")
    }
    
    private var sortMenu: some View {
        Menu {
            ForEach(TaskSortOption.allCases, id: \.self) { option in
                Button(action: { sortBy = option }) {
                    HStack {
                        Image(systemName: option.icon)
                        Text(option.localizedName)
                        if sortBy == option {
                            Spacer()
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            HStack {
                Image(systemName: sortBy.icon)
                Text(String(localized: "sort"))
                    .font(.caption)
                Image(systemName: "chevron.down")
                    .font(.caption2)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color(.systemGray6))
            .cornerRadius(8)
        }
        .accessibilityLabel("Sort tasks")
        .accessibilityHint("Tap to select sorting option")
    }
    
    private var taskListContent: some View {
        let filteredTasks = filteredAndSortedTasks
        
        return Group {
            if filteredTasks.isEmpty {
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.blue.opacity(0.2),
                                    Color.purple.opacity(0.15),
                                    Color.cyan.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(
                                    LinearGradient(
                                        colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.2)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 2
                                )
                        )
                        .shadow(color: .blue.opacity(0.2), radius: 15, x: 0, y: 6)
                    
                    ScrollView {
                        emptyStateView
                            .padding(.top, 40)
                            .padding(.horizontal, 20)
                    }
                }
                .padding(.horizontal, 16)
                .refreshable {
                    // Add haptic feedback for refresh
                    let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                    impactFeedback.impactOccurred()
                }
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.blue.opacity(0.2),
                                    Color.purple.opacity(0.15),
                                    Color.cyan.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(
                                    LinearGradient(
                                        colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.2)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 2
                                )
                        )
                        .shadow(color: .blue.opacity(0.2), radius: 15, x: 0, y: 6)
                    
                    List {
                        ForEach(paginatedTasks) { task in
                            TaskRow(
                                task: task,
                                onToggle: {
                                    // Add haptic feedback
                                    let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                                    impactFeedback.impactOccurred()
                                    toggleCompletion(for: task)
                                },
                                isDeleting: deletingTaskIds.contains(task.id)
                            )
                            .transition(.asymmetric(
                                insertion: .scale.combined(with: .opacity),
                                removal: .scale.combined(with: .opacity)
                            ))
                            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: task.isCompleted)
                            .listRowBackground(Color.clear)
                            .onAppear {
                                // Load more items when reaching the end
                                if task.id == paginatedTasks.last?.id {
                                    loadMoreTasks()
                                }
                            }
                        }
                        .onDelete { indexSet in
                            Task {
                                await deleteTaskAsync(at: indexSet, from: paginatedTasks)
                            }
                        }
                        
                        // Loading indicator for pagination
                        if isLoadingMore {
                            HStack {
                                Spacer()
                                ProgressView()
                                    .scaleEffect(0.8)
                                Text(String(localized: "loading_more_tasks"))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Spacer()
                            }
                            .padding()
                            .listRowBackground(Color.clear)
                        }
                        
                        // End of list indicator
                        if hasMoreTasks {
                            Button(String(localized: "load_more_tasks")) {
                                loadMoreTasks()
                            }
                            .font(.caption)
                            .foregroundColor(.blue)
                            .padding()
                            .listRowBackground(Color.clear)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
                .padding(.horizontal, 16)
                .refreshable {
                    // Add haptic feedback for refresh
                    let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                    impactFeedback.impactOccurred()
                }
            }
        }
    }
    
    private var filteredAndSortedTasks: [TaskItem] {
        let filtered = tasks.filter { task in
            // Filter by completion status
            let matchesStatus = (selectedTab == .todo) ? !task.isCompleted : task.isCompleted
            
            // Filter by category
            let matchesCategory = selectedCategory == nil || task.category == selectedCategory
            
            // Filter by search text
            let matchesSearch = searchText.isEmpty || 
                task.title.localizedCaseInsensitiveContains(searchText) ||
                (task.details?.localizedCaseInsensitiveContains(searchText) ?? false)
            
            return matchesStatus && matchesCategory && matchesSearch
        }
        
        return filtered.sorted { task1, task2 in
            switch sortBy {
            case .dueDate:
                // Sort by due date (null dates go to end)
                if let date1 = task1.dueDate, let date2 = task2.dueDate {
                    return date1 < date2
                } else if task1.dueDate != nil {
                    return true
                } else if task2.dueDate != nil {
                    return false
                } else {
                    return task1.createdAt > task2.createdAt
                }
            case .created:
                return task1.createdAt > task2.createdAt
            case .category:
                return task1.category.rawValue < task2.category.rawValue
            case .title:
                return task1.title < task2.title
            }
        }
    }
    
    // MARK: - Pagination Properties
    
    private var paginatedTasks: [TaskItem] {
        let endIndex = min((currentPage + 1) * itemsPerPage, filteredAndSortedTasks.count)
        return Array(filteredAndSortedTasks.prefix(endIndex))
    }
    
    private var hasMoreTasks: Bool {
        paginatedTasks.count < filteredAndSortedTasks.count
    }
    
    private var totalTasksCount: Int {
        filteredAndSortedTasks.count
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.blue.opacity(0.1), .blue.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                
                Image(systemName: selectedCategory != nil ? "tag.slash" : (selectedTab == .todo ? "list.bullet" : "checkmark.circle"))
                    .font(.system(size: 48, weight: .light))
                    .foregroundColor(.blue.opacity(0.6))
            }
            
            VStack(spacing: 12) {
                Text(emptyStateMessage)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                
                if selectedCategory != nil {
                    Text(String(localized: "try_different_category"))
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                } else if selectedTab == .todo {
                    Text(String(localized: "create_first_task"))
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                } else {
                    Text(String(localized: "complete_tasks_to_see"))
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .padding(40)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial.opacity(0.5))
        )
        .accessibilityLabel(emptyStateMessage)
        .accessibilityAddTraits(.isStaticText)
    }

    // MARK: - Computed Properties
    
    private var emptyStateMessage: String {
        if selectedCategory != nil {
            return "No \(selectedTab == .todo ? String(localized: "pending") : String(localized: "completed")) tasks in \(selectedCategory!.localizedName)"
        } else {
            return selectedTab == .todo ? "No pending tasks" : "No completed tasks yet"
        }
    }
    
    // MARK: - Helpers
    private func deleteTask(_ task: TaskItem) {
        context.delete(task)
        saveContext()
    }
    
    private func deleteTaskAsync(at offsets: IndexSet, from tasks: [TaskItem]) async {
        for index in offsets {
            let task = tasks[index]
            deletingTaskIds.insert(task.id)
            
            // Simulate a small delay to show loading state
            try? await Task.sleep(nanoseconds: 300_000_000) // 0.3 seconds
            
            context.delete(task)
            deletingTaskIds.remove(task.id)
        }
        saveContext()
    }
    
    private func deleteTask(at offsets: IndexSet, from tasks: [TaskItem]) {
        for index in offsets {
            context.delete(tasks[index])
        }
        saveContext()
    }

    private func toggleCompletion(for task: TaskItem) {
        task.isCompleted.toggle()
        saveContext()
    }

    private func saveContext() {
        do {
            try context.save()
        } catch {
            ErrorHandler.logError(AppError.dataSaveFailed, context: "TaskListView.saveContext")
            // In a real app, you might want to show an alert to the user
            // For now, we'll just log the error
        }
    }
    
    private func loadMoreTasks() {
        guard !isLoadingMore && hasMoreTasks else { return }
        
        isLoadingMore = true
        
        // Simulate loading delay for better UX
        DispatchQueue.main.asyncAfter(deadline: .now() + AppConstants.UI.paginationLoadDelay) {
            currentPage += 1
            isLoadingMore = false
        }
    }
    
    private func resetPagination() {
        currentPage = 0
        isLoadingMore = false
    }
    
    private func categoryColor(for category: TaskCategory) -> Color {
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
}

// Tab Filter Enum
enum TaskFilter {
    case todo
    case completed
}

// Sort Options Enum
enum TaskSortOption: String, CaseIterable {
    case dueDate = "Due Date"
    case created = "Created"
    case category = "Category"
    case title = "Title"
    
    var localizedName: String {
        switch self {
        case .dueDate:
            return String(localized: "due_date_sort")
        case .created:
            return String(localized: "created_sort")
        case .category:
            return String(localized: "category_sort")
        case .title:
            return String(localized: "title_sort")
        }
    }
    
    var icon: String {
        switch self {
        case .dueDate:
            return "calendar"
        case .created:
            return "clock"
        case .category:
            return "tag"
        case .title:
            return "textformat.abc"
        }
    }
}
