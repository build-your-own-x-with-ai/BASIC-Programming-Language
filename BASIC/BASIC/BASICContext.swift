//
//  BASICContext.swift
//  BASIC
//
//  Runtime context for BASIC interpreter
//

import Foundation

class BASICContext {
    private var variables: [String: Value] = [:]
    private var arrays: [String: BASICArray] = [:]
    private var dataValues: [Value] = []
    private var dataPointer: Int = 0
    private var returnStack: [Int] = []
    private var forLoops: [ForLoop] = []
    private var programLines: [Int: ProgramLine] = [:]
    private var currentLineIndex: Int = 0
    private var sortedLineNumbers: [Int] = []
    private var isRunning: Bool = true

    var outputHandler: (String, Bool) -> Void = { text, newline in
        if newline {
            print(text)
        } else {
            print(text, terminator: "")
        }
    }

    var inputHandler: () async throws -> String = {
        guard let input = readLine() else {
            throw BASICError.syntaxError("Failed to read input")
        }
        return input
    }

    struct ForLoop {
        let variable: String
        let endValue: Double
        let step: Double
        let lineIndex: Int
    }

    struct BASICArray {
        var dimensions: [Int]
        var values: [String: Value]

        init(dimensions: [Int]) {
            self.dimensions = dimensions
            self.values = [:]
        }

        mutating func set(_ indices: [Int], value: Value) {
            let key = indices.map { String($0) }.joined(separator: ",")
            values[key] = value
        }

        func get(_ indices: [Int]) -> Value {
            let key = indices.map { String($0) }.joined(separator: ",")
            return values[key] ?? .number(0)
        }
    }

    func loadProgram(_ lines: [ProgramLine]) {
        programLines.removeAll()
        for line in lines {
            programLines[line.lineNumber] = line

            // Extract DATA values
            for statement in line.statements {
                if let dataStmt = statement as? DataStatement {
                    dataValues.append(contentsOf: dataStmt.values)
                }
            }
        }
        sortedLineNumbers = programLines.keys.sorted()
        currentLineIndex = 0
        dataPointer = 0
    }

    func run() async throws {
        isRunning = true
        currentLineIndex = 0

        while isRunning && currentLineIndex < sortedLineNumbers.count {
            let lineNumber = sortedLineNumbers[currentLineIndex]
            guard let line = programLines[lineNumber] else {
                throw BASICError.lineNotFound(lineNumber)
            }

            for statement in line.statements {
                if !isRunning {
                    break
                }
                try await statement.execute(in: self)
            }

            currentLineIndex += 1
        }
    }

    // MARK: - Variable Management

    func setVariable(_ name: String, value: Value) {
        variables[name] = value
    }

    func getVariable(_ name: String) -> Value? {
        return variables[name]
    }

    func dimensionArray(_ name: String, dimensions: [Int]) {
        arrays[name] = BASICArray(dimensions: dimensions)
    }

    func setArrayElement(_ name: String, indices: [Int], value: Value) {
        arrays[name]?.set(indices, value: value)
    }

    func getArrayElement(_ name: String, indices: [Int]) -> Value {
        return arrays[name]?.get(indices) ?? .number(0)
    }

    // MARK: - Control Flow

    func goto(_ lineNumber: Int) throws {
        guard let index = sortedLineNumbers.firstIndex(of: lineNumber) else {
            throw BASICError.lineNotFound(lineNumber)
        }
        currentLineIndex = index - 1 // Will be incremented after statement executes
    }

    func gosub(_ lineNumber: Int) throws {
        returnStack.append(currentLineIndex)
        try goto(lineNumber)
    }

    func returnFromGosub() throws {
        guard let returnLine = returnStack.popLast() else {
            throw BASICError.returnWithoutGosub
        }
        currentLineIndex = returnLine
    }

    func enterForLoop(variable: String, endValue: Double, step: Double) throws {
        let loop = ForLoop(variable: variable, endValue: endValue, step: step, lineIndex: currentLineIndex)
        forLoops.append(loop)
    }

    func nextLoop(variable: String?) throws {
        guard var loop = forLoops.last else {
            throw BASICError.nextWithoutFor
        }

        // If variable is specified, check it matches
        if let varName = variable, varName != loop.variable {
            throw BASICError.nextWithoutFor
        }

        // Increment loop variable
        guard let currentValue = getVariable(loop.variable) else {
            throw BASICError.undefinedVariable(loop.variable)
        }

        let newValue = currentValue.asNumber + loop.step

        // Check if loop should continue
        let shouldContinue = (loop.step > 0 && newValue <= loop.endValue) ||
                            (loop.step < 0 && newValue >= loop.endValue)

        if shouldContinue {
            setVariable(loop.variable, value: .number(newValue))
            currentLineIndex = loop.lineIndex // Jump back to FOR line
        } else {
            forLoops.removeLast()
        }
    }

    func stop() {
        isRunning = false
    }

    // MARK: - Data Management

    func readData() throws -> Value {
        guard dataPointer < dataValues.count else {
            throw BASICError.outOfData
        }
        let value = dataValues[dataPointer]
        dataPointer += 1
        return value
    }

    func restoreData() {
        dataPointer = 0
    }

    // MARK: - I/O

    func output(_ text: String, newline: Bool = true) {
        outputHandler(text, newline)
    }

    func input() async throws -> String {
        return try await inputHandler()
    }
}
