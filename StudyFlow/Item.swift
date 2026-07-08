//
//  Item.swift
//  StudyFlow
//
//  Created by Olli on 08.07.26.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
