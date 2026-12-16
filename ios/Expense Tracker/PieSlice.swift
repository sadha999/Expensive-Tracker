//
//  PieSlice.swift
//  Expense Tracker
//
//  Created by sadha shiva S on 7/28/26.
//

import SwiftUI

struct PieSlice: Identifiable {
    let id = UUID()
    let category: String
    let amount: Double
    let color: Color
}


