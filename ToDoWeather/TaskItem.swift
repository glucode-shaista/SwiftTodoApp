//
//  TaskItem.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import Foundation
import SwiftData

@Model
final class TaskItem: Identifiable, ObservableObject {
    @Attribute(.unique) var id: UUID
    var title: String
    var details: String?
    var isCompleted: Bool
    var createdAt: Date
    var categoryRawValue: String? // Store as string for migration
    var dueDate: Date?

    init(id: UUID = UUID(), title: String, details: String? = nil, isCompleted: Bool = false, createdAt: Date = Date(), category: TaskCategory = .personal, dueDate: Date? = nil) {
        self.id = id
        self.title = title
        self.details = details
        self.isCompleted = isCompleted
        self.createdAt = createdAt
        self.categoryRawValue = category.rawValue
        self.dueDate = dueDate
    }
    
    // MARK: - Computed Properties for Migration
    var category: TaskCategory {
        get {
            if let rawValue = categoryRawValue, let category = TaskCategory(rawValue: rawValue) {
                return category
            }
            return .personal // Default for migrated tasks
        }
        set {
            categoryRawValue = newValue.rawValue
        }
    }
}

enum TaskCategory: String, CaseIterable, Codable {
    case personal = "Personal"
    case work = "Work"
    case shopping = "Shopping"
    case health = "Health"
    case finance = "Finance"
    case home = "Home"
    case travel = "Travel"
    case education = "Education"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .personal:
            return "person.circle"
        case .work:
            return "briefcase"
        case .shopping:
            return "cart"
        case .health:
            return "heart"
        case .finance:
            return "dollarsign.circle"
        case .home:
            return "house"
        case .travel:
            return "airplane"
        case .education:
            return "book"
        case .other:
            return "tag"
        }
    }
    
    var color: String {
        switch self {
        case .personal:
            return "blue"
        case .work:
            return "orange"
        case .shopping:
            return "green"
        case .health:
            return "red"
        case .finance:
            return "yellow"
        case .home:
            return "brown"
        case .travel:
            return "purple"
        case .education:
            return "indigo"
        case .other:
            return "gray"
        }
    }
}