//
//  ScheduleViewModel.swift
//  anipulse
//
//  Created by 徐延东 on 2025/8/9.
//

import Foundation
import SwiftUI

@Observable
class ScheduleViewModel {
    var isLoading: Bool = false
    var scheduleItems: [String] = []
    var selectedDate: Date = Date()
    
    init() {
        loadSchedule()
    }
    
    func loadSchedule() {
        isLoading = true
        // TODO: Implement schedule loading logic
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.scheduleItems = ["今日更新动画1", "今日更新动画2"]
            self.isLoading = false
        }
    }
    
    func selectDate(_ date: Date) {
        selectedDate = date
        loadSchedule()
    }
}