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
    @StateObject private var onboardingManager = OnboardingManager()
    
    var body: some Scene {
        WindowGroup {
            Group {
                if onboardingManager.hasCompletedOnboarding {
                    MainTabView()
                } else {
                    OnboardingView()
                }
            }
            .environmentObject(onboardingManager)
        }
        .modelContainer(createModelContainer())
    }
    
    init() {
        // Add error handling for app initialization
        print("🚀 ToDoWeatherApp initializing...")
        
        // Add crash prevention
        NSSetUncaughtExceptionHandler { exception in
            print("💥 Uncaught exception: \(exception)")
            print("💥 Call stack: \(exception.callStackSymbols)")
        }
        
        // Add signal handlers for common crashes
        signal(SIGABRT) { _ in
            print("💥 SIGABRT received - app aborting")
        }
        
        signal(SIGSEGV) { _ in
            print("💥 SIGSEGV received - segmentation fault")
        }
    }
    
    private func createModelContainer() -> ModelContainer {
        do {
            print("📦 Creating ModelContainer...")
            
            // Create schema with migration support
            let schema = Schema([
                TaskItem.self
            ])
            
            let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            
            print("✅ ModelContainer created successfully")
            
            // Migrate existing tasks if needed
            migrateExistingTasks(container: container)
            
            return container
        } catch {
            // Log error and create a minimal in-memory container to prevent crashes
            print("⚠️ ModelContainer creation failed: \(error)")
            print("⚠️ Creating minimal in-memory container as fallback")
            
            do {
                // Create a minimal in-memory container as fallback
                let schema = Schema([TaskItem.self])
                let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
                let fallbackContainer = try ModelContainer(for: schema, configurations: [config])
                print("✅ Fallback ModelContainer created successfully")
                return fallbackContainer
            } catch {
                print("💥 Even fallback ModelContainer failed: \(error)")
                // Last resort - create a completely minimal container
                let schema = Schema([TaskItem.self])
                let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
                return try! ModelContainer(for: schema, configurations: [config])
            }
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
            Logger.error("Migration failed: \(error)", category: .data)
        }
    }
}

