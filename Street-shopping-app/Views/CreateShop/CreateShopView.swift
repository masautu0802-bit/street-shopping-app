import SwiftUI

struct CreateShopView: View {
    @StateObject private var viewModel = CreateShopViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack(alignment: .top) {
            Color.stoneBackground.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // スペーサー（秘書のアドバイスエリア用）
                    Color.clear.frame(height: 120)
                    
                    // 各ステップの表示
                    StepCard(
                        title: "店名",
                        placeholder: "例：銀河文房具店",
                        text: $viewModel.shopName,
                        step: .shopName,
                        currentStep: viewModel.currentStep,
                        isCompleted: viewModel.completedSteps.contains(.shopName),
                        onCommit: viewModel.nextStep
                    )
                    
                    if viewModel.currentStep.rawValue >= CreateShopStep.theme.rawValue {
                        StepCard(
                            title: "テーマ",
                            placeholder: "例：星屑のようなペンとノート",
                            text: $viewModel.shopTheme,
                            step: .theme,
                            currentStep: viewModel.currentStep,
                            isCompleted: viewModel.completedSteps.contains(.theme),
                            onCommit: viewModel.nextStep
                        )
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    
                    if viewModel.currentStep.rawValue >= CreateShopStep.product.rawValue {
                        StepCard(
                            title: "最初の商品",
                            placeholder: "例：月光のインク",
                            text: $viewModel.productName,
                            step: .product,
                            currentStep: viewModel.currentStep,
                            isCompleted: viewModel.completedSteps.contains(.product),
                            onCommit: viewModel.nextStep
                        )
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    
                    if viewModel.currentStep == .confirmation {
                        confirmationView
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    
                    if viewModel.currentStep == .completed {
                        completionView
                            .transition(.scale.combined(with: .opacity))
                    }
                    
                    // 下部の余白
                    Color.clear.frame(height: 100)
                }
                .padding(.horizontal, 20)
            }
            
            // 固定：秘書のアドバイスエリア
            secretaryGuideHeader
        }
        .navigationBarHidden(true)
    }
    
    private var secretaryGuideHeader: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 15) {
                // 秘書のアイコン
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 60, height: 60)
                        .shadow(color: .black.opacity(0.05), radius: 5)
                    
                    Image(systemName: "person.and.arrow.left.and.arrow.right")
                        .font(.system(size: 24))
                        .foregroundColor(.blue.opacity(0.7))
                }
                
                // アドバイス吹き出し
                VStack(alignment: .leading, spacing: 4) {
                    Text("出店コンシェルジュ")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.blue)
                    
                    Text(viewModel.secretaryAdvice)
                        .font(.system(size: 13, weight: .medium))
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(15)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .shadow(color: .black.opacity(0.05), radius: 10)
            }
            .padding()
            .background(
                LinearGradient(gradient: Gradient(colors: [.stoneBackground, .stoneBackground.opacity(0)]), startPoint: .top, endPoint: .bottom)
                    .padding(.bottom, -20)
            )
            
            Spacer()
        }
    }
    
    private var confirmationView: some View {
        VStack(spacing: 20) {
            Text("こちらで開店しますか？")
                .font(.headline)
            
            Button(action: {
                viewModel.finish()
            }) {
                Text("商店街のテープカットへ")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.black)
                    .cornerRadius(10)
            }
        }
        .padding(25)
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: .black.opacity(0.05), radius: 10)
    }
    
    private var completionView: some View {
        VStack(spacing: 20) {
            Image(systemName: "sparkles")
                .font(.system(size: 50))
                .foregroundColor(.yellow)
            
            Text("開店おめでとうございます！")
                .font(.title3)
                .fontWeight(.bold)
            
            Button(action: {
                dismiss()
            }) {
                Text("マイページに戻る")
                    .font(.headline)
                    .foregroundColor(.blue)
            }
        }
        .padding(40)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.1), radius: 20)
    }
}

struct StepCard: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    let step: CreateShopStep
    let currentStep: CreateShopStep
    let isCompleted: Bool
    let onCommit: () -> Void
    
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text(title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(isCompleted ? .secondary : .primary)
                
                if isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.system(size: 14))
                }
                
                Spacer()
                
                if isCompleted && currentStep != step {
                    Button("修正") {
                        // 実際にはViewModel側でステップを戻す処理
                    }
                    .font(.system(size: 12))
                    .foregroundColor(.blue)
                }
            }
            
            if isCompleted && currentStep != step {
                // 完了状態の表示
                Text(text)
                    .font(.system(size: 18, weight: .medium))
                    .padding(.vertical, 5)
            } else {
                // 入力状態
                VStack(spacing: 12) {
                    TextField(placeholder, text: $text)
                        .font(.system(size: 18))
                        .padding()
                        .background(Color.gray.opacity(0.05))
                        .cornerRadius(10)
                        .focused($isFocused)
                    
                    HStack(spacing: 12) {
                        // 必須項目（店名）以外はスキップボタンを表示
                        if step != .shopName {
                            Button(action: {
                                text = "" // 空のまま進む
                                isFocused = false
                                onCommit()
                            }) {
                                Text("あとで決める")
                                    .font(.system(size: 15))
                                    .foregroundColor(.gray)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.gray.opacity(0.1))
                                    .cornerRadius(10)
                            }
                        }
                        
                        Button(action: {
                            isFocused = false
                            onCommit()
                        }) {
                            Text(step == .shopName ? "次へ" : "これで進む")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(step == .shopName && text.isEmpty ? Color.gray.opacity(0.3) : Color.blue)
                                .cornerRadius(10)
                        }
                        .disabled(step == .shopName && text.isEmpty)
                    }
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: .black.opacity(isCompleted ? 0.02 : 0.05), radius: 10)
        .opacity(currentStep.rawValue < step.rawValue ? 0.5 : 1.0)
    }
}

#Preview {
    CreateShopView()
}
