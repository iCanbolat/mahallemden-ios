import SwiftUI

// MARK: - OTPInputView
// Six individual digit boxes backed by a single hidden TextField.
// Requests focus automatically on appear; supports `.oneTimeCode` autofill.
struct OTPInputView: View {
    @Binding var code: String
    let digitCount: Int
    @FocusState private var isFocused: Bool

    init(code: Binding<String>, digitCount: Int = 6) {
        _code = code
        self.digitCount = digitCount
    }

    var body: some View {
        ZStack {
            // Visual digit boxes
            HStack(spacing: AppSpacing.sm) {
                ForEach(0..<digitCount, id: \.self) { index in
                    digitBox(at: index)
                }
            }

            // Hidden text field that drives input
            TextField("", text: $code)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .focused($isFocused)
                .tint(.clear)
                .frame(width: 1, height: 1)
                .opacity(0.01)
                .offset(x: -10_000)
                .accessibilityHidden(true)
                .onChange(of: code) { _, newValue in
                    let filtered = String(newValue.filter(\.isNumber).prefix(digitCount))
                    if code != filtered { code = filtered }
                }
        }
        .frame(height: 60)
        .contentShape(Rectangle())
        .onTapGesture { isFocused = true }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isFocused = true
            }
        }
    }

    private func digitBox(at index: Int) -> some View {
        let digits = Array(code)
        let hasDigit = index < digits.count
        let isCursor = isFocused && index == min(digits.count, digitCount - 1)

        return ZStack {
            RoundedRectangle(cornerRadius: AppRadius.base, style: .continuous)
                .fill(AppColors.inputBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.base, style: .continuous)
                        .stroke(
                            isCursor ? AppColors.primary : AppColors.outlineVariant,
                            lineWidth: isCursor ? 2 : 1
                        )
                )

            if hasDigit {
                Text(String(digits[index]))
                    .font(AppTypography.headlineSM)
                    .foregroundStyle(AppColors.textPrimary)
            } else if isCursor {
                Rectangle()
                    .fill(AppColors.primary.opacity(0.8))
                    .frame(width: 2, height: 24)
            }
        }
        .frame(width: 44, height: 56)
        .animation(.easeInOut(duration: 0.1), value: isCursor)
        .animation(.easeInOut(duration: 0.1), value: hasDigit)
    }
}
