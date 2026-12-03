
import SwiftUI
import Combine

struct LightItUpView: View {

    // Game Settings

    @State private var score = 0
    @State private var timeRemaining = 60
    @State private var lives = 3

    @State private var phase: LightGamePhase = .idle

    // High Score

    @AppStorage("lightItUpHighScore")
    private var highScore = 0

    // Card Settings

    @State private var activeCards: Set<Int> = []
    @State private var roundStart: Date?
    @State private var litDeadline: Date?

    // Timer

    private let gameTimer = Timer.publish(
        every: 0.1,
        on: .main,
        in: .common
    ).autoconnect()

    // Current Level

    private var elapsedTime: Int {
        60 - timeRemaining
    }

    private var currentLevel: LightLevel {

        if elapsedTime < 15 {
            return .level1
        } else if elapsedTime < 30 {
            return .level2
        } else if elapsedTime < 45 {
            return .level3
        } else {
            return .level4
        }
    }

    private var gridColumns: [GridItem] {
        Array(
            repeating: GridItem(.flexible(), spacing: 12),
            count: currentLevel.columnCount
        )
    }

    var body: some View {

        ZStack {

            Color(red: 0.07, green: 0.07, blue: 0.16)
                .ignoresSafeArea()

            VStack(spacing: 20) {

                // GAME TITLE

                Text("LIGHT IT UP")
                    .font(.system(size: 30, weight: .heavy))
                    .foregroundColor(.white)

                // SCORE

                Text("SCORE")
                    .font(.headline)
                    .foregroundColor(.white.opacity(0.7))

                Text("\(score)")
                    .font(.system(size: 55, weight: .heavy))
                    .foregroundColor(.white)

                // TIMER, LEVEL AND LIVES

                HStack(spacing: 15) {

                    VStack {
                        Text("TIME")
                            .font(.caption)
                            .foregroundColor(.gray)

                        Text("\(timeRemaining)s")
                            .font(.title2.bold())
                            .foregroundColor(.green)
                    }

                    Spacer()

                    VStack {
                        Text("LEVEL")
                            .font(.caption)
                            .foregroundColor(.gray)

                        Text("\(currentLevel.rawValue)")
                            .font(.title2.bold())
                            .foregroundColor(.yellow)
                    }

                    Spacer()

                    VStack {
                        Text("LIVES")
                            .font(.caption)
                            .foregroundColor(.gray)

                        Text(String(repeating: "❤️", count: lives))
                            .font(.title3)
                    }
                }
                .padding(.horizontal)

                // GAME GRID

                LazyVGrid(
                    columns: gridColumns,
                    spacing: 12
                ) {

                    ForEach(0..<currentLevel.cardCount, id: \.self) { index in

                        Button {
                            handleCardTap(index)
                        } label: {

                            RoundedRectangle(cornerRadius: 18)
                                .fill(
                                    activeCards.contains(index)
                                    ? Color.yellow
                                    : Color.white.opacity(0.12)
                                )
                                .frame(height: 85)
                                .overlay {

                                    Image(
                                        systemName: activeCards.contains(index)
                                        ? "bolt.fill"
                                        : "square.fill"
                                    )
                                    .font(.system(size: 28))
                                    .foregroundColor(
                                        activeCards.contains(index)
                                        ? .white
                                        : .white.opacity(0.2)
                                    )
                                }
                                .shadow(
                                    color: activeCards.contains(index)
                                    ? .yellow.opacity(0.7)
                                    : .clear,
                                    radius: 15
                                )
                        }
                        .buttonStyle(.plain)
                        .disabled(phase == .over)
                    }
                }
                .padding(.horizontal, 10)

                // GAME INSTRUCTIONS

                if phase == .idle {

                    Text("TAP ANY CARD TO START")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.7))

                } else if phase == .playing {

                    Text("Tap the glowing cards!")
                        .font(.headline)
                        .foregroundColor(.yellow)

                } else {

                    Text("ROUND OVER")
                        .font(.title2.bold())
                        .foregroundColor(.pink)
                }

                // GAME OVER SCREEN

                if phase == .over {

                    Text("Final Score: \(score)")
                        .font(.title2.bold())
                        .foregroundColor(.white)

                    Text("Best Score: \(highScore)")
                        .font(.headline)
                        .foregroundColor(.yellow)

                    Button(action: resetGame) {

                        Text("PLAY AGAIN")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.purple)
                            .clipShape(Capsule())
                    }
                    .padding(.horizontal, 30)
                }
            }
            .padding()
        }

        // TIMER UPDATE

        .onReceive(gameTimer) { _ in
            updateGame()
        }
    }

    // Start Game

    private func startGame() {

        score = 0
        lives = 3
        timeRemaining = 60

        phase = .playing

        roundStart = Date()

        showNextTargets()
    }

    // Show Random Glowing Cards

    private func showNextTargets() {

        guard phase == .playing else {
            return
        }

        let selectedCards = (0..<currentLevel.cardCount)
            .shuffled()
            .prefix(currentLevel.litCardCount)

        activeCards = Set(selectedCards)

        litDeadline = Date().addingTimeInterval(
            currentLevel.litWindow
        )
    }

    // Handle Card Tap

    private func handleCardTap(_ index: Int) {

        // First tap starts the game

        if phase == .idle {
            startGame()
            return
        }

        guard phase == .playing else {
            return
        }

        // Correct card

        if activeCards.contains(index) {

            score += 1

            activeCards.remove(index)

            // Generate new targets when all are tapped

            if activeCards.isEmpty {
                litDeadline = nil
                showNextTargets()
            }

        } else {

            // Wrong card

            activeCards = []
            litDeadline = nil

            loseLife()

            showNextTargets()
        }
    }

    // Lose Life

    private func loseLife() {

        lives -= 1

        if lives <= 0 {
            finishGame()
        }
    }

    // Update Timer

    private func updateGame() {

        guard phase == .playing,
              let start = roundStart else {
            return
        }

        let elapsed = Int(Date().timeIntervalSince(start))

        timeRemaining = max(0, 60 - elapsed)

        // Check whether glowing cards expired

        if let deadline = litDeadline,
           Date() >= deadline {

            activeCards = []
            litDeadline = nil

            loseLife()

            if phase == .playing {
                showNextTargets()
            }
        }

        // End after 60 seconds

        if timeRemaining <= 0 {
            finishGame()
        }
    }

    // Finish Game

    private func finishGame() {

        phase = .over

        activeCards = []
        litDeadline = nil

        if score > highScore {
            highScore = score
        }
    }

    // Reset Game

    private func resetGame() {

        score = 0
        lives = 3
        timeRemaining = 60

        activeCards = []

        roundStart = nil
        litDeadline = nil

        phase = .idle
    }
}

// Game Levels

enum LightLevel: Int {

    case level1 = 1
    case level2 = 2
    case level3 = 3
    case level4 = 4

    var cardCount: Int {

        switch self {
        case .level1: return 3
        case .level2: return 4
        case .level3: return 6
        case .level4: return 9
        }
    }

    var columnCount: Int {

        switch self {
        case .level1: return 3
        case .level2: return 4
        case .level3: return 3
        case .level4: return 3
        }
    }

    var litWindow: Double {

        switch self {
        case .level1: return 1.5
        case .level2: return 1.2
        case .level3: return 1.0
        case .level4: return 0.8
        }
    }

    var litCardCount: Int {

        switch self {
        case .level1: return 1
        case .level2: return 1
        case .level3: return 1
        case .level4: return 2
        }
    }
}

// Game Phase

enum LightGamePhase {
    case idle
    case playing
    case over
}

#Preview {
    LightItUpView()
}
