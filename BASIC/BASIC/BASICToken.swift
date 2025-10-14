//
//  BASICToken.swift
//  BASIC
//
//  Token types for BASIC language lexer
//

import Foundation

enum TokenType: Equatable {
    case number(Double)
    case string(String)
    case identifier(String)
    case lineNumber(Int)

    // Keywords
    case let_
    case if_
    case then
    case goto
    case stop
    case data
    case for_
    case to
    case step
    case next
    case dim
    case gosub
    case def
    case print
    case input
    case restore
    case end
    case rem
    case return_
    case read

    // Operators
    case plus
    case minus
    case multiply
    case divide
    case power
    case equal
    case notEqual
    case lessThan
    case greaterThan
    case lessOrEqual
    case greaterOrEqual

    // Logical operators
    case and
    case or
    case not

    // Delimiters
    case leftParen
    case rightParen
    case comma
    case semicolon
    case colon

    // Special
    case newline
    case eof
}

struct Token {
    let type: TokenType
    let line: Int
    let column: Int
}
