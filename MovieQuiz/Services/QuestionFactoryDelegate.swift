//
//  QuestionFactoryDelegate.swift
//  MovieQuiz
//
//  Created by Максим on 01.12.2026.
//

import Foundation

protocol QuestionFactoryDelegate: AnyObject {
    func didReceiveNextQuestion(question: QuizQuestion?)
}
