import Foundation
import SwiftUI
import Combine

enum CreateShopStep: Int, CaseIterable {
    case shopName = 0
    case theme = 1
    case product = 2
    case confirmation = 3
    case completed = 4
    
    var advice: String {
        switch self {
        case .shopName:
            return "まずは一番大事な『店名』を決めましょう！これさえ決まれば、いつでもお店を開けますよ。"
        case .theme:
            return "次は『お店のテーマ』です。もし迷っちゃうなら、今は空欄のままでも大丈夫。後でゆっくり決めましょう。"
        case .product:
            return "『最初の商品』も、今思いつかなければ後回しでOK！まずは商店街に場所を確保しちゃいましょう。"
        case .confirmation:
            return "準備が整いました！まずはこの内容で、商店街にプレオープンしてみませんか？"
        case .completed:
            return "おめでとうございます！まずは第一歩ですね。ここから少しずつ、あなたらしいお店にしていきましょう！"
        }
    }
}

@MainActor
class CreateShopViewModel: ObservableObject {
    @Published var currentStep: CreateShopStep = .shopName
    @Published var completedSteps: Set<CreateShopStep> = []
    
    // 入力データ
    @Published var shopName: String = ""
    @Published var shopTheme: String = ""
    @Published var productName: String = ""
    
    var secretaryAdvice: String {
        currentStep.advice
    }
    
    func nextStep() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            completedSteps.insert(currentStep)
            if let next = CreateShopStep(rawValue: currentStep.rawValue + 1) {
                currentStep = next
            }
        }
    }
    
    func goBack(to step: CreateShopStep) {
        withAnimation(.spring()) {
            currentStep = step
            // それ以降のステップを完了から外す
            completedSteps = Set(completedSteps.filter { $0.rawValue < step.rawValue })
        }
    }
    
    func finish() {
        // Supabaseへの保存処理（予定）
        nextStep()
    }
}
