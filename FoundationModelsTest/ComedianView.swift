//
//  ContentView.swift
//  FoundationModels
//
//  Created by Wesley de Groot on 23/08/2025.
//

import SwiftUI
import FoundationModels
import SwiftExtras

struct ComedianView: View {
    @State private var instructions = "You're a comedian, you tell short jokes."
    @State private var input = "Tell a random joke"
    @State private var answer: String?
    @State private var errorMessage: Error? {
        didSet {
            print(errorMessage?.localizedDescription ?? "No error")
        }
    }

    var body: some View {
        Form {
            if !SystemLanguageModel.default.isAvailable {
                Section("Warning") {
                    HStack {
                        Image(systemName: "exclamationmark.triangle")
                        Text("Apple Intelligence is not available.")
                    }
                }
            }

            Section("Inputs") {
                TextField("Instruction", text: $instructions)
                TextField("Input", text: $input)

                Button("Generate answer") {
                    generate(
                        instructions: instructions,
                        input: input
                    )
                }
            }

            if let errorMessage {
                Section("Error") {
                    Text(errorMessage.localizedDescription)
                        .onTapGesture {
                            UIPasteboard.general.string = errorMessage.localizedDescription
                        }
                }
            }

            if let answer {
                Section("Answer") {
                    Text(answer)
                        .onTapGesture {
                            UIPasteboard.general.string = answer
                        }
                }
            }
        }
        .showError(error: $errorMessage)
    }

    func generate(instructions: String, input: String) {
        Task {
            do {
                let model = SystemLanguageModel(
                    guardrails: .permissiveContentTransformations
                )
                let session = LanguageModelSession(
                    model: model,
                    // if i use this model, i get error "The operation couldn’t be completed. (FoundationModels.LanguageModelSession.GenerationError error -1.)"
//                    instructions: instructions
                )
                let response = try await session.respond(
                    to: input
                )

                answer = response.content
            } catch LanguageModelSession.GenerationError.refusal(let refusal, _) {
                    // Generate an explanation for the refusal.
                    if let message = try? await refusal.explanation {
                        self.errorMessage = CustomError(
                            message: message.content
                        )
                    }
            } catch {
                self.errorMessage = error
            }
        }
    }
}
//
//public struct CustomError: Error {
//    let message: String
//
//    /// Create a (custom) error.
//    ///
//    /// This allows you to create a custom error message.
//    ///
//    /// - Parameter message: The error message
//    public init(message: String) {
//        self.message = message
//    }
//}
//
//extension CustomError: LocalizedError {
//    /// A localized message describing what error occurred.
//    ///
//    /// This is the error message wrapped in a `LocalizedStringKey`.
//    public var errorDescription: String? {
//        NSLocalizedString(message, comment: "")
//    }
//}

#Preview {
    ComedianView()
}
