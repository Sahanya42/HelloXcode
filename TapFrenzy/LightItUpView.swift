
import SwiftUI
import Combine

struct LightItUpView: View {

    // MARK: - Game Settings

    @State private var score = 0
    @State private var timeRemaining = 60
    @State private var lives = 3

    @State private var phase: LightGamePhase = .idle

    // MARK: - High Score

    @AppStorage("lightItUpHighScore")
    private var highScore = 0

    // MARK: - Card Settings

    @State private var activeCards: Set<Int> = []
    @State private var roundStart: Date?
    @State private var litDeadline: Date?

    // MARK: - Timer

    private let gameTimer = Timer.publish(
        every: 0.1,
        on: .main,
        in: .common
    ).autoconnect()

    // MARK: - Theme

    private let accentPurple = Color.purple

    private let lightPurple = Color(
        red: 0.95,
        green: 0.92,
        blue: 1.0
    )

    private let backgroundColor = Color.white

    // MARK: - Current Level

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

    // MARK: - Main View

    var body: some View {

        ZStack {

            backgroundColor
                .ignoresSafeArea()

            ScrollView {

                VStack(spacing: 25) {

                    // GAME HEADER

                    HStack {

                        VStack(alignment: .leading, spacing: 5) {

                            Text("LIGHT IT UP")
                                .font(.system(
                                    size: 26,
                                    weight: .heavy
                                ))
                                .tracking(1)
                                .foregroundColor(.black)

                            Text("Test your speed and reflexes")
                                .font(.system(size: 13))
                                .foregroundColor(.gray)
                        }

                        Spacer()

                        Image(systemName: "bolt.fill")
                            .font(.system(size: 25))
                            .foregroundColor(accentPurple)
                            .padding(16)
                            .background(lightPurple)
                            .clipShape(Circle())
                    }

                    // SCORE SECTION

                    VStack(spacing: 8) {

                        Text("YOUR SCORE")
                            .font(.system(
                                size: 12,
                                weight: .semibold
                            ))
                            .tracking(2)
                            .foregroundColor(.gray)

                        Text("\(score)")
                            .font(.system(
                                size: 55,
                                weight: .heavy
                            ))
                            .foregroundColor(.black)

                        HStack(spacing: 6) {

                            Image(systemName: "trophy.fill")
                                .foregroundColor(
                                    Color(red: 0.90, green: 0.65, blue: 0.15)
                                )

                            Text("BEST: \(highScore)")
                                .font(.system(
                                    size: 13,
                                    weight: .semibold
                                ))
                                .foregroundColor(.gray)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)

                    // GAME INFORMATION

                    HStack(spacing: 12) {

                        statView(
                            title: "TIME",
                            value: "\(timeRemaining)s",
                            icon: "clock",
                            color: accentPurple
                        )

                        statView(
                            title: "LEVEL",
                            value: "\(currentLevel.rawValue)",
                            icon: "chart.bar.fill",
                            color: accentPurple
                        )

                        VStack(spacing: 9) {

                            Image(systemName: "heart.fill")
                                .font(.system(size: 17))
                                .foregroundColor(accentPurple)

                            Text("LIVES")
                                .font(.system(
                                    size: 10,
                                    weight: .semibold
                                ))
                                .tracking(1)
                                .foregroundColor(.gray)

                            HStack(spacing: 3) {

                                ForEach(0..<3, id: \.self) { index in

                                    Image(systemName: "heart.fill")
                                        .font(.system(size: 11))
                                        .foregroundColor(
                                            index < lives
                                            ? accentPurple
                                            : Color.gray.opacity(0.2)
                                        )
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 95)
                        .background(Color.white)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 16)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(
                                    Color.gray.opacity(0.15),
                                    lineWidth: 1
                                )
                        )
                    }

                    // GAME GRID

                    VStack(spacing: 15) {

                        HStack {

                            Text("GAME BOARD")
                                .font(.system(
                                    size: 12,
                                    weight: .semibold
                                ))
                                .tracking(2)
                                .foregroundColor(.gray)

                            Spacer()

                            Text("LEVEL \(currentLevel.rawValue)")
                                .font(.system(
                                    size: 12,
                                    weight: .bold
                                ))
                                .foregroundColor(accentPurple)
                        }

                        LazyVGrid(
                            columns: gridColumns,
                            spacing: 12
                        ) {

                            ForEach(
                                0..<currentLevel.cardCount,
                                id: \.self
                            ) { index in

                                Button {

                                    handleCardTap(index)

                                } label: {

                                    RoundedRectangle(cornerRadius: 15)
                                        .fill(
                                            activeCards.contains(index)
                                            ? accentPurple
                                            : lightPurple
                                        )
                                        .frame(height: 85)
                                        .overlay {

                                            Image(
                                                systemName: activeCards.contains(index)
                                                ? "bolt.fill"
                                                : "square.fill"
                                            )
                                            .font(.system(size: 25))
                                            .foregroundColor(
                                                activeCards.contains(index)
                                                ? .white
                                                : accentPurple.opacity(0.18)
                                            )
                                        }
                                        .shadow(
                                            color: activeCards.contains(index)
                                            ? accentPurple.opacity(0.3)
                                            : .clear,
                                            radius: 10,
                                            y: 4
                                        )
                                }
                                .buttonStyle(.plain)
                                .disabled(phase == .over)
                            }
                        }
                    }

                    // GAME INSTRUCTIONS

                    VStack(spacing: 8) {

                        if phase == .idle {

                            Text("READY TO PLAY?")
                                .font(.system(
                                    size: 16,
                                    weight: .bold
                                ))
                                .foregroundColor(.black)

                            Text("Tap any card to start the game.")
                                .font(.system(size: 13))
                                .foregroundColor(.gray)

                        } else if phase == .playing {

                            Text("TAP THE GLOWING CARDS!")
                                .font(.system(
                                    size: 15,
                                    weight: .bold
                                ))
                                .tracking(1)
                                .foregroundColor(accentPurple)

                            Text("Be quick! Don't tap the wrong card.")
                                .font(.system(size: 13))
                                .foregroundColor(.gray)

                        } else {

                            Text("ROUND OVER")
                                .font(.system(
                                    size: 19,
                                    weight: .heavy
                                ))
                                .foregroundColor(accentPurple)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)

                    // GAME OVER SECTION

                    if phase == .over {

                        VStack(spacing: 15) {

                            Text("Final Score: \(score)")
                                .font(.system(
                                    size: 19,
                                    weight: .bold
                                ))
                                .foregroundColor(.black)

                            Text("Best Score: \(highScore)")
                                .font(.system(
                                    size: 15,
                                    weight: .medium
                                ))
                                .foregroundColor(.gray)

                            Button(action: resetGame) {

                                HStack(spacing: 10) {

                                    Text("PLAY AGAIN")
                                        .font(.system(
                                            size: 15,
                                            weight: .bold
                                        ))
                                        .tracking(1)

                                    Image(systemName: "arrow.right.fill")
                                        .font(.system(size: 14))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 17)
                                .background(accentPurple)
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 14)
                                )
                            }
                        }
                        .padding(.top, 5)
                    }

                    Spacer(minLength: 10)
                }
                .padding(.horizontal, 22)
                .padding(.top, 25)
                .padding(.bottom, 25)
            }
        }

        // TIMER UPDATE

        .onReceive(gameTimer) { _ in
            updateGame()
        }
        .tint(accentPurple)
    }

    // MARK: - Stat View

    private func statView(
        title: String,
        value: String,
        icon: String,
        color: Color
    ) -> some View {

        VStack(spacing: 9) {

            Image(systemName: icon)
                .font(.system(size: 17))
                .foregroundColor(color)

            Text(title)
                .font(.system(
                    size: 10,
                    weight: .semibold
                ))
                .tracking(1)
                .foregroundColor(.gray)

            Text(value)
                .font(.system(
                    size: 19,
                    weight: .bold
                ))
                .foregroundColor(.black)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 95)
        .background(Color.white)
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    Color.gray.opacity(0.15),
                    lineWidth: 1
                )
        )
    }

    // MARK: - Start Game

    private func startGame() {

        score = 0
        lives = 3
        timeRemaining = 60

        phase = .playing

        roundStart = Date()

        showNextTargets()
    }

    // MARK: - Show Random Glowing Cards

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

    // MARK: - Handle Card Tap

    private func handleCardTap(_ index: Int) {

        // First tap starts the game

        if phase == .idle {
            startGame()
            return
        }

        guard phase == .playing else {
            return
        }

        // Correct Card

        if activeCards.contains(index) {

            score += 1

            activeCards.remove(index)

            if activeCards.isEmpty {

                litDeadline = nil

                showNextTargets()
            }

        } else {

            // Wrong Card

            activeCards = []
            litDeadline = nil

            loseLife()

            showNextTargets()
        }
    }

    // MARK: - Lose Life

    private func loseLife() {

        lives -= 1

        if lives <= 0 {
            finishGame()
        }
    }

    // MARK: - Update Timer

    private func updateGame() {

        guard phase == .playing,
              let start = roundStart else {
            return
        }

        let elapsed = Int(
            Date().timeIntervalSince(start)
        )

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

    // MARK: - Finish Game

    private func finishGame() {

        phase = .over

        activeCards = []
        litDeadline = nil

        if score > highScore {
            highScore = score
        }
    }

    // MARK: - Reset Game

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

// MARK: - Game Levels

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

// MARK: - Game Phase

enum LightGamePhase {
    case idle
    case playing
    case over
}

// MARK: - Preview

#Preview {
    LightItUpView()
}
