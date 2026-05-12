// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import Base64

/// Sendable, Foundation-free [RFC 7617](https://www.rfc-editor.org/rfc/rfc7617)
/// HTTP Basic Authentication primitives.
///
/// ```swift
/// import BasicAuth
///
/// let creds = try BasicAuth.parse("Basic QWxhZGRpbjpvcGVuIHNlc2FtZQ==")
/// // creds.username == "Aladdin"; creds.password == "open sesame"
///
/// let header = try BasicAuth.serialize(username: "Aladdin", password: "open sesame")
/// // "Basic QWxhZGRpbjpvcGVuIHNlc2FtZQ=="
/// ```
///
/// Per [RFC-0016](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0016-phase-11-anchor-auth-primitives.md),
/// this is the smallest tranche of Phase 11's auth-primitives wave.
public enum BasicAuth: Sendable {
    /// Parse an `Authorization: Basic <base64(user:pass)>` header value.
    /// Returns the decoded credentials.
    public static func parse(_ headerValue: String) throws(BasicAuthError) -> (username: String, password: String) {
        // 1. Trim leading whitespace.
        var s = Substring(headerValue)
        while let c = s.first, c == " " || c == "\t" { s = s.dropFirst() }

        // 2. Check the scheme (case-insensitive "basic").
        let schemeLen = 5
        guard s.count > schemeLen else { throw .invalidScheme }
        let schemeBytes = Array(s.prefix(schemeLen))
        var schemeLower = ""
        for c in schemeBytes {
            if let v = c.asciiValue, v >= 0x41 && v <= 0x5A {
                schemeLower.unicodeScalars.append(Unicode.Scalar(UInt32(v + 0x20))!)
            } else {
                schemeLower.append(c)
            }
        }
        if schemeLower != "basic" { throw .invalidScheme }
        s = s.dropFirst(schemeLen)

        // 3. Require at least one whitespace character before the Base64 payload.
        guard let firstAfter = s.first, firstAfter == " " || firstAfter == "\t" else {
            throw .invalidScheme
        }
        while let c = s.first, c == " " || c == "\t" { s = s.dropFirst() }

        // 4. Base64-decode the rest. Strip trailing whitespace first.
        var b64 = String(s)
        while let last = b64.last, last == " " || last == "\t" {
            b64.removeLast()
        }
        let decoded: [UInt8]
        do {
            decoded = try Base64.decode(b64)
        } catch {
            throw .invalidBase64
        }

        // 5. Split on first `:`.
        guard let colon = decoded.firstIndex(of: 0x3A) else {
            throw .missingSeparator
        }
        let userBytes = Array(decoded[0..<colon])
        let passBytes = Array(decoded[(colon + 1)...])

        // 6. UTF-8 decode (strict).
        guard let username = decodeUTF8Strict(userBytes),
              let password = decodeUTF8Strict(passBytes) else {
            throw .invalidUTF8
        }
        return (username, password)
    }

    /// Build an `Authorization: Basic <base64(user:pass)>` header value.
    /// Throws ``BasicAuthError/colonInUsername`` if `username` contains `:`
    /// (RFC 7617 § 2 requires the first `:` to be the separator).
    public static func serialize(
        username: String,
        password: String
    ) throws(BasicAuthError) -> String {
        for scalar in username.unicodeScalars where scalar == ":" {
            throw .colonInUsername
        }
        var combined: [UInt8] = []
        combined.reserveCapacity(username.utf8.count + 1 + password.utf8.count)
        combined.append(contentsOf: username.utf8)
        combined.append(0x3A)  // ':'
        combined.append(contentsOf: password.utf8)
        let encoded = Base64.encode(combined)
        return "Basic " + encoded
    }

    /// Strict UTF-8 decode that returns nil if any bytes are not valid UTF-8.
    /// (Cannot use `String(validating:as:)` — macOS 15+ only.)
    private static func decodeUTF8Strict(_ bytes: [UInt8]) -> String? {
        var i = 0
        while i < bytes.count {
            let b = bytes[i]
            if b < 0x80 {
                i += 1
            } else if b < 0xC0 {
                return nil  // continuation byte at the start of a sequence
            } else if b < 0xE0 {
                guard i + 1 < bytes.count, (bytes[i + 1] & 0xC0) == 0x80 else { return nil }
                i += 2
            } else if b < 0xF0 {
                guard i + 2 < bytes.count,
                      (bytes[i + 1] & 0xC0) == 0x80,
                      (bytes[i + 2] & 0xC0) == 0x80 else { return nil }
                i += 3
            } else if b < 0xF8 {
                guard i + 3 < bytes.count,
                      (bytes[i + 1] & 0xC0) == 0x80,
                      (bytes[i + 2] & 0xC0) == 0x80,
                      (bytes[i + 3] & 0xC0) == 0x80 else { return nil }
                i += 4
            } else {
                return nil
            }
        }
        return String(decoding: bytes, as: UTF8.self)
    }
}
