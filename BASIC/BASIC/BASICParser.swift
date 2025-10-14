//
//  BASICParser.swift
//  BASIC
//
//  Parser for BASIC language
//

import Foundation

class BASICParser {
    private var tokens: [Token]
    private var position: Int = 0

    init(tokens: [Token]) {
        self.tokens = tokens
    }

    func parse() throws -> [ProgramLine] {
        var lines: [ProgramLine] = []

        while !isAtEnd() {
            // Skip newlines
            while match(.newline) {
                // Continue
            }

            if isAtEnd() {
                break
            }

            let line = try parseLine()
            lines.append(line)
        }

        return lines.sorted { $0.lineNumber < $1.lineNumber }
    }

    private func parseLine() throws -> ProgramLine {
        // Parse line number
        guard case .number(let lineNum) = peek().type else {
            throw BASICError.syntaxError("Expected line number")
        }
        advance()

        var statements: [Statement] = []

        // Parse statements
        while !check(.newline) && !check(.eof) {
            let statement = try parseStatement()
            statements.append(statement)

            // Handle statement separator (colon)
            if match(.colon) {
                continue
            } else {
                break
            }
        }

        // Consume newline
        match(.newline)

        return ProgramLine(lineNumber: Int(lineNum), statements: statements)
    }

    private func parseStatement() throws -> Statement {
        let token = peek()

        switch token.type {
        case .print:
            return try parsePrint()
        case .let_:
            return try parseLet()
        case .input:
            return try parseInput()
        case .goto:
            return try parseGoto()
        case .gosub:
            return try parseGosub()
        case .return_:
            advance()
            return ReturnStatement()
        case .if_:
            return try parseIf()
        case .for_:
            return try parseFor()
        case .next:
            return try parseNext()
        case .data:
            return try parseData()
        case .read:
            return try parseRead()
        case .restore:
            advance()
            return RestoreStatement()
        case .dim:
            return try parseDim()
        case .end:
            advance()
            return EndStatement()
        case .stop:
            advance()
            return StopStatement()
        case .rem:
            return try parseRem()
        case .identifier:
            // Assignment without LET
            return try parseLet()
        default:
            throw BASICError.syntaxError("Unexpected token: \(token.type)")
        }
    }

    private func parsePrint() throws -> Statement {
        advance() // consume PRINT

        var expressions: [Expression] = []
        var usesSemicolon = false

        while !check(.newline) && !check(.eof) && !check(.colon) {
            if match(.semicolon) {
                usesSemicolon = true
                continue
            }
            if match(.comma) {
                expressions.append(StringExpression(value: "\t"))
                continue
            }

            expressions.append(try parseExpression())
            usesSemicolon = false

            if match(.semicolon) {
                usesSemicolon = true
            } else if match(.comma) {
                expressions.append(StringExpression(value: "\t"))
            } else {
                break
            }
        }

        return PrintStatement(expressions: expressions, usesSemicolon: usesSemicolon)
    }

    private func parseLet() throws -> Statement {
        if match(.let_) {
            // LET keyword is optional
        }

        guard case .identifier(let varName) = peek().type else {
            throw BASICError.syntaxError("Expected variable name")
        }
        advance()

        guard match(.equal) else {
            throw BASICError.syntaxError("Expected = in assignment")
        }

        let expression = try parseExpression()
        return LetStatement(variable: varName, expression: expression)
    }

    private func parseInput() throws -> Statement {
        advance() // consume INPUT

        var prompt: String? = nil

        // Check for optional prompt string
        if case .string(let str) = peek().type {
            prompt = str
            advance()
            if match(.semicolon) || match(.comma) {
                // Continue
            }
        }

        var variables: [String] = []

        repeat {
            guard case .identifier(let varName) = peek().type else {
                throw BASICError.syntaxError("Expected variable name in INPUT")
            }
            variables.append(varName)
            advance()
        } while match(.comma)

        return InputStatement(prompt: prompt, variables: variables)
    }

    private func parseGoto() throws -> Statement {
        advance() // consume GOTO

        guard case .number(let lineNum) = peek().type else {
            throw BASICError.syntaxError("Expected line number after GOTO")
        }
        advance()

        return GotoStatement(lineNumber: Int(lineNum))
    }

    private func parseGosub() throws -> Statement {
        advance() // consume GOSUB

        guard case .number(let lineNum) = peek().type else {
            throw BASICError.syntaxError("Expected line number after GOSUB")
        }
        advance()

        return GosubStatement(lineNumber: Int(lineNum))
    }

    private func parseIf() throws -> Statement {
        advance() // consume IF

        let condition = try parseExpression()

        guard match(.then) else {
            throw BASICError.syntaxError("Expected THEN after IF condition")
        }

        // Check if THEN is followed by a line number (GOTO)
        if case .number(let lineNum) = peek().type {
            advance()
            let gotoStmt = GotoStatement(lineNumber: Int(lineNum))
            return IfStatement(condition: condition, thenStatement: gotoStmt)
        } else {
            let thenStatement = try parseStatement()
            return IfStatement(condition: condition, thenStatement: thenStatement)
        }
    }

    private func parseFor() throws -> Statement {
        advance() // consume FOR

        guard case .identifier(let varName) = peek().type else {
            throw BASICError.syntaxError("Expected variable in FOR statement")
        }
        advance()

        guard match(.equal) else {
            throw BASICError.syntaxError("Expected = in FOR statement")
        }

        let start = try parseExpression()

        guard match(.to) else {
            throw BASICError.syntaxError("Expected TO in FOR statement")
        }

        let end = try parseExpression()

        var step: Expression? = nil
        if match(.step) {
            step = try parseExpression()
        }

        return ForStatement(variable: varName, start: start, end: end, step: step)
    }

    private func parseNext() throws -> Statement {
        advance() // consume NEXT

        var variable: String? = nil
        if case .identifier(let varName) = peek().type {
            variable = varName
            advance()
        }

        return NextStatement(variable: variable)
    }

    private func parseData() throws -> Statement {
        advance() // consume DATA

        var values: [Value] = []

        repeat {
            if case .string(let str) = peek().type {
                values.append(.string(str))
                advance()
            } else if case .number(let num) = peek().type {
                values.append(.number(num))
                advance()
            } else {
                throw BASICError.syntaxError("Expected value in DATA statement")
            }
        } while match(.comma)

        return DataStatement(values: values)
    }

    private func parseRead() throws -> Statement {
        advance() // consume READ

        var variables: [String] = []

        repeat {
            guard case .identifier(let varName) = peek().type else {
                throw BASICError.syntaxError("Expected variable in READ statement")
            }
            variables.append(varName)
            advance()
        } while match(.comma)

        return ReadStatement(variables: variables)
    }

    private func parseDim() throws -> Statement {
        advance() // consume DIM

        var arrays: [(String, [Int])] = []

        repeat {
            guard case .identifier(let varName) = peek().type else {
                throw BASICError.syntaxError("Expected array name in DIM statement")
            }
            advance()

            guard match(.leftParen) else {
                throw BASICError.syntaxError("Expected ( after array name")
            }

            var dimensions: [Int] = []

            repeat {
                guard case .number(let size) = peek().type else {
                    throw BASICError.syntaxError("Expected dimension size")
                }
                dimensions.append(Int(size))
                advance()
            } while match(.comma)

            guard match(.rightParen) else {
                throw BASICError.syntaxError("Expected ) after array dimensions")
            }

            arrays.append((varName, dimensions))
        } while match(.comma)

        return DimStatement(arrays: arrays)
    }

    private func parseRem() throws -> Statement {
        advance() // consume REM
        // Skip everything until end of line
        var comment = ""
        while !check(.newline) && !check(.eof) {
            if case .string(let str) = peek().type {
                comment += str
            } else if case .identifier(let id) = peek().type {
                comment += id + " "
            } else if case .number(let num) = peek().type {
                comment += String(num) + " "
            }
            advance()
        }
        return RemStatement(comment: comment.trimmingCharacters(in: .whitespaces))
    }

    // MARK: - Expression Parsing

    private func parseExpression() throws -> Expression {
        return try parseOr()
    }

    private func parseOr() throws -> Expression {
        var expr = try parseAnd()

        while match(.or) {
            let right = try parseAnd()
            expr = BinaryExpression(left: expr, op: .or, right: right)
        }

        return expr
    }

    private func parseAnd() throws -> Expression {
        var expr = try parseComparison()

        while match(.and) {
            let right = try parseComparison()
            expr = BinaryExpression(left: expr, op: .and, right: right)
        }

        return expr
    }

    private func parseComparison() throws -> Expression {
        var expr = try parseAddition()

        while true {
            if match(.equal) {
                let right = try parseAddition()
                expr = BinaryExpression(left: expr, op: .equal, right: right)
            } else if match(.notEqual) {
                let right = try parseAddition()
                expr = BinaryExpression(left: expr, op: .notEqual, right: right)
            } else if match(.lessThan) {
                let right = try parseAddition()
                expr = BinaryExpression(left: expr, op: .lessThan, right: right)
            } else if match(.greaterThan) {
                let right = try parseAddition()
                expr = BinaryExpression(left: expr, op: .greaterThan, right: right)
            } else if match(.lessOrEqual) {
                let right = try parseAddition()
                expr = BinaryExpression(left: expr, op: .lessOrEqual, right: right)
            } else if match(.greaterOrEqual) {
                let right = try parseAddition()
                expr = BinaryExpression(left: expr, op: .greaterOrEqual, right: right)
            } else {
                break
            }
        }

        return expr
    }

    private func parseAddition() throws -> Expression {
        var expr = try parseMultiplication()

        while true {
            if match(.plus) {
                let right = try parseMultiplication()
                expr = BinaryExpression(left: expr, op: .add, right: right)
            } else if match(.minus) {
                let right = try parseMultiplication()
                expr = BinaryExpression(left: expr, op: .subtract, right: right)
            } else {
                break
            }
        }

        return expr
    }

    private func parseMultiplication() throws -> Expression {
        var expr = try parsePower()

        while true {
            if match(.multiply) {
                let right = try parsePower()
                expr = BinaryExpression(left: expr, op: .multiply, right: right)
            } else if match(.divide) {
                let right = try parsePower()
                expr = BinaryExpression(left: expr, op: .divide, right: right)
            } else {
                break
            }
        }

        return expr
    }

    private func parsePower() throws -> Expression {
        var expr = try parseUnary()

        if match(.power) {
            let right = try parsePower() // Right associative
            expr = BinaryExpression(left: expr, op: .power, right: right)
        }

        return expr
    }

    private func parseUnary() throws -> Expression {
        if match(.minus) {
            let expr = try parseUnary()
            return UnaryExpression(op: .negate, operand: expr)
        }

        if match(.not) {
            let expr = try parseUnary()
            return UnaryExpression(op: .not, operand: expr)
        }

        return try parsePrimary()
    }

    private func parsePrimary() throws -> Expression {
        // Numbers
        if case .number(let value) = peek().type {
            advance()
            return NumberExpression(value: value)
        }

        // Strings
        if case .string(let value) = peek().type {
            advance()
            return StringExpression(value: value)
        }

        // Identifiers (variables or functions)
        if case .identifier(let name) = peek().type {
            advance()

            // Check for function call
            if match(.leftParen) {
                var arguments: [Expression] = []

                if !check(.rightParen) {
                    repeat {
                        arguments.append(try parseExpression())
                    } while match(.comma)
                }

                guard match(.rightParen) else {
                    throw BASICError.syntaxError("Expected ) after function arguments")
                }

                return FunctionCallExpression(name: name, arguments: arguments)
            } else {
                return VariableExpression(name: name)
            }
        }

        // Parenthesized expression
        if match(.leftParen) {
            let expr = try parseExpression()
            guard match(.rightParen) else {
                throw BASICError.syntaxError("Expected ) after expression")
            }
            return expr
        }

        throw BASICError.syntaxError("Expected expression")
    }

    // MARK: - Helper Methods

    private func match(_ types: TokenType...) -> Bool {
        for type in types {
            if check(type) {
                advance()
                return true
            }
        }
        return false
    }

    private func check(_ type: TokenType) -> Bool {
        if isAtEnd() {
            return false
        }
        return typeMatches(peek().type, type)
    }

    private func typeMatches(_ t1: TokenType, _ t2: TokenType) -> Bool {
        switch (t1, t2) {
        case (.number, .number), (.string, .string), (.identifier, .identifier):
            return true
        case (.let_, .let_), (.if_, .if_), (.then, .then), (.goto, .goto):
            return true
        case (.stop, .stop), (.data, .data), (.for_, .for_), (.to, .to):
            return true
        case (.step, .step), (.next, .next), (.dim, .dim), (.gosub, .gosub):
            return true
        case (.def, .def), (.print, .print), (.input, .input), (.restore, .restore):
            return true
        case (.end, .end), (.rem, .rem), (.return_, .return_), (.read, .read):
            return true
        case (.plus, .plus), (.minus, .minus), (.multiply, .multiply), (.divide, .divide):
            return true
        case (.power, .power), (.equal, .equal), (.notEqual, .notEqual):
            return true
        case (.lessThan, .lessThan), (.greaterThan, .greaterThan):
            return true
        case (.lessOrEqual, .lessOrEqual), (.greaterOrEqual, .greaterOrEqual):
            return true
        case (.and, .and), (.or, .or), (.not, .not):
            return true
        case (.leftParen, .leftParen), (.rightParen, .rightParen):
            return true
        case (.comma, .comma), (.semicolon, .semicolon), (.colon, .colon):
            return true
        case (.newline, .newline), (.eof, .eof):
            return true
        default:
            return false
        }
    }

    private func peek() -> Token {
        return tokens[position]
    }

    @discardableResult
    private func advance() -> Token {
        if !isAtEnd() {
            position += 1
        }
        return tokens[position - 1]
    }

    private func isAtEnd() -> Bool {
        return peek().type == .eof || position >= tokens.count
    }
}
