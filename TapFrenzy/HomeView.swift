
import SwiftUI

struct HomeView: View {

    var body: some View {

        NavigationStack {

            ZStack {

                Color.white
                    .ignoresSafeArea()

                ScrollView {

                    VStack(spacing: 28) {

                        // Header

                        HStack {

                            VStack(alignment: .leading, spacing: 6) {

                                Text("WELCOME TO")
                                    .font(.caption.bold())
                                    .tracking(3)
                                    .foregroundColor(.purple)

                                Text("GAME ZONE")
                                    .font(.system(size: 34, weight: .heavy))
                                    .foregroundColor(Color(red: 0.15, green: 0.13, blue: 0.23))

                                Text("Play. Challenge. Beat your best!")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }

                            Spacer()

                            Image(systemName: "gamecontroller.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.purple)
                                .padding(18)
                                .background(Color.purple.opacity(0.1))
                                .clipShape(Circle())
                        }
                        .padding(.top, 25)
                        
                        /// Featured Banner
                        
                        ZStack {
                            RoundedRectangle(cornerRadius: 25)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color.purple,
                                            Color(red: 0.65, green: 0.42, blue: 0.95)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )

                            HStack {
                                // Left side - Text
                                VStack(alignment: .leading, spacing: 12) {

                                    Text("READY TO PLAY?")
                                        .font(.caption.bold())
                                        .tracking(2)
                                        .foregroundColor(.white.opacity(0.8))

                                    Text("Your next\nchallenge awaits!")
                                        .font(.system(size: 27, weight: .heavy))
                                        .foregroundColor(.white)

                                    Text("Choose your favourite game and have fun.")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.85))
                                }

                                Spacer(minLength: 5)

                                // Right side - Gold Trophy
                                Image(systemName: "trophy.fill")
                                    .font(.system(size: 38))
                                    .foregroundColor(Color(red: 1.0, green: 0.82, blue: 0.35))
                            }
                            .padding(25)
                        }
                        .frame(height: 190)

                        // Game section

                        VStack(alignment: .leading, spacing: 16) {

                            Text("CHOOSE YOUR GAME")
                                .font(.headline.bold())
                                .foregroundColor(.primary)

                            // Tap Frenzy

                            NavigationLink(destination: ContentView()) {

                                gameCard(
                                    title: "TAP FRENZY",
                                    description: "How fast can you tap?",
                                    icon: "hand.tap.fill",
                                    color: .pink,
                                    background: Color.purple.opacity(0.09)
                                )
                            }
                            .buttonStyle(.plain)

                            // Light It Up

                            NavigationLink(destination: LightItUpView()) {

                                gameCard(
                                    title: "LIGHT IT UP",
                                    description: "Test your speed and reflexes!",
                                    icon: "bolt.fill",
                                    color: .yellow,
                                    background: Color.pink.opacity(0.09)
                                )
                            }
                            .buttonStyle(.plain)
                        }

                        // Footer

                        HStack {

                            Image(systemName: "star.fill")
                                .foregroundColor(.orange)

                            Text("Challenge yourself and beat your high score!")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .padding(.vertical, 15)

                    }
                    .padding(22)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .tint(.purple)
    }

    // Reusable Game Card

    private func gameCard(
        title: String,
        description: String,
        icon: String,
        color: Color,
        background: Color
    ) -> some View {

        HStack(spacing: 18) {

            Image(systemName: icon)
                .font(.system(size: 30, weight: .bold))
                .foregroundColor(color)
                .frame(width: 65, height: 65)
                .background(background)
                .clipShape(RoundedRectangle(cornerRadius: 18))

            VStack(alignment: .leading, spacing: 7) {

                Text(title)
                    .font(.headline.bold())
                    .foregroundColor(.primary)

                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "arrow.right")
                .font(.system(size: 35, weight: .semibold))
                .foregroundColor(.gray)
        }
        .padding(18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.gray.opacity(0.15), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
    }
}

#Preview {
    HomeView()
}
