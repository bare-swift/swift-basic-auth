// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import BasicAuth

@Suite("BasicAuthError")
struct BasicAuthErrorTests {
    @Test("error cases compile-check (no breaking surface)")
    func cases() {
        let e: BasicAuthError = .invalidBase64
        switch e {
        case .invalidScheme, .invalidBase64, .missingSeparator, .invalidUTF8,
             .colonInUsername:
            #expect(true)
        }
    }
}
