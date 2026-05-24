import SwiftUI

struct RecipeHeroCard: View {
    let recipe: Recipe
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Background Image
            if let url = recipe.imageURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        Rectangle().fill(Theme.muted).overlay(ProgressView())
                    case .success(let image):
                        image.resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(minWidth: 0, maxWidth: .infinity)
                            .frame(height: 220)
                            .clipped()
                    case .failure:
                        Rectangle().fill(Theme.muted)
                            .overlay(Image(systemName: "photo").foregroundColor(.secondary))
                    @unknown default:
                        Theme.muted
                    }
                }
                .frame(minWidth: 0, maxWidth: .infinity)
                .frame(height: 220)
                .clipped()
            } else {
                Theme.muted
                    .frame(minWidth: 0, maxWidth: .infinity)
                    .frame(height: 220)
                    .overlay(Image(systemName: "fork.knife").foregroundColor(.secondary))
            }
            
            // Gradient
            LinearGradient(
                colors: [.clear, .black.opacity(0.85)],
                startPoint: .center,
                endPoint: .bottom
            )
            .frame(minWidth: 0, maxWidth: .infinity)
            .frame(height: 220)
            
            // Top-left source badge
            VStack(alignment: .leading) {
                if let api = recipe.displaySourceName {
                    Text(api.uppercased())
                        .font(.karla(size: 8, weight: .bold))
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.black.opacity(0.4))
                        .clipShape(Capsule())
                }
                Spacer()
            }
            .padding(12)
            .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
            
            // Top-right badges
            VStack(alignment: .trailing, spacing: 6) {
                Text(recipe.sourceTrust.badgeText)
                    .font(.karla(size: 9, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.black.opacity(0.35))
                    .clipShape(Capsule())

                // Confidence badge
                if recipe.confidence >= 70 {
                    HStack(spacing: 3) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 9))
                        Text("Verified")
                            .font(.karla(size: 9, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Theme.accent.opacity(0.9))
                    .clipShape(Capsule())
                }
                
                // Difficulty dot
                HStack(spacing: 3) {
                    Circle()
                        .fill(Color(hex: recipe.difficulty.color))
                        .frame(width: 6, height: 6)
                    Text(recipe.difficulty.rawValue)
                        .font(.karla(size: 9, weight: .bold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
                
                Spacer()
            }
            .padding(12)
            .frame(minWidth: 0, maxWidth: .infinity, alignment: .trailing)
            
            // Bottom content
            VStack(alignment: .leading, spacing: 6) {
                // Cuisine + Category
                HStack(spacing: 6) {
                    // Cuisine emoji
                    if let cuisineStr = recipe.cuisine,
                       let cuisine = Cuisine.from(area: cuisineStr) {
                        Text(cuisine.emoji)
                            .font(.system(size: 12))
                    }
                    
                    Text(recipe.category.rawValue.uppercased())
                        .font(.karla(size: 9, weight: .bold))
                        .foregroundColor(Theme.primary)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
                
                // Title
                Text(recipe.title)
                    .font(.playfair(size: 18))
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                // Metadata
                HStack(spacing: 10) {
                    Label("\(recipe.totalTime)m", systemImage: "timer")
                        .font(.karla(size: 11))
                    
                    if let calories = recipe.calories {
                        Label("\(calories)", systemImage: "flame")
                            .font(.karla(size: 11))
                    }
                }
                .foregroundColor(.white.opacity(0.8))

                if let reason = recipe.searchReasonText {
                    Text(reason)
                        .font(.karla(size: 10, weight: .medium))
                        .foregroundColor(.white.opacity(0.78))
                        .lineLimit(1)
                }
            }
            .padding(14)
            .frame(minWidth: 0, maxWidth: .infinity, alignment: .bottomLeading)
        }
        .frame(minWidth: 0, maxWidth: .infinity)
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 6)
    }
}
