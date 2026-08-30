import SwiftUI

/// A brief, warm welcome shown when the app launches, before landing on
/// the calendar.
struct SplashView: View {
    @State private var isActive = false
    @State private var opacity = 0.0
    
    var body: some View {
        if isActive {
            RootTabView()
                .transition(.opacity)
        } else {
            splashContent
                .transition(.opacity)
                .onAppear {
                    withAnimation(.easeIn(duration: 0.7)) {
                        opacity = 1
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        withAnimation(.easeInOut(duration: 0.5)) {
                            isActive = true
                        }
                    }
                }
        }
    }
    
    private var splashContent: some View {
        ZStack {
            Theme.heroGradient.ignoresSafeArea()
            VStack(spacing: 18) {
                Image(systemName: "heart.text.square.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.white)
                Text("Your Roster")
                    .font(.rounded(32, weight: .heavy))
                    .foregroundColor(.white)
                Text("A little something for my favorite person 🌸\nYour roster, lovingly made by your hubby ❤️")
                    .font(.rounded(15, weight: .medium))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white.opacity(0.9))
            }
            .padding(.horizontal, 32)
        }
        .opacity(opacity)
    }
}
