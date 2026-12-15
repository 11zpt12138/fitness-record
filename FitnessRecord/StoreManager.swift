import Foundation
import StoreKit

/// 一次性买断（非消耗型内购）。购买状态只依赖 StoreKit，不需要账号体系。
@MainActor
final class StoreManager: ObservableObject {

    /// 与 App Store Connect / LocalConfiguration.storekit 中保持一致
    static let productID = "com.fitnessrecord.pro.lifetime"

    @Published var isPro = false
    @Published var product: Product?
    @Published var displayPrice = "¥1.00"
    @Published var isLoading = false
    @Published var errorMessage: String?

    private var updatesTask: Task<Void, Never>?

    init() {
        let id = StoreManager.productID
        updatesTask = Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard case .verified(let transaction) = result else { continue }
                if transaction.productID == id {
                    await transaction.finish()
                    await self?.refreshEntitlement()
                }
            }
        }
        Task { await load() }
    }

    func load() async {
        do {
            let products = try await Product.products(for: [StoreManager.productID])
            if let first = products.first {
                product = first
                displayPrice = first.displayPrice
            }
        } catch {
            errorMessage = "商品信息加载失败：\(error.localizedDescription)"
        }
        await refreshEntitlement()
    }

    func refreshEntitlement() async {
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            if transaction.productID == StoreManager.productID && transaction.revocationDate == nil {
                isPro = true
                return
            }
        }
        isPro = false
    }

    func purchase() async {
        guard let product else {
            errorMessage = "商品尚未加载完成，请稍后再试。"
            return
        }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    isPro = true
                    await transaction.finish()
                case .unverified:
                    errorMessage = "购买凭证验证失败，请联系客服并提供订单号。"
                }
            case .pending:
                errorMessage = "购买待处理（例如需要家长批准），通过后会自动解锁。"
            case .userCancelled:
                break
            @unknown default:
                break
            }
        } catch {
            errorMessage = "购买失败：\(error.localizedDescription)"
        }
    }

    /// 恢复购买：非消耗型内购在换机或重装后需要主动同步一次。
    func restore() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            try await AppStore.sync()
            await refreshEntitlement()
            if !isPro {
                errorMessage = "没有找到可恢复的购买记录。请确认使用的是当初购买时的 Apple 账户。"
            }
        } catch {
            errorMessage = "恢复失败：\(error.localizedDescription)"
        }
    }
}
