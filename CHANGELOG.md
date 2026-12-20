# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [1.0.1] - 2026-12-20

### Changed

- Depends on swift-base64 1.0 (was 0.x), so the package can share a build with the rest of the ecosystem (RFC-0054). In SwiftPM, `from: "0.1.0"` stops below 1.0.0. The 1.0 APIs match the last 0.x, so nothing else changes.

## [1.0.0] - 2026-12-19

First stable release under the bare-swift stability policy (docs/stability.md). The public API is unchanged from 0.1.0.

### Changed
- `BasicAuthError` is documented as non-frozen: later minor releases may add cases, so `switch` statements over it should include a `default:` case.
- CI now checks API stability against the latest tag on every pull request.
- Minimum toolchain raised to Swift 6.4 (`swift-tools-version: 6.4`), per [RFC-0044](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0044-swift-6.4-toolchain-floor.md). CI now builds and tests on Swift 6.4 on macOS and Linux. No source or API changes.

## [0.1.0] - 2026-05-12

### Added
- `BasicAuth.parse(_ headerValue: String) throws(BasicAuthError) -> (username: String, password: String)` — RFC 7617 Basic Authentication header parser. Case-insensitive scheme; whitespace tolerant; rejects malformed Base64 / missing separator / non-UTF-8 payloads.
- `BasicAuth.serialize(username:password:) throws(BasicAuthError) -> String` — header serializer. Rejects usernames containing `:` per § 2.
- `BasicAuthError` typed-throws enum (5 cases: `invalidScheme`, `invalidBase64`, `missingSeparator`, `invalidUTF8`, `colonInUsername`).
- 17 tests across 3 suites covering the RFC 7617 worked example (Aladdin / open sesame), case-insensitive scheme parsing, UTF-8 round-trips, password-with-colon, empty-password, and all error paths.

### Dependencies
- `swift-base64` 0.1.0 — Base64 codec.

### Limitations (out of scope for v0.1)
- `WWW-Authenticate: Basic` challenge parsing.
- Credential storage.
- Transport security (HTTPS) guidance.
