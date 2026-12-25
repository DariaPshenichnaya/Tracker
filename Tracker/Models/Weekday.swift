//
//  Weekday.swift
//  Tracker
//
//  Created by Daria Pshenichnaya on 24.12.2026.
//

import Foundation

enum Weekday: Int, CaseIterable {
    case monday = 2, tuesday, wednesday, thursday, friday, saturday, sunday = 1

    var title: String {
        switch self {
        case .monday: "Понедельник"
        case .tuesday: "Вторник"
        case .wednesday: "Среда"
        case .thursday: "Четверг"
        case .friday: "Пятница"
        case .saturday: "Суббота"
        case .sunday: "Воскресенье"
        }
    }

    var shortTitle: String {
        switch self {
        case .monday: "Пн"
        case .tuesday: "Вт"
        case .wednesday: "Ср"
        case .thursday: "Чт"
        case .friday: "Пт"
        case .saturday: "Сб"
        case .sunday: "Вс"
        }
    }

    static func summary(for days: Set<Weekday>) -> String {
        if days.count == allCases.count { return "Каждый день" }
        return allCases
            .filter(days.contains)
            .map(\.shortTitle)
            .joined(separator: ", ")
    }
}
