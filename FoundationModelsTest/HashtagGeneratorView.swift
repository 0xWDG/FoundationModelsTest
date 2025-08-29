//
//  ContentView3.swift
//  FoundationModels Test
//
//  Created by Wesley de Groot on 29/08/2025.
//

import SwiftUI
import FoundationModels
import SwiftExtras

@Generable
struct Tags {
    @Guide(description: "The value of the hashtags, must be camelCased and prefixed with a # symbol.", .count(5))
    let values: [String]
}

struct Assistant2 {
    private static let model = SystemLanguageModel.default

    public static var isAvailable: Bool {
        return model.isAvailable
    }

    private let session = LanguageModelSession(model: .init(useCase: .general)) {
        """
        Your job is to assist the user in writing social media posts. 
        The users is writing for the Mastodon platforms, where posts are usually not longer than 500 characters.
        """
    }

    func generateTags(from message: String) async throws -> Tags {
            let response = try await session.respond(
                to: "Generate a list of hashtags for this social media post: \(message).",
                generating: Tags.self
            )
        return response.content
    }
}

struct HashtagGeneratorView: View {
    @State private var message: String = "This is a post about national parks in the USA."
    @State private var answers: [String] = []
    @State private var errorMessage: Error? {
        didSet {
            print(errorMessage?.localizedDescription ?? "No error")
        }
    }

    private let assistant = Assistant2()

    var body: some View {
        VStack {
            if !SystemLanguageModel.default.isAvailable {
                Text("Apple Intelligence is not available yet.")
            }

            TextField("Message", text: $message)
                .padding()

            Button("Generate hashtags") {
                Task {
                    do {
                        answers.insert(
                            try await assistant.generateTags(from: message).values.joined(separator: ", "),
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
    HashtagGeneratorView()
}
