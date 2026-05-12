# ``BasicAuth``

RFC 7617 HTTP Basic Authentication header parser + serializer — Sendable, Foundation-free.

## Overview

`BasicAuth` parses and serializes the `Authorization: Basic <base64(user:pass)>` header per [RFC 7617](https://www.rfc-editor.org/rfc/rfc7617).

```swift
import BasicAuth

let creds = try BasicAuth.parse("Basic QWxhZGRpbjpvcGVuIHNlc2FtZQ==")
// (username: "Aladdin", password: "open sesame")

let header = try BasicAuth.serialize(username: "Aladdin", password: "open sesame")
// "Basic QWxhZGRpbjpvcGVuIHNlc2FtZQ=="
```

Per [RFC-0016](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0016-phase-11-anchor-auth-primitives.md), this is the smallest tranche of Phase 11's auth-primitives wave.

## Topics

### Parse

- ``BasicAuth/parse(_:)``

### Serialize

- ``BasicAuth/serialize(username:password:)``

### Errors

- ``BasicAuthError``
