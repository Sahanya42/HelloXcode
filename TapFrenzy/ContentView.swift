
import SwiftUI
import Combine

struct ContentView: View {

    // Game Settings

    @State private var score = 0
    @State private var timeRemaining = 10
    @State private var phase: GamePhase = .idle

    // High Score

    @AppStorage("tapFrenzyHighScore")
    private var highScore = 0

    // Challenge 1: Combo

    @State private var comboMultiplier = 1
    @State private var lastTapTime: Date? = nil

    // Challenge 2: Shrinking Button

    @State private var tapsMade = 0

    // Button size decreases after each tap
    private var tapButtonSize: CGFloat {
        max(120, 200 - CGFloat(tapsMade * 4))
    }

    // Timer runs every second
    private let gameTimer = Timer.publish(
        every: 1,
        on: .main,
        in: .common
    ).autoconnect()

    var body: some View {

        ZStack {
            // Background
            Color(red: 0.07, green: 0.07, blue: 0.16)
                .ignoresSafeArea()

            VStack(spacing: 25) {

                // Game Title
                Text("TAP FRENZY")
                    .font(.system(size: 32, weight: .heavy))
                    .foregroundColor(.white)

                if phase == .over {

                    // GAME OVER SCREEN

                    Spacer()

                    Text("TIME'S UP!")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.pink)

                    Text("Your Score")
                        .foregroundColor(.white.opacity(0.7))

                    Text("\(score)")
                        .font(.system(size: 75, weight: .heavy))
                        .foregroundColor(.white)

                    Text("Best: \(highScore)")
                        .font(.title2)
                        .foregroundColor(.yellow)

                    Button(action: resetGame) {
                        Text("PLAY AGAIN")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(width: 200)
                            .background(Color.purple)
                            .clipShape(Capsule())
                    }

                    Spacer()

                } else {

                    // SCORE DISPLAY

                    Text("SCORE")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.7))

                    Text("\(score)")
                        .font(.system(size: 80, weight: .heavy))
                        .foregroundColor(.white)

                    // COMBO MULTIPLIER

                    if comboMultiplier > 1 {
                        Text("x\(comboMultiplier) COMBO!")
                            .font(.title2.bold())
                            .foregroundColor(.yellow)
                    }

                    // TIMER DISPLAY

                    Text("TIME: \(timeRemaining)s")
                        .font(.system(size: 25, weight: .bold))
                        .foregroundColor(
                            timeRemaining <= 3 ? .red : .green
                        )

                    Spacer()

                    // MAIN TAP BUTTON

                    Button(action: handleTap) {

                        Text(phase == .idle ? "TAP TO\nSTART" : "TAP!")

                            .font(.system(size: 28, weight: .heavy))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .frame(
                                width: tapButtonSize,
                                height: tapButtonSize
                            )
                            .background(
                                LinearGradient(
                                    colors: [.purple, .pink],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(Circle())
                            .shadow(
                                color: .pink.opacity(0.5),
                                radius: 20
                            )
                    }
                    .buttonStyle(.plain)
                    .animation(.spring(), value: tapButtonSize)

                    Spacer()

                    // HIGH SCORE

                    Text("BEST SCORE: \(highScore)")
                        .font(.headline)
                        .foregroundColor(.yellow)
                }
            }
            .padding()
        }

        // COUNTDOWN TIMER
        .onReceive(gameTimer) { _ in

            if phase == .playing {

                if timeRemaining > 0 {
                    timeRemaining -= 1
                }

                if timeRemaining == 0 {
                    endGame()
                }
            }
        }
    }

    // Handle Button Tap

    private func handleTap() {

        // Start the game on the first tap
        if phase == .idle {
            phase = .playing
        }

        guard phase == .playing else {
            return
        }

        let currentTime = Date()

        // Challenge 1: Fast tapping combo

        if let previousTap = lastTapTime,
           currentTime.timeIntervalSince(previousTap) <= 0.3 {

            comboMultiplier = min(comboMultiplier + 1, 5)

        } else {

            comboMultiplier = 1
        }

        lastTapTime = currentTime

        // Add score
        score += comboMultiplier

        // Challenge 2: Shrink the button
        tapsMade += 1
    }

    // End Game

    private func endGame() {

        phase = .over

        // Save new high score
        if score > highScore {
            highScore = score
        }
    }

    // MARK: - Reset Game

    private func resetGame() {

        score = 0
        timeRemaining = 10
        comboMultiplier = 1
        lastTapTime = nil
        tapsMade = 0

        phase = .idle
    }
}

// Same Phases

enum GamePhase {
    case idle
    case playing
    case over
}

#Preview {
    ContentView()
}

