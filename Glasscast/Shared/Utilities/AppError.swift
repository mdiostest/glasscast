import Foundation

enum AppError: Error {
    case configurationMissing(String)
    case network(String)
    case supabase(String)
    case unknown(String)
}
