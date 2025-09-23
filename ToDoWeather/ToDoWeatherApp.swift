//
//  ToDoWeatherApp.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import SwiftUI
import SwiftData

@main
struct ToDoWeatherApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(createModelContainer())
    }
    
    private func createModelContainer() -> ModelContainer {
        do {
            // Create schema with migration support
            let schema = Schema([
                TaskItem.self
            ])
            
            let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            
            // Migrate existing tasks if needed
            migrateExistingTasks(container: container)
            
            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
    
    private func migrateExistingTasks(container: ModelContainer) {
        let context = container.mainContext
        
        do {
            let descriptor = FetchDescriptor<TaskItem>()
            let existingTasks = try context.fetch(descriptor)
            
            for task in existingTasks {
                // Check if task needs migration (has nil categoryRawValue)
                if task.categoryRawValue == nil {
                    task.categoryRawValue = TaskCategory.personal.rawValue
                }
            }
            
            try context.save()
        } catch {
            print("Migration failed: \(error)")
        }
    }
}
