import SwiftUI

struct RecipeOfTheDayView: View {
    let recipe: Recipe
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Background Image
            if let url = recipe.imageURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        Rectangle().fill(Theme.muted)
                            .overlay(ProgressView())
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 280)
                            .clipped()
                    case .failure:
                        Rectangle().fill(Theme.muted)
                            .overlay(Image(systemName: "photo").foregroundColor(.secondary))
                    @unknown default:
                        Theme.muted
                    }
                }
                .frame(height: 280)
                .clipped()
            } else {
                Theme.muted
                    .frame(height: 280)
            }
            
            // Gradient overlay
            LinearGradient(
                colors: [.clear, .clear, .black.opacity(0.85)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 280)
            
            // Content
            VStack(alignment: .leading, spacing: 10) {
                // Badge
                HStack(spacing: 6) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 10))
                    Text("RECIPE OF THE DAY")
                        .font(.karla(size: 11, weight: .bold))
                        .tracking(1.5)
                }
                .foregroundColor(Theme.primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
                
                Text(recipe.title)
                    .font(.playfair(size: 28))
                    .foregroundColor(.white)
                    .lineLimit(2)
                
                HStack(spacing: 16) {
                    if let cuisine = recipe.cuisine, !cuisine.isEmpty {
                        Label(cuisine, systemImage: "globe")
                    }
                    Label("\(recipe.totalTime)m", systemImage: "clock")
                    if let cal = recipe.calories {
                        Label("\(cal) kcal", systemImage: "flame")
                    }
                }
                .font(.karla(size: 13, weight: .medium))
                .foregroundColor(.white.opacity(0.85))
            }
            .padding(20)
        }
        .frame(height: 280)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
    }
}
