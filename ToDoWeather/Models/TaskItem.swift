//
//  TaskItem.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import Foundation
import SwiftData

// Quick links per category
struct QuickLink: Identifiable {
    let id = UUID()
    let title: String
    let url: String
    let systemImage: String
}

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
    
    var localizedName: String {
        switch self {
        case .personal:
            return String(localized: "personal")
        case .work:
            return String(localized: "work")
        case .shopping:
            return String(localized: "shopping")
        case .health:
            return String(localized: "health")
        case .finance:
            return String(localized: "finance")
        case .home:
            return String(localized: "home")
        case .travel:
            return String(localized: "travel")
        case .education:
            return String(localized: "education")
        case .other:
            return String(localized: "other")
        }
    }
    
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
    
    var quickLinks: [QuickLink] {
        switch self {
        case .shopping:
            return [
                // Shopping & Retail
                QuickLink(title: "Catalogue Specials", url: "https://www.cataloguespecials.co.za", systemImage: "tag.fill"),
                QuickLink(title: "Pick n Pay", url: "https://www.pnp.co.za", systemImage: "cart.fill"),
                QuickLink(title: "Checkers", url: "https://www.checkers.co.za", systemImage: "cart.fill"),
                QuickLink(title: "Spar", url: "https://www.spar.co.za", systemImage: "cart.fill"),
                QuickLink(title: "Woolworths", url: "https://www.woolworths.co.za", systemImage: "cart.fill"),
                QuickLink(title: "Clicks", url: "https://www.clicks.co.za", systemImage: "cart.fill"),
                QuickLink(title: "Dis-Chem", url: "https://www.dischem.co.za", systemImage: "cart.fill"),
                QuickLink(title: "Takealot", url: "https://www.takealot.com", systemImage: "cart.fill"),
                QuickLink(title: "Game", url: "https://www.game.co.za", systemImage: "cart.fill"),
                QuickLink(title: "Temu", url: "https://www.temu.com", systemImage: "globe"),
                QuickLink(title: "Yuppiechef", url: "https://www.yuppiechef.co.za", systemImage: "fork.knife"),

                
                // Pet Supplies
                QuickLink(title: "Absolute Pets", url: "https://absolutepets.com", systemImage: "pawprint.fill"),
                QuickLink(title: "Pet Heaven", url: "https://www.petheaven.co.za", systemImage: "pawprint.fill"),
                QuickLink(title: "Pet World", url: "https://petworld.co.za", systemImage: "pawprint.fill"),
                QuickLink(title: "Pet Masters", url: "https://www.petmasters.co.za", systemImage: "pawprint.fill")
            ]
        case .work:
            return [
                QuickLink(title: "LinkedIn", url: "https://www.linkedin.com", systemImage: "person.2.fill"),
                QuickLink(title: "Outlook", url: "https://outlook.office.com", systemImage: "envelope.fill"),
                QuickLink(title: "Teams", url: "https://www.microsoft.com/en/microsoft-teams/", systemImage: "person.2.fill"),
                QuickLink(title: "Jira", url: "https://www.atlassian.com/software/jira", systemImage: "message.fill"),
                
            ]
        case .travel:
            return [
                // Travel & Booking
                QuickLink(title: "Catalogue Specials", url: "https://www.cataloguespecials.co.za", systemImage: "tag.fill"),
                QuickLink(title: "Cheapflights", url: "https://www.cheapflights.co.za", systemImage: "airplane"),
                QuickLink(title: "Trivago", url: "https://www.trivago.co.za", systemImage: "airplane"),
                QuickLink(title: "Booking.com", url: "https://www.booking.com", systemImage: "airplane"),
                QuickLink(title: "Expedia", url: "https://www.expedia.co.za", systemImage: "airplane"),
                QuickLink(title: "Travelstart", url: "https://www.travelstart.co.za", systemImage: "airplane"),
                QuickLink(title: "TripAdvisor", url: "https://www.tripadvisor.co.za", systemImage: "airplane"),
                QuickLink(title: "Agoda", url: "https://www.agoda.com", systemImage: "airplane"),
                QuickLink(title: "Airbnb", url: "https://www.airbnb.co.za", systemImage: "airplane"),
                
                //Flights
                QuickLink(title: "FlySafair", url: "https://www.flysafair.co.za", systemImage: "airplane"),
                QuickLink(title: "Lift", url: "https://www.lift.co.za", systemImage: "airplane"),
                QuickLink(title: "South African Airways", url: "https://www.flysaa.com", systemImage: "airplane"),
                QuickLink(title: "Emirates", url: "https://www.emirates.com", systemImage: "airplane"),
                
            ]
        case .health:
            return [
                // Medical Services
                QuickLink(title: "Medpages", url: "https://www.medpages.info", systemImage: "cross.fill"),
                QuickLink(title: "Discovery", url: "https://www.discovery.co.za", systemImage: "heart.fill"),
                
                // Fitness & Gyms
                QuickLink(title: "Virgin Active", url: "https://www.virginactive.co.za", systemImage: "figure.run"),
                QuickLink(title: "Planet Fitness", url: "https://www.planetfitness.co.za", systemImage: "figure.run"),
                QuickLink(title: "Moov", url: "https://moovemfc.co.za", systemImage: "figure.run"),
                QuickLink(title: "Golds Gym Sandton", url: "https://goldsgymsandton.co.za", systemImage: "figure.run")

            ]
        case .finance:
            return [
                // Major Banks
                QuickLink(title: "Standard Bank", url: "https://www.standardbank.co.za", systemImage: "dollarsign.circle.fill"),
                QuickLink(title: "FNB", url: "https://www.fnb.co.za", systemImage: "dollarsign.circle.fill"),
                QuickLink(title: "FirstRand", url: "https://www.firstrand.co.za", systemImage: "dollarsign.circle.fill"),
                QuickLink(title: "Absa", url: "https://www.absa.co.za", systemImage: "dollarsign.circle.fill"),
                QuickLink(title: "Nedbank", url: "https://personal.nedbank.co.za", systemImage: "dollarsign.circle.fill"),
                QuickLink(title: "Investec", url: "https://www.investec.com/en_za.html", systemImage: "dollarsign.circle.fill"),
                QuickLink(title: "Capitec Bank", url: "https://www.capitecbank.co.za", systemImage: "dollarsign.circle.fill"),
                QuickLink(title: "African Bank", url: "https://www.africanbank.co.za", systemImage: "dollarsign.circle.fill"),
                QuickLink(title: "Discovery", url: "https://www.discovery.co.za", systemImage: "dollarsign.circle.fill"),
                QuickLink(title: "Tymebank", url: "https://www.tymebank.co.za", systemImage: "dollarsign.circle.fill"),
                QuickLink(title: "Old Mutual", url: "https://www.oldmutual.co.za/bank", systemImage: "dollarsign.circle.fill"),
                
                // Financial Advisors
                QuickLink(title: "Find an Advisor", url: "https://www.findanadvisor.co.za", systemImage: "person.badge.plus"),
                QuickLink(title: "Moneyweb Tools", url: "https://www.moneyweb.co.za/tools-and-data/click-an-advisor/", systemImage: "chart.line.uptrend.xyaxis")

            ]
        case .education:
            return [
                // Pre-primary - Secondary
                QuickLink(title: "Schools4SA", url: "https://www.schools4sa.co.za", systemImage: "graduationcap.fill"),
                QuickLink(title: "Umalusi-Private Schools", url: "http://umalusi-online.org.za/enquiries", systemImage: "graduationcap.fill"),
                QuickLink(title: "Teach Away", url: "https://www.teachaway.com/schools", systemImage: "graduationcap.fill"),
                
                // Tertiary
                QuickLink(title: "African Universities", url: "https://africauniversities.org", systemImage: "graduationcap.fill"),
                QuickLink(title: "IIE", url: "https://www.iie.ac.za/our-brands", systemImage: "graduationcap.fill"),
                QuickLink(title: "Mancosa", url: "https://www.mancosa.co.za", systemImage: "graduationcap.fill"),
                QuickLink(title: "Regenesys", url: "https://www.regenesys.net", systemImage: "graduationcap.fill"),
                QuickLink(title: "Milpark", url: "https://www.milpark.ac.za", systemImage: "graduationcap.fill"),
                QuickLink(title: "GIBS", url: "https://www.gibs.co.za", systemImage: "graduationcap.fill"),
                QuickLink(title: "Belgium Campus", url: "https://www.belgiumcampus.ac.za", systemImage: "graduationcap.fill"),
                QuickLink(title: "Helderberg College", url: "https://hche.ac.za", systemImage: "graduationcap.fill"),
                QuickLink(title: "Cranefield", url: "https://www.cranefield.ac.za", systemImage: "graduationcap.fill")
                
            ]
        case .home:
            return [
                // Home & Services
                QuickLink(title: "Yep", url: "https://www.yep.co.za", systemImage: "house"),
                QuickLink(title: "Builders", url: "https://www.builders.co.za", systemImage: "wrench.and.screwdriver"),
                QuickLink(title: "Chamberlain", url: "https://www.chamberlains.co.za", systemImage: "wrench.and.screwdriver"),
                QuickLink(title: "Leroy Merlin", url: "https://leroymerlin.co.za", systemImage: "wrench.and.screwdriver"),
                QuickLink(title: "Mica", url: "https://micashop.co.za", systemImage: "wrench.and.screwdriver"),
                QuickLink(title: "Cashbuild", url: "https://www.cashbuild.co.za", systemImage: "house"),
                QuickLink(title: "CTM", url: "https://www.ctm.co.za", systemImage: "house"),
                QuickLink(title: "Marvellous Maids", url: "https://marvellousmaids.co.za", systemImage: "house"),
                QuickLink(title: "Sweepsouth", url: "https://sweepsouth.com/locations/gauteng/johannesburg/", systemImage: "sparkles"),
                
            ]
        case .personal:
            return [
                // Beauty & Wellness
                QuickLink(title: "Booksy", url: "https://booksy.com/en-za/", systemImage: "face.smiling"),
                QuickLink(title: "Yep", url: "https://www.yep.co.za", systemImage: "face.smiling"),
                
                // Pet Services
                QuickLink(title: "Bark", url: "https://www.bark.com", systemImage: "pawprint.fill"),
                QuickLink(title: "Vet Directory", url: "https://vetdirectory.co.za", systemImage: "pawprint.fill"),
                QuickLink(title: "Paws Directory", url: "https://pawsdirectory.co.za", systemImage: "pawprint.fill"),
                QuickLink(title: "Pets24", url: "https://pets24.co.za", systemImage: "pawprint.fill"),
                
                // Entertainment
                QuickLink(title: "TripAdvisor", url: "https://www.tripadvisor.co.za", systemImage: "location.fill"),
                QuickLink(title: "What's On in Joburg", url: "https://whatsoninjoburg.com", systemImage: "location.fill"),
                QuickLink(title: "Kids Fun SA", url: "https://www.kids-fun-sa.co.za/portal", systemImage: "figure.2.and.child.holdinghands"),
                QuickLink(title: "Jozikids", url: "https://www.jozikids.co.za", systemImage: "figure.2.and.child.holdinghands"),
                QuickLink(title: "Computicket", url: "https://computicket.com", systemImage: "ticket.fill"),
                QuickLink(title: "Webticket", url: "https://www.webtickets.co.za", systemImage: "ticket.fill"),
                QuickLink(title: "Howler", url: "https://www.howler.co.za", systemImage: "ticket.fill")

            ]
        case .other:
            return []
        }
    }
}
