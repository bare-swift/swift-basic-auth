// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Errors thrown by ``BasicAuth/parse(_:)`` and ``BasicAuth/serialize(username:password:)``.
///
/// This enum is not frozen: a later minor release may add cases. Include a
/// `default:` case when you `switch` over it.
public enum BasicAuthError: Error, Equatable, Sendable {
    /// Header value did not begin with the case-insensitive `Basic ` scheme.
    case invalidScheme

    /// Base64 payload was malformed (non-base64 character, bad padding, etc.).
    case invalidBase64

    /// Decoded payload contained no `:` byte; RFC 7617 § 2 requires the
    /// `user:password` separator.
    case missingSeparator

    /// Decoded username or password bytes were not valid UTF-8.
    case invalidUTF8

    /// `serialize(username:password:)` rejected a username containing `:`
    /// per RFC 7617 § 2.
    case colonInUsername
}
