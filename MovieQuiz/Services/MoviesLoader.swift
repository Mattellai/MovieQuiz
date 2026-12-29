//
//  MoviesLoader.swift
//  MovieQuiz
//
//  Created by Максим on 27.12.2026.
//

import Foundation

protocol MoviesLoading {
    func loadMovies(handler: @escaping (Result<MostPopularMovies, Error>) -> Void)
}

struct MoviesLoader: MoviesLoading {
    // MARK: - NetworkClient
    private let networkClient = NetworkClient()

    private let apiKey = "juv0ohccyeycmvbwn4du"

    func loadMovies(handler: @escaping (Result<MostPopularMovies, Error>) -> Void) {
        loadMovies(from: "most-popular-movies") { result in
            switch result {
            case .success(let popular):
                self.loadMovies(from: "top-250-movies") { result in
                    switch result {
                    case .success(let top):
                        let movies = MostPopularMovies(errorMessage: nil, items: popular.items + top.items)
                        handler(.success(movies))
                    case .failure(let error):
                        handler(.failure(error))
                    }
                }
            case .failure(let error):
                handler(.failure(error))
            }
        }
    }

    private func loadMovies(from list: String, handler: @escaping (Result<MostPopularMovies, Error>) -> Void) {
        guard let url = URL(string: "https://tv-api.com/api/\(list)?apikey=\(apiKey)") else {
            handler(.failure(URLError(.badURL)))
            return
        }

        networkClient.fetch(url: url) { result in
            switch result {
            case .success(let data):
                do {
                    let movies = try JSONDecoder().decode(MostPopularMovies.self, from: data)
                    let errorMessage = movies.errorMessage ?? ""
                    guard errorMessage.isEmpty, !movies.items.isEmpty else {
                        handler(.failure(URLError(.badServerResponse)))
                        return
                    }
                    handler(.success(movies))
                } catch {
                    handler(.failure(error))
                }
            case .failure(let error):
                handler(.failure(error))
            }
        }
    }
}
