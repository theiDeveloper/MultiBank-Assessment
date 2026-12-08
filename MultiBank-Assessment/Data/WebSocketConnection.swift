//
//  WebSocketConnection.swift
//  MultiBank-Assessment
//
//  Created by Armo Mikayelyan on 08.12.26.
//

import Foundation

// MARK: - WebSocketConnection

nonisolated protocol WebSocketConnection: AnyObject, Sendable {
    nonisolated func send(_ text: String) async throws
    nonisolated func receive() async throws -> String
    nonisolated func close() async
}

// MARK: - URLSessionWebSocketConnection

actor URLSessionWebSocketConnection: WebSocketConnection {
    private let task: URLSessionWebSocketTask

    init(url: URL, session: URLSession = .shared) {
        task = session.webSocketTask(with: url)
        task.resume()
    }

    func send(_ text: String) async throws {
        try await task.send(.string(text))
    }

    func receive() async throws -> String {
        switch try await task.receive() {
        case .string(let text):
            return text
        case .data(let data):
            return String(decoding: data, as: UTF8.self)
        @unknown default:
            throw URLError(.cannotParseResponse)
        }
    }

    func close() async {
        task.cancel(with: .normalClosure, reason: nil)
    }
}
