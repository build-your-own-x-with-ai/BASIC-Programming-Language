//
//  BASICInterpreter.swift
//  BASIC
//
//  Main interpreter class
//

import Foundation
import Combine

@MainActor
class BASICInterpreter: ObservableObject {
    @Published var output: String = ""
    @Published var isRunning: Bool = false
    @Published var error: String? = nil
    @Published var waitingForInput: Bool = false

    private let context = BASICContext()
    private var inputContinuation: CheckedContinuation<String, Error>?

    init() {
        setupContext()
    }

    private func setupContext() {
        context.outputHandler = { [weak self] text, newline in
            Task { @MainActor [weak self] in
                if newline {
                    self?.output += text + "\n"
                } else {
                    self?.output += text
                }
            }
        }

        context.inputHandler = { [weak self] in
            return try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<String, Error>) in
                Task { @MainActor [weak self] in
                    self?.waitingForInput = true
                    self?.inputContinuation = continuation
                }
            }
        }
    }

    func loadAndRun(program: String) {
        Task {
            await runProgram(program)
        }
    }

    func runProgram(_ program: String) async {
        output = ""
        error = nil
        isRunning = true
        waitingForInput = false

        do {
            // Lexical analysis
            let lexer = BASICLexer(input: program)
            let tokens = lexer.tokenize()

            // Parsing
            let parser = BASICParser(tokens: tokens)
            let lines = try parser.parse()

            // Load program
            context.loadProgram(lines)

            // 修正：确保在主 actor 上运行 context.run()
            try await Task { [context] in
                try await context.run()
            }.value

        } catch let error as BASICError {
            self.error = error.localizedDescription
            self.output += "\n\(error.localizedDescription)\n"
        } catch {
            self.error = error.localizedDescription
            self.output += "\n\(error.localizedDescription)\n"
        }

        isRunning = false
        waitingForInput = false
    }

    func provideInput(_ input: String) {
        inputContinuation?.resume(returning: input)
        inputContinuation = nil
        waitingForInput = false
    }

    func clearOutput() {
        output = ""
        error = nil
    }

    var isWaitingForInput: Bool {
        return waitingForInput
    }
}
