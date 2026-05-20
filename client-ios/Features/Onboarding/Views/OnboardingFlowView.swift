import SwiftUI

// MARK: - OnboardingFlowView
// Three-page paged onboarding with animated progress dots and skip/next/start actions.
// On the last page "Başla" opens AuthMethodSheet where the user picks a sign-in method.
struct OnboardingFlowView: View {
    @Environment(RootCoordinator.self) private var coordinator
    @State private var currentPage = 0
    @State private var showAuthSheet = false

    private let pages = OnboardingPage.all

    var body: some View {
        ZStack(alignment: .bottom) {

            // Swipeable page content
            TabView(selection: $currentPage) {
                ForEach(pages.indices, id: \.self) { index in
                    OnboardingPageView(page: pages[index])
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea(edges: .top)
            .animation(.easeInOut, value: currentPage)

            // Bottom controls
            VStack(spacing: AppSpacing.lg) {

                // Progress dots
                HStack(spacing: 8) {
                    ForEach(pages.indices, id: \.self) { index in
                        Capsule()
                            .fill(index == currentPage ? AppColors.primary : AppColors.outlineVariant)
                            .frame(width: index == currentPage ? 24 : 8, height: 8)
                            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: currentPage)
                    }
                }

                // Action buttons
                VStack(spacing: AppSpacing.md) {
                    PrimaryButton(currentPage < pages.count - 1 ? "Devam" : "Başla") {
                        if currentPage < pages.count - 1 {
                            withAnimation { currentPage += 1 }
                        } else {
                            showAuthSheet = true
                        }
                    }

                    if currentPage < pages.count - 1 {
                        Button("Atla") {
                            showAuthSheet = true
                        }
                        .font(AppTypography.bodyMD)
                        .foregroundStyle(AppColors.textSecondary)
                    } else {
                        Color.clear.frame(height: 20)
                    }
                }
                .padding(.horizontal, AppSpacing.screenPad)
            }
            .padding(.bottom, AppSpacing.xl)
        }
        .background(AppColors.background.ignoresSafeArea())
        .sheet(isPresented: $showAuthSheet) {
            AuthMethodSheet {
                // Phone selected — transition to phone auth flow
                coordinator.completeOnboarding()
            }
        }
    }
}

// MARK: - Page model

private struct OnboardingPage {
    let systemImage: String
    let title: String
    let subtitle: String
    let tint: Color

    static let all: [OnboardingPage] = [
        OnboardingPage(
            systemImage: "storefront.fill",
            title: "Yerel Esnafı Destekle",
            subtitle: "Sipariş verdikçe mahalledeki işletmelere destek olursun.",
            tint: AppColors.primary
        ),
        OnboardingPage(
            systemImage: "bicycle",
            title: "Kapına Kadar Teslimat",
            subtitle: "Siparişin 30 dakika içinde taze ve sıcak kapına ulaşır.",
            tint: AppColors.secondary
        ),
        OnboardingPage(
            systemImage: "tag.fill",
            title: "Özel Kampanyalar",
            subtitle: "Sadece Mahallemden kullanıcılarına özel indirimler ve tekrar sipariş bonusları.",
            tint: AppColors.primary
        )
    ]
}

// MARK: - Single page view

private struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: AppSpacing.xl) {
            Spacer()

            ZStack {
                Circle()
                    .fill(page.tint.opacity(0.1))
                    .frame(width: 180, height: 180)

                Image(systemName: page.systemImage)
                    .font(.system(size: 80, weight: .light))
                    .foregroundStyle(page.tint)
            }

            VStack(spacing: AppSpacing.md) {
                Text(page.title)
                    .font(AppTypography.headlineMD)
                    .foregroundStyle(AppColors.textPrimary)
                    .multilineTextAlignment(.center)

                Text(page.subtitle)
                    .font(AppTypography.bodyMD)
                    .foregroundStyle(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppSpacing.xl)
            }

            Spacer()
            // Reserve space for controls overlay
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    PreviewContainer {
        OnboardingFlowView()
            .environment(RootCoordinator())
    }
}

