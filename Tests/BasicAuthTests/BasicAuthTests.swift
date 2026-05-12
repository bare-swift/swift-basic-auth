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

@Suite("BasicAuth.parse")
struct BasicAuthParseTests {
    @Test("RFC 7617 example: 'Basic QWxhZGRpbjpvcGVuIHNlc2FtZQ==' → Aladdin / open sesame")
    func rfcExample() throws {
        let creds = try BasicAuth.parse("Basic QWxhZGRpbjpvcGVuIHNlc2FtZQ==")
        #expect(creds.username == "Aladdin")
        #expect(creds.password == "open sesame")
    }

    @Test("scheme is case-insensitive")
    func caseInsensitiveScheme() throws {
        let creds1 = try BasicAuth.parse("basic QWxhZGRpbjpvcGVuIHNlc2FtZQ==")
        #expect(creds1.username == "Aladdin")
        let creds2 = try BasicAuth.parse("BASIC QWxhZGRpbjpvcGVuIHNlc2FtZQ==")
        #expect(creds2.username == "Aladdin")
        let creds3 = try BasicAuth.parse("BaSiC QWxhZGRpbjpvcGVuIHNlc2FtZQ==")
        #expect(creds3.username == "Aladdin")
    }

    @Test("empty password")
    func emptyPassword() throws {
        let creds = try BasicAuth.parse("Basic dXNlcjo=")
        #expect(creds.username == "user")
        #expect(creds.password == "")
    }

    @Test("password may contain colons (only first colon is the separator)")
    func passwordWithColon() throws {
        let creds = try BasicAuth.parse("Basic dXNlcjpwYTpzcw==")
        #expect(creds.username == "user")
        #expect(creds.password == "pa:ss")
    }

    @Test("UTF-8 username and password")
    func utf8Credentials() throws {
        let creds = try BasicAuth.parse("Basic csOpc3Vtw6k6bmHDr3Zl")
        #expect(creds.username == "résumé")
        #expect(creds.password == "naïve")
    }

    @Test("rejects missing scheme")
    func missingScheme() {
        #expect(throws: BasicAuthError.invalidScheme) {
            try BasicAuth.parse("Bearer QWxhZGRpbjpvcGVuIHNlc2FtZQ==")
        }
    }

    @Test("rejects scheme without space separator")
    func schemeNoSpace() {
        #expect(throws: BasicAuthError.invalidScheme) {
            try BasicAuth.parse("BasicQWxhZGRpbjpvcGVuIHNlc2FtZQ==")
        }
    }

    @Test("rejects invalid Base64")
    func invalidBase64() {
        #expect(throws: BasicAuthError.invalidBase64) {
            try BasicAuth.parse("Basic this is not base64!!!")
        }
    }

    @Test("rejects payload with no colon separator")
    func noSeparator() {
        #expect(throws: BasicAuthError.missingSeparator) {
            try BasicAuth.parse("Basic bm9jb2xvbg==")
        }
    }

    @Test("rejects non-UTF-8 payload")
    func nonUTF8() {
        #expect(throws: BasicAuthError.invalidUTF8) {
            try BasicAuth.parse("Basic //46QQ==")
        }
    }

    @Test("whitespace after scheme is tolerated")
    func extraWhitespace() throws {
        let creds = try BasicAuth.parse("Basic  QWxhZGRpbjpvcGVuIHNlc2FtZQ==")
        #expect(creds.username == "Aladdin")
    }
}

@Suite("BasicAuth.serialize")
struct BasicAuthSerializeTests {
    @Test("RFC 7617 example: Aladdin / open sesame → 'Basic QWxhZGRpbjpvcGVuIHNlc2FtZQ=='")
    func rfcExample() throws {
        let header = try BasicAuth.serialize(username: "Aladdin", password: "open sesame")
        #expect(header == "Basic QWxhZGRpbjpvcGVuIHNlc2FtZQ==")
    }

    @Test("empty password round-trips")
    func emptyPassword() throws {
        let header = try BasicAuth.serialize(username: "user", password: "")
        #expect(header == "Basic dXNlcjo=")
        let creds = try BasicAuth.parse(header)
        #expect(creds.username == "user")
        #expect(creds.password == "")
    }

    @Test("UTF-8 credentials round-trip")
    func utf8RoundTrip() throws {
        let header = try BasicAuth.serialize(username: "résumé", password: "naïve")
        let creds = try BasicAuth.parse(header)
        #expect(creds.username == "résumé")
        #expect(creds.password == "naïve")
    }

    @Test("password containing colon round-trips")
    func passwordColon() throws {
        let header = try BasicAuth.serialize(username: "user", password: "pa:ss")
        let creds = try BasicAuth.parse(header)
        #expect(creds.username == "user")
        #expect(creds.password == "pa:ss")
    }

    @Test("rejects username containing ':'")
    func colonInUsername() {
        #expect(throws: BasicAuthError.colonInUsername) {
            try BasicAuth.serialize(username: "us:er", password: "pass")
        }
    }
}
