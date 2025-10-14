//
//  ContentView.swift
//  BASIC
//
//  Created by i on 2025/10/14.
//

import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @StateObject private var interpreter = BASICInterpreter()
    @State private var codeInput: String = """
10 PRINT "Hello, BASIC!"
20 FOR I = 1 TO 5
30 PRINT "Count: "; I
40 NEXT I
50 PRINT "Done!"
60 END
"""
    @State private var userInput: String = ""
    @State private var showFilePicker = false
    @State private var showSamples = false
    @State private var samples: [SampleProgram] = []

    var body: some View {
        HSplitView {
            // Left panel - Code editor
            VStack(spacing: 0) {
                // Toolbar
                HStack {
                    Text("BASIC Code Editor")
                        .font(.headline)
                    Spacer()

                    Button(action: { showSamples = true }) {
                        Label("Samples", systemImage: "list.bullet")
                    }

                    Button(action: { showFilePicker = true }) {
                        Label("Open", systemImage: "folder.badge.plus")
                    }

                    Button(action: clearCode) {
                        Label("Clear", systemImage: "trash")
                    }

                    Button(action: runProgram) {
                        Label("Run", systemImage: "play.fill")
                    }
                    .disabled(interpreter.isRunning)
                    .keyboardShortcut("r", modifiers: [.command])
                }
                .padding()
                .background(Color(NSColor.controlBackgroundColor))

                // Code editor
                TextEditor(text: $codeInput)
                    .font(.system(.body, design: .monospaced))
                    .padding(8)
            }

            // Right panel - Output and input
            VStack(spacing: 0) {
                // Output toolbar
                HStack {
                    Text("Output")
                        .font(.headline)
                    Spacer()

                    if interpreter.isRunning {
                        ProgressView()
                            .scaleEffect(0.7)
                    }

                    Button(action: { interpreter.clearOutput() }) {
                        Label("Clear", systemImage: "trash")
                    }
                }
                .padding()
                .background(Color(NSColor.controlBackgroundColor))

                // Output display
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(interpreter.output.isEmpty ? "Ready." : interpreter.output)
                                .font(.system(.body, design: .monospaced))
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .id("output")

                            if let error = interpreter.error {
                                Text(error)
                                    .foregroundColor(.red)
                                    .font(.system(.body, design: .monospaced))
                            }
                        }
                        .padding(8)
                    }
                    .background(Color(NSColor.textBackgroundColor))
                    .onChange(of: interpreter.output) { _ in
                        withAnimation {
                            proxy.scrollTo("output", anchor: .bottom)
                        }
                    }
                }

                // Input area
                if interpreter.isWaitingForInput {
                    HStack {
                        TextField("Enter input...", text: $userInput)
                            .textFieldStyle(.roundedBorder)
                            .onSubmit {
                                submitInput()
                            }

                        Button("Submit") {
                            submitInput()
                        }
                        .keyboardShortcut(.return)
                    }
                    .padding(8)
                    .background(Color(NSColor.controlBackgroundColor))
                }
            }
        }
        .sheet(isPresented: $showSamples) {
            SampleProgramsView(samples: samples, onSelect: { program in
                codeInput = program.code
                showSamples = false
            })
        }
        .fileImporter(
            isPresented: $showFilePicker,
            allowedContentTypes: [.text, .plainText],
            allowsMultipleSelection: false
        ) { result in
            handleFileImport(result: result)
        }
        .onAppear {
            loadSamples()
        }
    }

    private func runProgram() {
        interpreter.loadAndRun(program: codeInput)
    }

    private func clearCode() {
        codeInput = ""
    }

    private func submitInput() {
        interpreter.provideInput(userInput)
        userInput = ""
    }

    private func handleFileImport(result: Result<[URL], Error>) {
        do {
            guard let url = try result.get().first else { return }
            let content = try FileLoader.loadBASICFile(url: url)
            codeInput = content
        } catch {
            interpreter.output += "\nError loading file: \(error.localizedDescription)\n"
        }
    }

    private func loadSamples() {
        Task {
            do {
                samples = try await FileLoader.downloadSamplePrograms()
            } catch {
                print("Error loading samples: \(error)")
            }
        }
    }
}

struct SampleProgramsView: View {
    let samples: [SampleProgram]
    let onSelect: (SampleProgram) -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Sample Programs")
                    .font(.headline)
                Spacer()
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))

            List(samples) { program in
                Button(action: { onSelect(program) }) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(program.name)
                            .font(.headline)
                        Text(program.description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(width: 400, height: 500)
    }
}

#Preview {
    ContentView()
}
