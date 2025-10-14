//
//  BASICLexer.swift
//  BASIC
//
//  Lexical analyzer for BASIC language
//

import Foundation

class BASICLexer {
    private let input: String
    private var position: String.Index
    private var line: Int = 1
    private var column: Int = 1

    init(input: String) {
        self.input = input
        self.position = input.startIndex
    }

    func tokenize() -> [Token] {
        var tokens: [Token] = []

        while position < input.endIndex {
            skipWhitespace()

            if position >= input.endIndex {
                break
            }

            let char = input[position]

            // Skip comments (REM)
            if char == "R" || char == "r" {
                if let remToken = tryParseKeyword() {
                    if case .rem = remToken.type {
                        skipToEndOfLine()
                        tokens.append(remToken)
                        continue
                    } else {
                        tokens.append(remToken)
                        continue
                    }
                }
            }

            // Numbers (including line numbers)
            if char.isNumber {
                tokens.append(parseNumber())
                continue
            }

            // Strings
            if char == "\"" {
                tokens.append(parseString())
                continue
            }

            // Keywords and identifiers
            if char.isLetter {
                tokens.append(parseKeywordOrIdentifier())
                continue
            }

            // Operators and delimiters
            switch char {
            case "+":
                tokens.append(Token(type: .plus, line: line, column: column))
                advance()
            case "-":
                tokens.append(Token(type: .minus, line: line, column: column))
                advance()
            case "*":
                tokens.append(Token(type: .multiply, line: line, column: column))
                advance()
            case "/":
                tokens.append(Token(type: .divide, line: line, column: column))
                advance()
            case "^":
                tokens.append(Token(type: .power, line: line, column: column))
                advance()
            case "=":
                tokens.append(Token(type: .equal, line: line, column: column))
                advance()
            case "<":
                advance()
                if position < input.endIndex && input[position] == "=" {
                    tokens.append(Token(type: .lessOrEqual, line: line, column: column - 1))
                    advance()
                } else if position < input.endIndex && input[position] == ">" {
                    tokens.append(Token(type: .notEqual, line: line, column: column - 1))
                    advance()
                } else {
                    tokens.append(Token(type: .lessThan, line: line, column: column - 1))
                }
            case ">":
                advance()
                if position < input.endIndex && input[position] == "=" {
                    tokens.append(Token(type: .greaterOrEqual, line: line, column: column - 1))
                    advance()
                } else {
                    tokens.append(Token(type: .greaterThan, line: line, column: column - 1))
                }
            case "(":
                tokens.append(Token(type: .leftParen, line: line, column: column))
                advance()
            case ")":
                tokens.append(Token(type: .rightParen, line: line, column: column))
                advance()
            case ",":
                tokens.append(Token(type: .comma, line: line, column: column))
                advance()
            case ";":
                tokens.append(Token(type: .semicolon, line: line, column: column))
                advance()
            case ":":
                tokens.append(Token(type: .colon, line: line, column: column))
                advance()
            case "\n":
                tokens.append(Token(type: .newline, line: line, column: column))
                line += 1
                column = 1
                advance()
            default:
                advance()
            }
        }

        tokens.append(Token(type: .eof, line: line, column: column))
        return tokens
    }

    private func advance() {
        if position < input.endIndex {
            position = input.index(after: position)
            column += 1
        }
    }

    private func peek(_ offset: Int = 0) -> Character? {
        var pos = position
        for _ in 0..<offset {
            if pos < input.endIndex {
                pos = input.index(after: pos)
            } else {
                return nil
            }
        }
        return pos < input.endIndex ? input[pos] : nil
    }

    private func skipWhitespace() {
        while position < input.endIndex {
            let char = input[position]
            if char == " " || char == "\t" || char == "\r" {
                advance()
            } else {
                break
            }
        }
    }

    private func skipToEndOfLine() {
        while position < input.endIndex && input[position] != "\n" {
            advance()
        }
    }

    private func parseNumber() -> Token {
        let startColumn = column
        var numStr = ""
        var hasDecimal = false

        while position < input.endIndex {
            let char = input[position]
            if char.isNumber {
                numStr.append(char)
                advance()
            } else if char == "." && !hasDecimal {
                numStr.append(char)
                hasDecimal = true
                advance()
            } else {
                break
            }
        }

        let value = Double(numStr) ?? 0
        return Token(type: .number(value), line: line, column: startColumn)
    }

    private func parseString() -> Token {
        let startColumn = column
        advance() // Skip opening quote
        var str = ""

        while position < input.endIndex && input[position] != "\"" {
            str.append(input[position])
            advance()
        }

        if position < input.endIndex {
            advance() // Skip closing quote
        }

        return Token(type: .string(str), line: line, column: startColumn)
    }

    private func parseKeywordOrIdentifier() -> Token {
        let startColumn = column
        var identifier = ""

        while position < input.endIndex {
            let char = input[position]
            if char.isLetter || char.isNumber || char == "$" || char == "%" {
                identifier.append(char)
                advance()
            } else {
                break
            }
        }

        let upperIdentifier = identifier.uppercased()
        let tokenType: TokenType

        switch upperIdentifier {
        case "LET":
            tokenType = .let_
        case "IF":
            tokenType = .if_
        case "THEN":
            tokenType = .then
        case "GOTO":
            tokenType = .goto
        case "STOP":
            tokenType = .stop
        case "DATA":
            tokenType = .data
        case "FOR":
            tokenType = .for_
        case "TO":
            tokenType = .to
        case "STEP":
            tokenType = .step
        case "NEXT":
            tokenType = .next
        case "DIM":
            tokenType = .dim
        case "GOSUB":
            tokenType = .gosub
        case "DEF":
            tokenType = .def
        case "PRINT":
            tokenType = .print
        case "INPUT":
            tokenType = .input
        case "RESTORE":
            tokenType = .restore
        case "END":
            tokenType = .end
        case "REM":
            tokenType = .rem
        case "RETURN":
            tokenType = .return_
        case "READ":
            tokenType = .read
        case "AND":
            tokenType = .and
        case "OR":
            tokenType = .or
        case "NOT":
            tokenType = .not
        default:
            tokenType = .identifier(identifier)
        }

        return Token(type: tokenType, line: line, column: startColumn)
    }

    private func tryParseKeyword() -> Token? {
        let savedPosition = position
        let savedColumn = column

        var identifier = ""
        while position < input.endIndex {
            let char = input[position]
            if char.isLetter {
                identifier.append(char)
                advance()
            } else {
                break
            }
        }

        let upperIdentifier = identifier.uppercased()
        if upperIdentifier == "REM" {
            let token = Token(type: .rem, line: line, column: savedColumn)
            return token
        }

        // Reset position if not REM
        position = savedPosition
        column = savedColumn
        return nil
    }
}
