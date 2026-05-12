# swift-basic-auth

RFC 7617 HTTP Basic Authentication header parser + serializer — Sendable, Foundation-free.

Part of the [bare-swift](https://github.com/bare-swift) ecosystem.

## Install

```swift
.package(url: "https://github.com/bare-swift/swift-basic-auth.git", from: "0.1.0")
```

Then depend on the `BasicAuth` product:

```swift
.product(name: "BasicAuth", package: "swift-basic-auth")
```

## Usage

```swift
import BasicAuth

// Parse incoming header:
let creds = try BasicAuth.parse("Basic QWxhZGRpbjpvcGVuIHNlc2FtZQ==")
// creds.username == "Aladdin"; creds.password == "open sesame"

// Build outgoing header:
let header = try BasicAuth.serialize(username: "Aladdin", password: "open sesame")
// "Basic QWxhZGRpbjpvcGVuIHNlc2FtZQ=="
```

## Public API

- `BasicAuth.parse(_ headerValue: String) throws(BasicAuthError) -> (username: String, password: String)`
- `BasicAuth.serialize(username:password:) throws(BasicAuthError) -> String`
- `BasicAuthError` typed-throws enum (5 cases: `invalidScheme`, `invalidBase64`, `missingSeparator`, `invalidUTF8`, `colonInUsername`).

## Dependencies

- `swift-base64` 0.1.0 — Base64 codec.

## Scope

- Parses + serializes the `Authorization: Basic <base64>` header per RFC 7617.
- Scheme is case-insensitive on parse.
- UTF-8 username and password are supported.
- Usernames containing `:` are rejected on serialize per RFC 7617 § 2.

## Out of scope for v0.1

- `WWW-Authenticate: Basic realm="..."` challenge parsing. Add in v0.2 if adopter demand surfaces.
- Credential storage / keychain integration.
- Transport security guidance (RFC 7617 § 4 strongly recommends HTTPS — that's a transport-layer concern).

## Documentation

Full DocC documentation: <https://bare-swift.github.io/swift-basic-auth/>

## License

Apache 2.0 with LLVM exception. See [LICENSE](./LICENSE) and [NOTICE](./NOTICE).
