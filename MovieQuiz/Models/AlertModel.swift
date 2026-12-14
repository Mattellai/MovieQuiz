//
//  AlertModel.swift
//  MovieQuiz
//
//  Created by Максим on 03.12.2026.
//

import Foundation

struct AlertModel {
    let title: String
    let message: String
    let buttonText: String
    var completion: () -> Void
}
