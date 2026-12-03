
import SwiftUI

struct HomeView: View {

    var body: some View {

        NavigationStack {

            ZStack {

                Color(red: 0.07, green: 0.07, blue: 0.16)
                    .ignoresSafeArea()

                VStack(spacing: 30) {

                    Spacer()

                    Text("GAME ZONE")
                        .font(.system(size: 36, weight: .heavy))
                        .foregroundColor(.white)

                    Text("Choose Your Game")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.7))

                    Spacer()

                    // Tap Frenzy Button

                    NavigationLink(destination: ContentView()) {

                        HStack {
                            Image(systemName: "hand.tap.fill")

                            Text("TAP FRENZY")
                        }
                        .font(.title2.bold())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.purple)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    }

                    // Light It Up Button

                    NavigationLink(destination: LightItUpView()) {

                        HStack {
                            Image(systemName: "square.grid.3x3.fill")

                            Text("LIGHT IT UP")
                        }
                        .font(.title2.bold())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.pink)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    }

                    Spacer()

                    Text("Choose a mode and start playing!")
                        .font(.footnote)
                        .foregroundColor(.white.opacity(0.5))
                }
                .padding(25)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

#Preview {
    HomeView()
}
