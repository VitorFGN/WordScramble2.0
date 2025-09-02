//
//  ContentView.swift
//  WordScramble2.0
//
//  Created by Vitor Grangeia on 19/06/25.
//

import SwiftUI

struct ContentView: View {
    
    @State private var usedWords = [String]()  // Palavras já usadas
    @State private var rootWord = ""           // Palavra base
    @State private var newWord = ""            // Palavra digitada no momento
    @State private var errorTitle = ""
    @State private var errorMessage = ""
    @State private var showingError = false
    @State private var score = 0  // Pontuação total


    func wordError(title: String, message: String) {
        errorTitle = title
        errorMessage = message
        showingError = true
    }

    var body: some View {
        NavigationStack {
                List {
                    Section("Score") {
                        Text("\(score)")
                            .font(.headline)
                    }

                    Section {
                        TextField("Enter your word", text: $newWord)
                            .textInputAutocapitalization(.never)
                    }
                    Section {
                        ForEach(usedWords, id: \.self) { word in
                            HStack {
                                Image(systemName: "\(word.count).circle")
                                Text(word)
                            }
                        }
                    }
                }
                .navigationTitle(rootWord)
                .onSubmit(addNewWord)
                .onAppear(perform: startGame)
            
                .alert(errorTitle, isPresented: $showingError) {
                    Button("OK") { }
                } message: {
                    Text(errorMessage)
                }
                .toolbar {
                    Button("New word") {
                        startGame()
                        usedWords.removeAll()
                        score = 0
                    }
                }
            }
    }
    
    func addNewWord() {
        let answer = newWord.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        guard sizeWord(word: answer) else {
            wordError(title: "Word is short", message: "minimum 3 characters")
            return }
        
        guard isOriginal(word: answer) else {
            wordError(title: "Word used already", message: "Be more original")
            return
        }

        guard isPossible(word: answer) else {
            wordError(title: "Word not possible", message: "You can't spell that word from '\(rootWord)'!")
            return
        }

        guard isReal(word: answer) else {
            wordError(title: "Word not recognized", message: "You can't just make them up, you know!")
            return
        }

        usedWords.insert(answer, at: 0)
        score += answer.count
        newWord = ""
    }
    
    func startGame() {
        // 1. Encontra a URL do arquivo start.txt dentro do bundle do app
        if let startWordsURL = Bundle.main.url(forResource: "start", withExtension: "txt") {
            
            // 2. Tenta carregar o conteúdo do arquivo como uma string
            if let startWords = try? String(contentsOf: startWordsURL, encoding: .utf8) {
                
                // 3. Divide o conteúdo da string em várias palavras, separadas por quebra de linha
                let allWords = startWords.components(separatedBy: "\n")
                
                // 4. Escolhe uma palavra aleatória, ou "silkworm" se estiver vazio
                rootWord = allWords.randomElement() ?? "silkworm"
                
                return  // Tudo certo, saímos da função
            }
        }

        // Se chegarmos aqui, houve um erro (não achou ou não conseguiu ler o arquivo)
        fatalError("Could not load start.txt from bundle.")
    }
    
    func isOriginal(word: String) -> Bool {
        !usedWords.contains(word)
    }
    
    func isPossible(word: String) -> Bool {
        var tempWord = rootWord

        for letter in word {
            if let pos = tempWord.firstIndex(of: letter) {
                tempWord.remove(at: pos)
            } else {
                return false
            }
        }

        return true
    }
    
    func isReal(word: String) -> Bool {
        let checker = UITextChecker()
        let range = NSRange(location: 0, length: word.utf16.count)
        let misspelledRange = checker.rangeOfMisspelledWord(
            in: word,
            range: range,
            startingAt: 0,
            wrap: false,
            language: "en"
        )

        return misspelledRange.location == NSNotFound
    }
    
    func sizeWord(word: String) -> Bool {
        
        let tempoRootWord = rootWord
        
        if word.count < 3 {
            return false
        } else if tempoRootWord == word {
            return false
        }
        
        return true
    }


}

#Preview {
    ContentView()
}
