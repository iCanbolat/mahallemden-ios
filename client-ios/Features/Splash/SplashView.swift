import SwiftUI

// MARK: - SplashView
// Runtime splash — shown while bootstrap async work runs (session restore,
// remote config, feature flags). Keep it under 1.2 s; never block on network here.
// Replaced by the real flow (onboarding / auth / main) once bootstrap completes.
struct SplashView: View {
    @Environment(RootCoordinator.self) private var coordinator

    @State private var logoOpacity: Double = 0
    @State private var logoScale: CGFloat  = 0.82

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()

            VStack(spacing: AppSpacing.md) {
                Image("BrandLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 160, height: 148)
                    .opacity(logoOpacity)
                    .scaleEffect(logoScale)

                Text("Mahallemden")
                    .font(AppTypography.headlineMD)
                    .foregroundStyle(AppColors.primary)
                    .opacity(logoOpacity)
            }
        }
        .task {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
                logoOpacity = 1
                logoScale   = 1
            }
            await coordinator.bootstrap()
        }
    }
}

#Preview {
    PreviewContainer {
        SplashView()
            .environment(RootCoordinator())
    }
}
