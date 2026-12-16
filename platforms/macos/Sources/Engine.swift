import Foundation

struct Notice: Codable, Equatable {
    let code: String
    let sourceRange: [Int]
    let outputRange: [Int]
}

struct Conversion: Decodable {
    let text: String
    let warnings: [Notice]
    let rulesVersion: String
}

enum Engine {
    private struct Request: Encodable {
        let text: String
        let reverse: Bool
        let protected: [[Int]]
    }

    static func convert(_ text: String, reverse: Bool = false, protected: [[Int]] = []) -> Conversion? {
        guard let input = try? JSONEncoder().encode(Request(text: text, reverse: reverse, protected: protected)) else { return nil }
        var output = Data()
        let status = input.withUnsafeBytes { buffer in
            withUnsafeMutablePointer(to: &output) { receiver in
                alifbox_convert(buffer.bindMemory(to: UInt8.self).baseAddress, buffer.count, receiver) { context, bytes, count in
                    guard let context, let bytes else { return }
                    context.assumingMemoryBound(to: Data.self).pointee = Data(bytes: bytes, count: count)
                }
            }
        }
        guard status == 0 else { return nil }
        return try? JSONDecoder().decode(Conversion.self, from: output)
    }
}
