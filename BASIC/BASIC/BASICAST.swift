//
//  BASICAST.swift
//  BASIC
//
//  Abstract Syntax Tree nodes for BASIC language
//

import Foundation

// MARK: - Expressions

protocol Expression {
    func evaluate(in context: BASICContext) throws -> Value
}

enum Value: Equatable {
    case number(Double)
    case string(String)

    var asNumber: Double {
        switch self {
        case .number(let n): return n
        case .string(let s): return Double(s) ?? 0
        }
    }

    var asString: String {
        switch self {
        case .number(let n): return String(n)
        case .string(let s): return s
        }
    }

    var asBool: Bool {
        return asNumber != 0
    }
}

struct NumberExpression: Expression {
    let value: Double

    func evaluate(in context: BASICContext) -> Value {
        .number(value)
    }
}

struct StringExpression: Expression {
    let value: String

    func evaluate(in context: BASICContext) -> Value {
        .string(value)
    }
}

struct VariableExpression: Expression {
    let name: String

    func evaluate(in context: BASICContext) throws -> Value {
        guard let value = context.getVariable(name) else {
            throw BASICError.undefinedVariable(name)
        }
        return value
    }
}

struct BinaryExpression: Expression {
    enum Operator {
        case add, subtract, multiply, divide, power
        case equal, notEqual, lessThan, greaterThan, lessOrEqual, greaterOrEqual
        case and, or
    }

    let left: Expression
    let op: Operator
    let right: Expression

    func evaluate(in context: BASICContext) throws -> Value {
        let leftValue = try left.evaluate(in: context)
        let rightValue = try right.evaluate(in: context)

        switch op {
        case .add:
            return .number(leftValue.asNumber + rightValue.asNumber)
        case .subtract:
            return .number(leftValue.asNumber - rightValue.asNumber)
        case .multiply:
            return .number(leftValue.asNumber * rightValue.asNumber)
        case .divide:
            let divisor = rightValue.asNumber
            if divisor == 0 {
                throw BASICError.divisionByZero
            }
            return .number(leftValue.asNumber / divisor)
        case .power:
            return .number(pow(leftValue.asNumber, rightValue.asNumber))
        case .equal:
            return .number(leftValue == rightValue ? 1 : 0)
        case .notEqual:
            return .number(leftValue != rightValue ? 1 : 0)
        case .lessThan:
            return .number(leftValue.asNumber < rightValue.asNumber ? 1 : 0)
        case .greaterThan:
            return .number(leftValue.asNumber > rightValue.asNumber ? 1 : 0)
        case .lessOrEqual:
            return .number(leftValue.asNumber <= rightValue.asNumber ? 1 : 0)
        case .greaterOrEqual:
            return .number(leftValue.asNumber >= rightValue.asNumber ? 1 : 0)
        case .and:
            return .number(leftValue.asBool && rightValue.asBool ? 1 : 0)
        case .or:
            return .number(leftValue.asBool || rightValue.asBool ? 1 : 0)
        }
    }
}

struct UnaryExpression: Expression {
    enum Operator {
        case negate, not
    }

    let op: Operator
    let operand: Expression

    func evaluate(in context: BASICContext) throws -> Value {
        let value = try operand.evaluate(in: context)
        switch op {
        case .negate:
            return .number(-value.asNumber)
        case .not:
            return .number(value.asBool ? 0 : 1)
        }
    }
}

struct FunctionCallExpression: Expression {
    let name: String
    let arguments: [Expression]

    func evaluate(in context: BASICContext) throws -> Value {
        let args = try arguments.map { try $0.evaluate(in: context) }

        // Built-in functions
        switch name.uppercased() {
        case "ABS":
            guard args.count == 1 else { throw BASICError.invalidArgumentCount(name) }
            return .number(abs(args[0].asNumber))
        case "INT":
            guard args.count == 1 else { throw BASICError.invalidArgumentCount(name) }
            return .number(Double(Int(args[0].asNumber)))
        case "SQR":
            guard args.count == 1 else { throw BASICError.invalidArgumentCount(name) }
            return .number(sqrt(args[0].asNumber))
        case "SIN":
            guard args.count == 1 else { throw BASICError.invalidArgumentCount(name) }
            return .number(sin(args[0].asNumber))
        case "COS":
            guard args.count == 1 else { throw BASICError.invalidArgumentCount(name) }
            return .number(cos(args[0].asNumber))
        case "TAN":
            guard args.count == 1 else { throw BASICError.invalidArgumentCount(name) }
            return .number(tan(args[0].asNumber))
        case "ATN":
            guard args.count == 1 else { throw BASICError.invalidArgumentCount(name) }
            return .number(atan(args[0].asNumber))
        case "EXP":
            guard args.count == 1 else { throw BASICError.invalidArgumentCount(name) }
            return .number(exp(args[0].asNumber))
        case "LOG":
            guard args.count == 1 else { throw BASICError.invalidArgumentCount(name) }
            return .number(log(args[0].asNumber))
        case "RND":
            return .number(Double.random(in: 0..<1))
        case "LEN":
            guard args.count == 1 else { throw BASICError.invalidArgumentCount(name) }
            return .number(Double(args[0].asString.count))
        case "VAL":
            guard args.count == 1 else { throw BASICError.invalidArgumentCount(name) }
            return .number(Double(args[0].asString) ?? 0)
        case "STR$":
            guard args.count == 1 else { throw BASICError.invalidArgumentCount(name) }
            return .string(String(args[0].asNumber))
        case "LEFT$":
            guard args.count == 2 else { throw BASICError.invalidArgumentCount(name) }
            let str = args[0].asString
            let count = Int(args[1].asNumber)
            return .string(String(str.prefix(count)))
        case "RIGHT$":
            guard args.count == 2 else { throw BASICError.invalidArgumentCount(name) }
            let str = args[0].asString
            let count = Int(args[1].asNumber)
            return .string(String(str.suffix(count)))
        case "MID$":
            guard args.count >= 2 && args.count <= 3 else { throw BASICError.invalidArgumentCount(name) }
            let str = args[0].asString
            let start = Int(args[1].asNumber) - 1
            let length = args.count == 3 ? Int(args[2].asNumber) : str.count
            let startIdx = str.index(str.startIndex, offsetBy: max(0, start))
            let endIdx = str.index(startIdx, offsetBy: min(length, str.count - start), limitedBy: str.endIndex) ?? str.endIndex
            return .string(String(str[startIdx..<endIdx]))
        case "TAB":
            guard args.count == 1 else { throw BASICError.invalidArgumentCount(name) }
            let spaces = Int(args[0].asNumber)
            return .string(String(repeating: " ", count: spaces))
        default:
            throw BASICError.unknownFunction(name)
        }
    }
}

// MARK: - Statements

protocol Statement {
    func execute(in context: BASICContext) async throws
}

struct PrintStatement: Statement {
    let expressions: [Expression]
    let usesSemicolon: Bool

    func execute(in context: BASICContext) async throws {
        var output = ""
        for expr in expressions {
            let value = try expr.evaluate(in: context)
            output += value.asString
        }
        if usesSemicolon {
            context.output(output, newline: false)
        } else {
            context.output(output)
        }
    }
}

struct LetStatement: Statement {
    let variable: String
    let expression: Expression

    func execute(in context: BASICContext) async throws {
        let value = try expression.evaluate(in: context)
        context.setVariable(variable, value: value)
    }
}

struct InputStatement: Statement {
    let prompt: String?
    let variables: [String]

    func execute(in context: BASICContext) async throws {
        if let prompt = prompt {
            context.output(prompt, newline: false)
        }
        let input = try await context.input()
        let values = input.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }

        for (index, variable) in variables.enumerated() {
            if index < values.count {
                if let num = Double(values[index]) {
                    context.setVariable(variable, value: .number(num))
                } else {
                    context.setVariable(variable, value: .string(values[index]))
                }
            } else {
                context.setVariable(variable, value: .number(0))
            }
        }
    }
}

struct GotoStatement: Statement {
    let lineNumber: Int

    func execute(in context: BASICContext) async throws {
        try context.goto(lineNumber)
    }
}

struct GosubStatement: Statement {
    let lineNumber: Int

    func execute(in context: BASICContext) async throws {
        try context.gosub(lineNumber)
    }
}

struct ReturnStatement: Statement {
    func execute(in context: BASICContext) async throws {
        try context.returnFromGosub()
    }
}

struct IfStatement: Statement {
    let condition: Expression
    let thenStatement: Statement

    func execute(in context: BASICContext) async throws {
        let result = try condition.evaluate(in: context)
        if result.asBool {
            try await thenStatement.execute(in: context)
        }
    }
}

struct ForStatement: Statement {
    let variable: String
    let start: Expression
    let end: Expression
    let step: Expression?

    func execute(in context: BASICContext) async throws {
        let startValue = try start.evaluate(in: context)
        let endValue = try end.evaluate(in: context)
        let stepValue = try step?.evaluate(in: context) ?? .number(1)

        context.setVariable(variable, value: startValue)
        try context.enterForLoop(variable: variable, endValue: endValue.asNumber, step: stepValue.asNumber)
    }
}

struct NextStatement: Statement {
    let variable: String?

    func execute(in context: BASICContext) async throws {
        try context.nextLoop(variable: variable)
    }
}

struct DataStatement: Statement {
    let values: [Value]

    func execute(in context: BASICContext) async throws {
        // Data is loaded at parse time, nothing to do at runtime
    }
}

struct ReadStatement: Statement {
    let variables: [String]

    func execute(in context: BASICContext) async throws {
        for variable in variables {
            let value = try context.readData()
            context.setVariable(variable, value: value)
        }
    }
}

struct RestoreStatement: Statement {
    func execute(in context: BASICContext) async throws {
        context.restoreData()
    }
}

struct DimStatement: Statement {
    let arrays: [(String, [Int])]

    func execute(in context: BASICContext) async throws {
        for (name, dimensions) in arrays {
            context.dimensionArray(name, dimensions: dimensions)
        }
    }
}

struct EndStatement: Statement {
    func execute(in context: BASICContext) async throws {
        context.stop()
    }
}

struct StopStatement: Statement {
    func execute(in context: BASICContext) async throws {
        context.stop()
    }
}

struct RemStatement: Statement {
    let comment: String

    func execute(in context: BASICContext) async throws {
        // Comments do nothing
    }
}

// MARK: - Program Line

struct ProgramLine {
    let lineNumber: Int
    let statements: [Statement]
}

// MARK: - Errors

enum BASICError: Error, LocalizedError {
    case syntaxError(String)
    case undefinedVariable(String)
    case divisionByZero
    case invalidArgumentCount(String)
    case unknownFunction(String)
    case lineNotFound(Int)
    case returnWithoutGosub
    case nextWithoutFor
    case outOfData
    case typeMismatch

    var errorDescription: String? {
        switch self {
        case .syntaxError(let msg): return "Syntax Error: \(msg)"
        case .undefinedVariable(let name): return "Undefined Variable: \(name)"
        case .divisionByZero: return "Division by Zero"
        case .invalidArgumentCount(let funcName): return "Invalid Argument Count for \(funcName)"
        case .unknownFunction(let name): return "Unknown Function: \(name)"
        case .lineNotFound(let line): return "Line Not Found: \(line)"
        case .returnWithoutGosub: return "RETURN without GOSUB"
        case .nextWithoutFor: return "NEXT without FOR"
        case .outOfData: return "Out of DATA"
        case .typeMismatch: return "Type Mismatch"
        }
    }
}
