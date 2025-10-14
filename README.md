# BASIC Interpreter

A full-featured BASIC language interpreter built with Swift and SwiftUI for macOS. This interpreter supports classic BASIC programs including those from the [Basic Computer Games](https://github.com/coding-horror/basic-computer-games) repository.

[中文版 README](README_zh.md)

## Screenshots

![INPUT](Screenshots/INPUT.png)

![Samples](Screenshots/Samples.png)

![PRINT](Screenshots/PRINT.png)

## Features

### Supported BASIC Keywords

Based on the classic BASIC language specification:

| Keyword | Chinese | Description |
|---------|---------|-------------|
| LET | 让、令 | Variable assignment |
| IF/THEN | 如果/则 | Conditional execution |
| GOTO | 转移到 | Jump to line number |
| GOSUB | 转子 | Call subroutine |
| RETURN | 返回 | Return from subroutine |
| FOR/TO/STEP/NEXT | 对于/到/步进值/下一个 | Loop construct |
| PRINT | 打印 | Output text |
| INPUT | 输入 | Read user input |
| DATA/READ/RESTORE | 数据/读/恢复 | Data storage and retrieval |
| DIM | 维数 | Dimension arrays |
| DEF | 定义函数 | Define functions |
| REM | 注释 | Comments |
| STOP/END | 停止/结束 | Program termination |

### Built-in Functions

**Mathematical:**
- `ABS(x)` - Absolute value
- `INT(x)` - Integer part
- `SQR(x)` - Square root
- `SIN(x)`, `COS(x)`, `TAN(x)`, `ATN(x)` - Trigonometric functions
- `EXP(x)`, `LOG(x)` - Exponential and logarithm
- `RND` - Random number (0-1)

**String Functions:**
- `LEN(s$)` - String length
- `VAL(s$)` - Convert string to number
- `STR$(n)` - Convert number to string
- `LEFT$(s$, n)` - Left substring
- `RIGHT$(s$, n)` - Right substring
- `MID$(s$, start, len)` - Middle substring
- `TAB(n)` - Spacing

## Project Structure

```
BASIC/
├── BASIC/
│   ├── BASICToken.swift       # Token definitions
│   ├── BASICLexer.swift       # Lexical analyzer
│   ├── BASICAST.swift         # AST nodes and expressions
│   ├── BASICParser.swift      # Syntax parser
│   ├── BASICContext.swift     # Runtime context
│   ├── BASICInterpreter.swift # Main interpreter
│   ├── FileLoader.swift       # File I/O and samples
│   ├── ContentView.swift      # SwiftUI interface
│   └── BASICApp.swift         # App entry point
```

## Building and Running

### From Xcode:
1. Open `BASIC.xcodeproj` in Xcode
2. Press `Cmd+R` to build and run
3. The interpreter window will appear with a code editor and output panel

### From Command Line:
```bash
cd BASIC
xcodebuild -project BASIC.xcodeproj -scheme BASIC -configuration Debug build
open Build/Products/Debug/BASIC.app
```

## Usage

### Running Programs:
1. Type or paste BASIC code in the left editor panel
2. Click the "Run" button or press `Cmd+R`
3. Output appears in the right panel
4. For INPUT statements, an input field will appear at the bottom

### Sample Programs:
- Click the "Samples" button to load pre-made example programs
- Examples include: Number Guessing Game, Countdown, Calculator, etc.

### Loading Files:
- Click "Open" to load .BAS files from disk
- Supports standard text encoding (UTF-8/ASCII)

### Example Program:

```basic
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
```

## Architecture

### Interpreter Pipeline:

1. **Lexer** (`BASICLexer.swift`): Tokenizes input text
2. **Parser** (`BASICParser.swift`): Builds Abstract Syntax Tree
3. **Context** (`BASICContext.swift`): Manages runtime state
4. **Interpreter** (`BASICInterpreter.swift`): Executes parsed program

### Key Components:

- **Token Types**: Keywords, operators, literals, identifiers
- **Expression Evaluation**: Supports arithmetic, logical, and string operations
- **Statement Execution**: All standard BASIC statements
- **Control Flow**: GOTO, GOSUB/RETURN, FOR/NEXT loops
- **Variable Storage**: Numbers and strings with $ suffix
- **Array Support**: Multi-dimensional arrays via DIM

## Running Programs from basic-computer-games

The interpreter is compatible with many classic BASIC programs. To run programs from the repository:

1. Download a .BAS file from [basic-computer-games](https://github.com/coding-horror/basic-computer-games)
2. Some programs may need minor modifications for compatibility:
   - Remove line numbers from REM statements if they cause issues
   - Ensure INPUT prompts are properly quoted
   - Check that PRINT statements use semicolons for proper spacing

## Keyboard Shortcuts

- `Cmd+R` - Run program
- `Enter` - Submit input (when input field is active)

## System Requirements

- macOS 26.0 or later
- Xcode 26.0 or later for building
- Swift 5.0

## License

Created as an educational project implementing the BASIC programming language.
