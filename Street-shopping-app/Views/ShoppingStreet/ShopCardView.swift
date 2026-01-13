import SwiftUI

struct ShopCardView: View {
    let shop: Shop
    let side: Side
    @State private var isExpanded = false
    
    enum Side {
        case left, right
    }
    
    var body: some View {
        ZStack {
            // Continuous Road Background with random details
            RoadView()
            
            // Queue (People standing in line) - adds "life" to the street
            if !isExpanded {
                QueueView(score: shop.activityScore, side: side)
            }
            
            // Main Content Area
            HStack(spacing: 0) {
                if side == .left {
                    shopLayout
                    Spacer()
                } else {
                    Spacer()
                    shopLayout
                }
            }
            .padding(.horizontal, 16)
        }
        .frame(height: isExpanded ? 240 : 180)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                isExpanded.toggle()
            }
        }
    }
    
    private var shopLayout: some View {
        ZStack(alignment: side == .left ? .trailing : .leading) {
            if isExpanded {
                // Expanded State: Full width product scroll
                expandedProductGallery
                    .transition(.asymmetric(
                        insertion: .move(edge: side == .left ? .leading : .trailing).combined(with: .opacity),
                        removal: .opacity
                    ))
            } else {
                // Normal State: Cozy shop front (Building Facade)
                shopFront
                    .rotationEffect(.degrees(side == .left ? -0.5 : 0.5)) // 微妙なゆらぎ
                    .transition(.opacity)
            }
        }
    }
    
    private var shopFront: some View {
        VStack(alignment: side == .left ? .trailing : .leading, spacing: 0) {
            // Building Facade (Roof & Window)
            ShopFacadeView(shop: shop, side: side)
            
            // Shop Details below the window
            VStack(alignment: side == .left ? .trailing : .leading, spacing: 2) {
                Text(shop.title)
                    .font(.system(size: 11, weight: .bold))
                    .tracking(0.5)
                    .lineLimit(1)
                
                if let theme = shop.theme {
                    Text(theme)
                        .font(.system(size: 7))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
            .padding(.top, 8)
            .padding(.horizontal, 4)
        }
        .frame(width: 150)
    }
    
    private var expandedProductGallery: some View {
        HStack(spacing: 0) {
            // 店の看板（縮小版）
            VStack(alignment: .center, spacing: 4) {
                Text(shop.title)
                    .font(.system(size: 10, weight: .bold))
                    .fixedSize()
                Rectangle()
                    .fill(Color.primary.opacity(0.1))
                    .frame(height: 1)
            }
            .frame(width: 40)
            .padding(.horizontal, 8)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 15) {
                    ForEach(0..<4) { i in
                        productPreviewItem(index: i)
                    }
                    
                    // スワイプで入店を促すエリア
                    enterShopSwipeAction
                }
                .padding(.vertical, 20)
            }
        }
        .frame(width: UIScreen.main.bounds.width - 32)
        .background(Color.white.opacity(0.95))
        .clipShape(RoundedRectangle(cornerRadius: 2))
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
    
    private func productPreviewItem(index: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            AsyncImage(url: URL(string: "https://picsum.photos/300/300?random=\(shop.id.uuidString.prefix(4))\(index)")) { image in
                image.resizable().aspectRatio(1, contentMode: .fill)
            } placeholder: {
                Color.gray.opacity(0.05)
            }
            .frame(width: 140, height: 140)
            .clipShape(RoundedRectangle(cornerRadius: 1))
            
            HStack {
                Text("¥3,200")
                    .font(.system(size: 9, weight: .light))
                Spacer()
                Image(systemName: "plus")
                    .font(.system(size: 8))
                    .foregroundColor(.gray)
            }
        }
    }
    
    private var enterShopSwipeAction: some View {
        NavigationLink(destination: ShopDetailView(viewModel: ShopDetailViewModel(shop: shop))) {
            VStack(spacing: 12) {
                // スワイプを促す円形のインジケーター
                ZStack {
                    Circle()
                        .stroke(Color.primary.opacity(0.1), lineWidth: 1)
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: "arrow.right")
                        .font(.system(size: 18, weight: .light))
                        .foregroundColor(.primary.opacity(0.6))
                }
                
                VStack(spacing: 4) {
                    Text("入店する")
                        .font(.system(size: 11, weight: .bold))
                    Text("SWIPE TO ENTER")
                        .font(.system(size: 7))
                        .foregroundColor(.gray)
                }
            }
            .frame(width: 160, height: 140)
            .background(Color.stoneBackground.opacity(0.5))
            .clipShape(RoundedRectangle(cornerRadius: 1))
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// ... 以降の struct ShopFacadeView, AwningView, QueueView 等は以前の通り
struct ShopFacadeView: View {
    let shop: Shop
    let side: ShopCardView.Side
    
    var body: some View {
        VStack(spacing: 0) {
            AwningView()
                .zIndex(1)
            
            ZStack(alignment: .bottom) {
                AsyncImage(url: URL(string: "https://picsum.photos/400/300?random=\(shop.id.uuidString.prefix(8))")) { image in
                    image.resizable().aspectRatio(4/3, contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.1)
                }
                .frame(width: 130, height: 90)
                .clipped()
                .overlay(
                    RoundedRectangle(cornerRadius: 1)
                        .stroke(Color.black.opacity(0.15), lineWidth: 1.5)
                )
                
                LinearGradient(gradient: Gradient(colors: [.clear, .black.opacity(0.1)]), startPoint: .top, endPoint: .bottom)
            }
            .background(Color.white)
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
            .offset(y: -2)
        }
    }
}

struct AwningView: View {
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<5) { i in
                Rectangle()
                    .fill(i % 2 == 0 ? Color.gray.opacity(0.4) : Color.gray.opacity(0.2))
                    .frame(width: 28, height: 12)
            }
        }
        .clipShape(AwningShape())
        .frame(width: 140, height: 12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

struct AwningShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        let segmentWidth = rect.width / 5
        for i in (0..<5).reversed() {
            let x = CGFloat(i) * segmentWidth
            path.addQuadCurve(to: CGPoint(x: x, y: rect.maxY),
                              control: CGPoint(x: x + segmentWidth/2, y: rect.maxY + 4))
        }
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        return path
    }
}

struct QueueView: View {
    let score: Int
    let side: ShopCardView.Side
    
    var body: some View {
        let count = min(score / 20, 8)
        HStack(spacing: 4) {
            if side == .right { Spacer().frame(width: 100) }
            ForEach(0..<count, id: \.self) { i in
                Image(systemName: "person.fill")
                    .font(.system(size: 8))
                    .foregroundColor(.gray.opacity(0.2))
                    .offset(y: CGFloat.random(in: -2...2))
            }
            if side == .left { Spacer().frame(width: 100) }
        }
        .offset(x: side == .left ? -60 : 60, y: 40)
    }
}

struct RoadView: View {
    var body: some View {
        ZStack {
            Rectangle()
                .fill(Color.stoneBackground)
                .frame(width: 80)
            Rectangle()
                .stroke(style: StrokeStyle(lineWidth: 1, dash: [10, 15]))
                .foregroundColor(Color.gray.opacity(0.15))
                .frame(width: 1)
            RoadDetails()
        }
        .frame(maxHeight: .infinity)
    }
}

struct RoadDetails: View {
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                if Bool.random() {
                    Circle()
                        .stroke(Color.gray.opacity(0.1), lineWidth: 1)
                        .frame(width: 12, height: 12)
                        .position(x: geometry.size.width / 2 + 10, y: 40)
                }
                ForEach(0..<3) { _ in
                    Circle()
                        .fill(Color.gray.opacity(0.1))
                        .frame(width: 2, height: 2)
                        .position(
                            x: geometry.size.width / 2 + CGFloat.random(in: -30...30),
                            y: CGFloat.random(in: 0...geometry.size.height)
                        )
                }
            }
        }
    }
}

extension Color {
    static let stoneBackground = Color(white: 0.98)
}

#Preview {
    VStack {
        ShopCardView(shop: .mock, side: .left)
        ShopCardView(shop: .mock, side: .right)
    }
}
