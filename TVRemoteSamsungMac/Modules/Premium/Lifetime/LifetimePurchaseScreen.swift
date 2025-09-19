
import SwiftUI

// MARK: - Colors
extension Color {
    static let paywallGradientStart = Color(red: 2/255, green: 7/255, blue: 14/255)
    static let paywallGradientEnd = Color(red: 27/255, green: 49/255, blue: 142/255)
    static let paywallButtonBlue = Color(red: 68/255, green: 117/255, blue: 232/255)
    static let paywallButtonBlue2 = Color(red: 116/255, green: 192/255, blue: 247/255)
    static let paywallOfferBanner = Color(red: 88/255, green: 86/255, blue: 214/255)
    static let paywallBorder = Color(red: 90/255, green: 115/255, blue: 255/255)
}

// MARK: - Feature Model
struct Feature: Identifiable {
    let id = UUID()
    let icon: String
    let text: String
}

// MARK: - Main Paywall
struct PaywallView: View {
    
    private let features: [Feature] = [
        .init(icon: "📺", text: "Multiple TV Support"),
        .init(icon: "🖱️", text: "Responsive Touchpad"),
        .init(icon: "⌨️", text: "Keyboard Support"),
        .init(icon: "📱", text: "Launch TV Apps from iPhone"),
        .init(icon: "✏️", text: "Full Access To All Remote Features"),
        .init(icon: "🚫", text: "Ads Free User Experience")
    ]
    
    var onDismiss: () -> Void = {}
    var onPurchase: () -> Void = {}
    var onRestore: () -> Void = {}
    var onTerms: () -> Void = {}
    var onPrivacy: () -> Void = {}
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.paywallGradientStart, .paywallGradientEnd,.paywallGradientStart],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack {
                header
                ScrollView {
                    featuresList
                    Spacer(minLength: 30)
                }
                purchaseSection
            }
            .foregroundColor(.white)
        }
    }
    
    // MARK: Header
    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .padding(12)
                }
                Spacer()
            }
            
            Text("Premium")
                .font(.system(size: 30, weight: .light))
                .foregroundColor(.white.opacity(0.7))
                .padding(.horizontal, 30)
            
            Text("SAMSUNG TV Remote")
                .font(.system(size: 32, weight: .bold))
                .padding(.horizontal, 30)
        }
        
    }
    
    // MARK: Features
    private var featuresList: some View {
        VStack(alignment: .leading, spacing: 22) {
            ForEach(features) { feature in
                HStack(spacing: 12) {
                    Text(feature.icon)
                        .font(.system(size: 30))
                        .frame(width: 28)
                    Text(feature.text)
                        .font(.system(size: 20, weight: .medium))
                }
            }
        }
        .padding(.top, 0)
        .padding(.horizontal, 30)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: Purchase Section
    private var purchaseSection: some View {
        VStack(spacing: 15) {
            LifetimeAccessView()
            
            Button(action: onPurchase) {
                Text("Continue With Lifetime Offer")
                    .font(.system(size: 17, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(LinearGradient(colors: [.paywallButtonBlue2,.paywallButtonBlue], startPoint: .leading, endPoint: .trailing))
                    .foregroundColor(.white)
                    .cornerRadius(16)
            }
            
            BottomLinksView(onRestore: onRestore, onTerms: onTerms, onPrivacy: onPrivacy)
        }
        .padding(.horizontal)
        .padding(.bottom, 10)
    }
}

// MARK: - Lifetime Box
private struct LifetimeAccessView: View {
    var body: some View {
        ZStack(alignment: .topTrailing) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Lifetime Access")
                        .font(.system(size: 20, weight: .semibold))
                    Text("Unlimited Time")
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("$39.99")
                        .font(.system(size: 20, weight: .bold))
                    Text("One Time Payment")
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                }
            }
            .padding()
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.08))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white, lineWidth: 2)
            )
            .cornerRadius(16)
            
            Text("50% Off")
                .font(.system(size: 16, weight: .bold))
                .padding(.horizontal, 20)
                .padding(.vertical, 4)
                .background(Color.paywallOfferBanner)
                .clipShape(Capsule())
                .offset(x: -12, y: -12)
        }
    }
}

// MARK: - Bottom Links
private struct BottomLinksView: View {
    var onRestore: () -> Void
    var onTerms: () -> Void
    var onPrivacy: () -> Void
    
    var body: some View {
        HStack {
            Button("Restore Purchases", action: onRestore)
            Spacer()
            Button("Terms", action: onTerms)
            Spacer()
            Button("Privacy", action: onPrivacy)
        }
        .padding(.vertical, 8)
        .padding(.horizontal,30)
        .font(.system(size: 12))
        .foregroundColor(.white.opacity(0.7))
    }
}

// MARK: Preview
#Preview {
    PaywallView(
        onDismiss: { print("Dismiss") },
        onPurchase: { print("Purchase") }
    )
}
