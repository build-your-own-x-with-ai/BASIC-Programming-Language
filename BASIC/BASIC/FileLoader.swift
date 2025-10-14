//
//  FileLoader.swift
//  BASIC
//
//  File loading utilities for BASIC programs
//

import Foundation
import UniformTypeIdentifiers

class FileLoader {
    static func loadBASICFile(url: URL) throws -> String {
        guard url.startAccessingSecurityScopedResource() else {
            throw FileLoaderError.accessDenied
        }
        defer { url.stopAccessingSecurityScopedResource() }

        let data = try Data(contentsOf: url)
        guard let content = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .ascii) else {
            throw FileLoaderError.invalidEncoding
        }

        return content
    }

    static func downloadSamplePrograms() async throws -> [SampleProgram] {
        // Sample programs for demonstration
        return [
            SampleProgram(
                name: "Guess Number",
                description: "Classic number guessing game",
                code: """
                10 REM Number Guessing Game
                20 PRINT "I'm thinking of a number between 1 and 100"
                30 LET N = INT(RND * 100) + 1
                40 LET G = 0
                50 INPUT "Your guess"; G
                60 IF G = N THEN GOTO 100
                70 IF G < N THEN PRINT "Too low!"
                80 IF G > N THEN PRINT "Too high!"
                90 GOTO 50
                100 PRINT "Correct! You got it!"
                110 END
                """
            ),
            SampleProgram(
                name: "Hello World",
                description: "Simple hello world program",
                code: """
                10 PRINT "Hello, World!"
                20 END
                """
            ),
            SampleProgram(
                name: "Countdown",
                description: "Countdown from 10 to 1",
                code: """
                10 FOR I = 10 TO 1 STEP -1
                20 PRINT I
                30 NEXT I
                40 PRINT "Blast off!"
                50 END
                """
            ),
            SampleProgram(
                name: "Sum Calculator",
                description: "Calculate sum of numbers",
                code: """
                10 PRINT "Sum Calculator"
                20 LET S = 0
                30 INPUT "Enter a number (0 to stop)"; N
                40 IF N = 0 THEN GOTO 70
                50 LET S = S + N
                60 GOTO 30
                70 PRINT "Total sum is "; S
                80 END
                """
            ),
            SampleProgram(
                name: "Multiplication Table",
                description: "Display multiplication table",
                code: """
                10 INPUT "Which multiplication table"; N
                20 FOR I = 1 TO 10
                30 PRINT N; " x "; I; " = "; N * I
                40 NEXT I
                50 END
                """
            ),
            SampleProgram(
                name: "DATA Example",
                description: "Using DATA and READ statements",
                code: """
                10 REM Read names from DATA
                20 FOR I = 1 TO 5
                30 READ N$
                40 PRINT "Hello, "; N$
                50 NEXT I
                60 DATA "Alice", "Bob", "Charlie", "David", "Eve"
                70 END
                """
            )
        ]
    }
}

struct SampleProgram: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let code: String
}

enum FileLoaderError: Error, LocalizedError {
    case accessDenied
    case invalidEncoding
    case networkError

    var errorDescription: String? {
        switch self {
        case .accessDenied:
            return "Access to file was denied"
        case .invalidEncoding:
            return "File encoding is not supported"
        case .networkError:
            return "Network error occurred"
        }
    }
}
