import SwiftUI

// MARK: - Skeleton shimmer modifier
private struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = -1

    func body(content: Content) -> some View {
        content.overlay(
            LinearGradient(
                stops: [
                    .init(color: AppColors.skeletonBase,              location: 0.0),
                    .init(color: AppColors.skeletonShimmer.opacity(0.9), location: 0.4),
                    .init(color: AppColors.skeletonBase,              location: 0.8)
                ],
                startPoint: UnitPoint(x: phase, y: 0),
                endPoint: UnitPoint(x: phase + 1, y: 0)
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
        .onAppear {
            withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                phase = 1
            }
        }
    }
}

extension View {
    /// Overlays a horizontal shimmer gradient — use on skeleton placeholder shapes.
    func skeletonShimmer() -> some View {
        modifier(ShimmerModifier())
    }
}

// MARK: - Primitive skeleton shapes
struct SkeletonLine: View {
    var width: CGFloat? = nil
    var height: CGFloat = 14

    var body: some View {
        RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
            .fill(AppColors.skeletonBase)
            .frame(width: width, height: height)
            .frame(maxWidth: width == nil ? .infinity : width)
            .skeletonShimmer()
    }
}

struct SkeletonRect: View {
    var height: CGFloat
    var cornerRadius: CGFloat = AppRadius.lg

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(AppColors.skeletonBase)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .skeletonShimmer()
    }
}

// MARK: - Home feed skeleton (composite)
// Matches the layout of HomeView so the transition from skeleton → content
// feels seamless. Adjust sections when HomeView layout is finalized.
struct LoadingSkeletonView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            // Banner placeholder
            SkeletonRect(height: 176, cornerRadius: AppRadius.lg)

            // Section header
            HStack {
                SkeletonLine(width: 130, height: 20)
                Spacer()
                SkeletonLine(width: 64, height: 14)
            }

            // Horizontal card row
            HStack(spacing: AppSpacing.sm) {
                ForEach(0..<3, id: \.self) { _ in
                    VStack(alignment: .leading, spacing: AppSpacing.sm) {
                        SkeletonRect(height: 96, cornerRadius: AppRadius.lg)
                        SkeletonLine(height: 14)
                        SkeletonLine(width: 72, height: 12)
                    }
                }
            }

            // Restaurant list rows
            ForEach(0..<4, id: \.self) { _ in
                HStack(spacing: AppSpacing.md) {
                    SkeletonRect(height: 72, cornerRadius: AppRadius.lg)
                        .frame(width: 72)
                    VStack(alignment: .leading, spacing: AppSpacing.sm) {
                        SkeletonLine(height: 16)
                        SkeletonLine(width: 130, height: 12)
                        SkeletonLine(width: 88, height: 12)
                    }
                }
            }
        }
        .padding(AppSpacing.screenPad)
    }
}

#Preview {
    ScrollView {
        LoadingSkeletonView()
    }
    .background(AppColors.background)
}
