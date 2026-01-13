import SwiftUI

struct EmptyLotView: View {
    let side: Side
    @State private var isShowingCreateShop = false
    
    enum Side {
        case left, right
    }
    
    var body: some View {
        ZStack {
            // Continuous Road Background
            RoadView()
            
            HStack(spacing: 0) {
                if side == .left {
                    lotContent
                        .padding(.trailing, 12)
                    Spacer()
                } else {
                    Spacer()
                    lotContent
                        .padding(.leading, 12)
                }
            }
            .padding(.horizontal, 20)
        }
        .frame(height: 160) // 空き地の高さ
        .onTapGesture {
            isShowingCreateShop = true
        }
        .sheet(isPresented: $isShowingCreateShop) {
            CreateShopView()
        }
    }
    
    private var lotContent: some View {
        VStack {
            RoundedRectangle(cornerRadius: 2)
                .stroke(style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                .foregroundColor(Color.gray.opacity(0.2))
                .frame(width: 140, height: 105)
                .overlay(
                    VStack(spacing: 4) {
                        Text("空き地")
                            .font(.system(size: 11))
                            .foregroundColor(.gray.opacity(0.5))
                        Text("ここにあなたの店を")
                            .font(.system(size: 8))
                            .foregroundColor(.gray.opacity(0.3))
                        Image(systemName: "plus")
                            .font(.system(size: 10))
                            .foregroundColor(.gray.opacity(0.3))
                            .padding(.top, 4)
                    }
                )
        }
    }
}

#Preview {
    VStack {
        EmptyLotView(side: .left)
        EmptyLotView(side: .right)
    }
}
