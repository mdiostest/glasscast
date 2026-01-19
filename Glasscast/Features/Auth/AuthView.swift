
import SwiftUI

struct AuthView: View {
    let onAuthenticated: () -> Void

    @StateObject private var viewModel = AuthViewModel()
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        ZStack {
            GlasscastBackground()

            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 8) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(Color.white.opacity(0.08))
                                .frame(width: 70, height: 70)
                            Image(systemName: "cloud.fill")
                                .font(.title)
                                .foregroundColor(.white)
                        }

                        Text("Glasscast")
                            .font(.largeTitle.weight(.semibold))
                            .foregroundColor(.white)

                        Text("ATMOSPHERIC PRECISION")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .padding(.top, 12)

                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Welcome Back")
                                .font(.title2.weight(.semibold))
                            Text("Sign in to your weather profile")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.6))
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("EMAIL ADDRESS")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.white.opacity(0.6))
                            fieldRow(
                                icon: "envelope.fill",
                                placeholder: "name@example.com",
                                text: $email,
                                isSecure: false
                            )
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("PASSWORD")
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(.white.opacity(0.6))
                                Spacer()
                                Button("Forgot?") {}
                                    .font(.caption)
                                    .foregroundColor(.blue)
                            }

                            fieldRow(
                                icon: "lock.fill",
                                placeholder: "••••••••",
                                text: $password,
                                isSecure: true,
                                trailingIcon: "eye"
                            )
                        }

                        if let errorMessage = viewModel.errorMessage {
                            Text(errorMessage)
                                .font(.footnote)
                                .foregroundColor(.red)
                        }

                        Button(action: {
                            Task {
                                await viewModel.signIn(email: email, password: password)
                                if viewModel.errorMessage == nil {
                                    onAuthenticated()
                                }
                            }
                        }) {
                            HStack(spacing: 8) {
                                if viewModel.isLoading {
                                    ProgressView()
                                        .tint(.white)
                                }
                                Text("Sign In")
                                    .font(.headline)
                                Image(systemName: "arrow.right")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                LinearGradient(
                                    colors: [Color.blue.opacity(0.9), Color.blue.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(Capsule())
                        }
                        .disabled(viewModel.isLoading)

                        HStack(spacing: 12) {
                            Rectangle()
                                .fill(Color.white.opacity(0.2))
                                .frame(height: 1)
                            Text("OR CONTINUE WITH")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.5))
                            Rectangle()
                                .fill(Color.white.opacity(0.2))
                                .frame(height: 1)
                        }

                        HStack(spacing: 16) {
                            socialButton(systemName: "apple.logo")
                            socialButton(systemName: "g.circle")
                        }

                        HStack(spacing: 6) {
                            Text("New to Glasscast?")
                                .foregroundColor(.white.opacity(0.6))
                            Button("Create an account") {
                                Task {
                                    await viewModel.signUp(email: email, password: password)
                                    if viewModel.errorMessage == nil {
                                        onAuthenticated()
                                    }
                                }
                            }
                            .foregroundColor(.white)
                        }
                        .font(.footnote)
                        .padding(.top, 6)
                    }
                    .padding(20)
                    .glassEffect(cornerRadius: 26)
                    .foregroundColor(.white)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
    }

    private func fieldRow(
        icon: String,
        placeholder: String,
        text: Binding<String>,
        isSecure: Bool,
        trailingIcon: String? = nil
    ) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(.blue.opacity(0.6))

            if isSecure {
                SecureField(placeholder, text: text)
                    .textContentType(.password)
                    .foregroundColor(.black)
            } else {
                TextField(placeholder, text: text)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
                    .foregroundColor(.black)
            }

            if let trailingIcon {
                Image(systemName: trailingIcon)
                    .foregroundColor(.blue.opacity(0.6))
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .background(Color.white.opacity(0.95))
        .clipShape(Capsule())
    }

    private func socialButton(systemName: String) -> some View {
        Button(action: {}) {
            Image(systemName: systemName)
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.white.opacity(0.08))
                .clipShape(Capsule())
        }
    }
}
