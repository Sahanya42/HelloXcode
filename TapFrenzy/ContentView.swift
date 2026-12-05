
import SwiftUI
import Combine

struct ContentView: View {

    // MARK: - Game Settings

    @State private var score = 0
    @State private var timeRemaining = 10
    @State private var phase: GamePhase = .idle

    // MARK: - High Score

    @AppStorage("tapFrenzyHighScore")
    private var highScore = 0

    // MARK: - Combo Challenge

    @State private var comboMultiplier = 1
    @State private var lastTapTime: Date?

    // MARK: - Shrinking Button Challenge

    @State private var tapsMade = 0

    private var tapButtonSize: CGFloat {
        max(120, 200 - CGFloat(tapsMade * 4))
    }

    // MARK: - Theme

    private let accentPurple = Color.purple

    private let lightPurple = Color(
        red: 0.95,
        green: 0.92,
        blue: 1.0
    )

    private let secondaryText = Color.gray

    // MARK: - Timer

    private let gameTimer = Timer.publish(
        every: 1,
        on: .main,
        in: .common
    ).autoconnect()

    // MARK: - Main View

    var body: some View {

        ZStack {

            Color.white
                .ignoresSafeArea()

            VStack(spacing: 25) {

                // HEADER

                HStack {

                    VStack(alignment: .leading, spacing: 5) {

                        Text("TAP FRENZY")
                            .font(.system(size: 26, weight: .bold))
                            .tracking(1)
                            .foregroundColor(.black)

                        Text("How fast can you tap?")
                            .font(.system(size: 13))
                            .foregroundColor(secondaryText)
                    }

                    Spacer()

                    Image(systemName: "hand.tap.fill")
                        .font(.system(size: 23))
                        .foregroundColor(accentPurple)
                }

                // SCORE SECTION

                VStack(spacing: 8) {

                    Text("YOUR SCORE")
                        .font(.system(size: 11, weight: .semibold))
                        .tracking(2)
                        .foregroundColor(secondaryText)

                    Text("\(score)")
                        .font(.system(size: 58, weight: .bold))
                        .foregroundColor(.black)
                        .contentTransition(.numericText())

                    HStack(spacing: 6) {

                        Image(systemName: "trophy.fill")
                            .font(.system(size: 12))
                            .foregroundColor(
                                Color(red: 0.90, green: 0.65, blue: 0.15)
                            )

                        Text("BEST SCORE")
                            .font(.system(size: 11, weight: .semibold))
                            .tracking(0.5)
                            .foregroundColor(secondaryText)

                        Text("\(highScore)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.black)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)

                // GAME INFORMATION

                HStack(spacing: 0) {

                    // TIME

                    VStack(spacing: 8) {

                        Image(systemName: "clock")
                            .font(.system(size: 16))
                            .foregroundColor(accentPurple)

                        Text("TIME")
                            .font(.system(size: 10, weight: .semibold))
                            .tracking(1)
                            .foregroundColor(secondaryText)

                        Text("\(timeRemaining)s")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(
                                timeRemaining <= 3 && phase == .playing
                                ? .red
                                : .black
                            )
                    }
                    .frame(maxWidth: .infinity)

                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 1, height: 55)

                    // COMBO

                    VStack(spacing: 8) {

                        Image(systemName: "bolt.fill")
                            .font(.system(size: 16))
                            .foregroundColor(accentPurple)

                        Text("COMBO")
                            .font(.system(size: 10, weight: .semibold))
                            .tracking(1)
                            .foregroundColor(secondaryText)

                        Text("x\(comboMultiplier)")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                    }
                    .frame(maxWidth: .infinity)

                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 1, height: 55)

                    // TAPS

                    VStack(spacing: 8) {

                        Image(systemName: "hand.tap")
                            .font(.system(size: 16))
                            .foregroundColor(accentPurple)

                        Text("TAPS")
                            .font(.system(size: 10, weight: .semibold))
                            .tracking(1)
                            .foregroundColor(secondaryText)

                        Text("\(tapsMade)")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.vertical, 15)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.15))
                        .frame(height: 1)
                }
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.15))
                        .frame(height: 1)
                }

                Spacer(minLength: 5)

                // GAME AREA

                if phase == .over {

                    // GAME OVER SCREEN

                    VStack(spacing: 18) {

                        Image(systemName: "flag.checkered")
                            .font(.system(size: 35))
                            .foregroundColor(accentPurple)

                        Text("TIME'S UP!")
                            .font(.system(size: 23, weight: .bold))
                            .foregroundColor(.black)

                        Text("You scored")
                            .font(.system(size: 14))
                            .foregroundColor(secondaryText)

                        Text("\(score)")
                            .font(.system(size: 65, weight: .bold))
                            .foregroundColor(accentPurple)

                        Text("Best Score: \(highScore)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(secondaryText)

                        Button(action: resetGame) {

                            HStack(spacing: 9) {

                                Text("PLAY AGAIN")
                                    .font(.system(size: 13, weight: .bold))
                                    .tracking(1)

                                Image(systemName: "arrow.right")
                                    .font(.system(size: 13, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(accentPurple)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 8)
                    }
                    .frame(maxWidth: .infinity)

                } else {

                    // TAP BUTTON

                    VStack(spacing: 20) {

                        Button(action: handleTap) {

                            Text(
                                phase == .idle
                                ? "TAP TO\nSTART"
                                : "TAP!"
                            )
                            .font(.system(size: 25, weight: .bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .frame(
                                width: tapButtonSize,
                                height: tapButtonSize
                            )
                            .background(accentPurple)
                            .clipShape(Circle())
                            .shadow(
                                color: accentPurple.opacity(0.22),
                                radius: 15,
                                y: 6
                            )
                            .contentShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .animation(
                            .spring(response: 0.3, dampingFraction: 0.65),
                            value: tapButtonSize
                        )

                        if phase == .idle {

                            Text("PRESS THE BUTTON TO BEGIN")
                                .font(.system(size: 11, weight: .semibold))
                                .tracking(1)
                                .foregroundColor(secondaryText)

                        } else {

                            Text(
                                comboMultiplier > 1
                                ? "x\(comboMultiplier) COMBO!"
                                : "KEEP TAPPING!"
                            )
                            .font(.system(size: 14, weight: .bold))
                            .tracking(1)
                            .foregroundColor(accentPurple)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }

                Spacer(minLength: 5)

                // FOOTER

                if phase != .over {

                    Text("TAP FASTER. SCORE HIGHER.")
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(1.5)
                        .foregroundColor(secondaryText)
                }
            }
            .padding(.horizontal, 25)
            .padding(.top, 25)
            .padding(.bottom, 20)
        }

        // TIMER UPDATE

        .onReceive(gameTimer) { _ in

            guard phase == .playing else {
                return
            }

            if timeRemaining > 0 {
                timeRemaining -= 1
            }

            if timeRemaining == 0 {
                endGame()
            }
        }
        .tint(accentPurple)
    }

    // MARK: - Handle Button Tap

    private func handleTap() {

        // Start game on first tap

        if phase == .idle {
            phase = .playing
        }

        guard phase == .playing else {
            return
        }

        let currentTime = Date()

        // COMBO MULTIPLIER

        if let previousTap = lastTapTime,
           currentTime.timeIntervalSince(previousTap) <= 0.3 {

            comboMultiplier = min(comboMultiplier + 1, 5)

        } else {

            comboMultiplier = 1
        }

        lastTapTime = currentTime

        // UPDATE SCORE

        score += comboMultiplier

        // SHRINK BUTTON

        tapsMade += 1
    }

    // MARK: - End Game

    private func endGame() {

        phase = .over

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

// MARK: - Game Phases

enum GamePhase {
    case idle
    case playing
    case over
}

// MARK: - Preview

#Preview {
    ContentView()
}
