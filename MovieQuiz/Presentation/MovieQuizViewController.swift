import UIKit

// MARK: - Constants

private enum Constants {
    static let imageCornerRadius: CGFloat = 20
    static let answerBorderWidth: CGFloat = 8
    static let questionsCount = 10
    static let answerDisplayDuration: TimeInterval = 1.0
}

final class MovieQuizViewController: UIViewController {
    // MARK: - IBOutlets

    @IBOutlet private var counterLabel: UILabel!
    @IBOutlet private var imageView: UIImageView!
    @IBOutlet private var textLabel: UILabel!
    @IBOutlet private weak var noButton: UIButton!
    @IBOutlet private weak var yesButton: UIButton!

    // MARK: - Private Properties

    private let alertPresenter = ResultAlertPresenter()
    private let statisticService: StatisticServiceProtocol = StatisticService()
    private var questionFactory: QuestionFactoryProtocol?
    private var currentQuestion: QuizQuestion?
    private var currentQuestionIndex = 0
    private var correctAnswers = 0

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupQuestionFactory()
    }

    // MARK: - IBActions

    @IBAction private func yesButtonClicked(_ sender: Any) {
        handleAnswer(true)
    }

    @IBAction private func noButtonClicked(_ sender: Any) {
        handleAnswer(false)
    }

    // MARK: - Private Methods

    private func setupUI() {
        imageView.layer.masksToBounds = true
        imageView.layer.cornerRadius = Constants.imageCornerRadius
        setAnswerButtonsEnabled(false)
    }

    private func setupQuestionFactory() {
        let factory = QuestionFactory()
        factory.delegate = self
        questionFactory = factory
        factory.requestNextQuestion()
    }

    private func handleAnswer(_ answer: Bool) {
        guard let currentQuestion,
              yesButton.isEnabled,
              noButton.isEnabled else {
            return
        }

        showAnswerResult(isCorrect: answer == currentQuestion.correctAnswer)
    }

    private func setAnswerButtonsEnabled(_ isEnabled: Bool) {
        yesButton.isEnabled = isEnabled
        noButton.isEnabled = isEnabled
    }

    private func convert(model: QuizQuestion) -> QuizStepViewModel {
        return QuizStepViewModel(
            image: UIImage(named: model.image) ?? UIImage(),
            question: model.text,
            questionNumber: "\(currentQuestionIndex + 1)/\(Constants.questionsCount)"
        )
    }

    private func show(quiz step: QuizStepViewModel) {
        imageView.image = step.image
        textLabel.text = step.question
        counterLabel.text = step.questionNumber
        setAnswerButtonsEnabled(true)
        imageView.layer.borderWidth = 0
    }

    private func showAnswerResult(isCorrect: Bool) {
        setAnswerButtonsEnabled(false)
        imageView.layer.borderWidth = Constants.answerBorderWidth
        if isCorrect == false {
            imageView.layer.borderColor = UIColor(named: "YP Red (iOS)")?.cgColor
        } else {
            imageView.layer.borderColor = UIColor(named: "YP Green (iOS)")?.cgColor
            correctAnswers += 1
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + Constants.answerDisplayDuration) { [weak self] in
            guard let self = self else { return }
            self.showNextQuestionOrResult()
        }
    }

    private func showNextQuestionOrResult() {
        if currentQuestionIndex == Constants.questionsCount - 1 {
            statisticService.store(correct: correctAnswers, total: Constants.questionsCount)
            let text = correctAnswers == Constants.questionsCount
                ? "Поздравляем, вы ответили на \(correctAnswers) из \(Constants.questionsCount)!"
                : "Вы ответили на \(correctAnswers) из \(Constants.questionsCount), попробуйте ещё раз!"
            let bestGame = statisticService.bestGame
            let accuracy = String(format: "%.2f", statisticService.totalAccuracy)
            let message = """
            \(text)
            Сыграно игр: \(statisticService.gamesCount)
            Рекорд: \(bestGame.correct)/\(bestGame.total) (\(bestGame.date.dateTimeString))
            Средняя точность: \(accuracy)%
            """
            let alertModel = AlertModel(
                title: "Этот раунд окончен!",
                message: message,
                buttonText: "Сыграть ещё раз"
            ) { [weak self] in
                guard let self = self else { return }
                self.currentQuestionIndex = 0
                self.correctAnswers = 0
                self.imageView.layer.borderWidth = 0
                self.questionFactory?.requestNextQuestion()
            }
            alertPresenter.show(in: self, model: alertModel)
        } else {
            currentQuestionIndex += 1
            questionFactory?.requestNextQuestion()
        }
    }
}

// MARK: - QuestionFactoryDelegate

extension MovieQuizViewController: QuestionFactoryDelegate {
    func didReceiveNextQuestion(question: QuizQuestion?) {
        guard let question = question else {
            return
        }

        currentQuestion = question
        let viewModel = convert(model: question)

        DispatchQueue.main.async { [weak self] in
            self?.show(quiz: viewModel)
        }
    }
}


/*
 Mock-данные
 
 
 Картинка: The Godfather
 Настоящий рейтинг: 9,2
 Вопрос: Рейтинг этого фильма больше чем 6?
 Ответ: ДА
 
 
 Картинка: The Dark Knight
 Настоящий рейтинг: 9
 Вопрос: Рейтинг этого фильма больше чем 6?
 Ответ: ДА
 
 
 Картинка: Kill Bill
 Настоящий рейтинг: 8,1
 Вопрос: Рейтинг этого фильма больше чем 6?
 Ответ: ДА
 
 
 Картинка: The Avengers
 Настоящий рейтинг: 8
 Вопрос: Рейтинг этого фильма больше чем 6?
 Ответ: ДА
 
 
 Картинка: Deadpool
 Настоящий рейтинг: 8
 Вопрос: Рейтинг этого фильма больше чем 6?
 Ответ: ДА
 
 
 Картинка: The Green Knight
 Настоящий рейтинг: 6,6
 Вопрос: Рейтинг этого фильма больше чем 6?
 Ответ: ДА
 
 
 Картинка: Old
 Настоящий рейтинг: 5,8
 Вопрос: Рейтинг этого фильма больше чем 6?
 Ответ: НЕТ
 
 
 Картинка: The Ice Age Adventures of Buck Wild
 Настоящий рейтинг: 4,3
 Вопрос: Рейтинг этого фильма больше чем 6?
 Ответ: НЕТ
 
 
 Картинка: Tesla
 Настоящий рейтинг: 5,1
 Вопрос: Рейтинг этого фильма больше чем 6?
 Ответ: НЕТ
 
 
 Картинка: Vivarium
 Настоящий рейтинг: 5,8
 Вопрос: Рейтинг этого фильма больше чем 6?
 Ответ: НЕТ
 */
