//
//  ContentView2.swift
//  FoundationModels Test
//
//  Created by Wesley de Groot on 29/08/2025.
//

import SwiftUI
import FoundationModels
import SwiftExtras

struct Assistant1 {
    private let model = SystemLanguageModel.default

    public var isAvailable: Bool {
        return SystemLanguageModel.default.isAvailable
    }

    private let session = LanguageModelSession() // <- Generates crash

    func generateResponse(from message: String) async throws -> String {
        let val = try await session.respond(to: message)
        return val.content
    }
}

struct StateListerView: View {
    @State private var message: String = "List all states in USA."
    @State private var answers: [String] = []
    private let assistant = Assistant1()
    @State private var errorMessage: Error? {
        didSet {
            print(errorMessage?.localizedDescription ?? "No error")
        }
    }

    var body: some View {
        VStack {
            if !SystemLanguageModel.default.isAvailable {
                Text("Apple Intelligence is not available yet.")
            }

            TextField("Ask your question", text: $message)
                .padding()

            Button("Generate hashtags") {
                Task {
                    do {
                        answers.insert(
                            try await assistant.generateResponse(from: message),
                            at: 0
                        )
                    } catch {
                        errorMessage = error
                    }
                }
            }
            .disabled(!SystemLanguageModel.default.isAvailable)

            Divider()

            List {
                ForEach(answers, id: \.self) { answer in
                    Text(answer)
                }
            }
        }
        .showError(error: $errorMessage)
    }
}

#Preview {
    StateListerView()
}
