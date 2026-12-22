# ietf-rfc-7521

Use this package when an OAuth 2.0 client sends an assertion to the token endpoint, or when a server reads one. RFC 7521 is the framework; a profile such as RFC 7523 (JWT) says what the assertion holds. To use an assertion as an authorization grant, make an `IETF.RFC.`7521`.Grant.Request` from the grant type URI and the `IETF.RFC.`7521`.Assertion`, and send its `body`. To authenticate the client with an assertion, make an `IETF.RFC.`7521`.Client.Authentication` and make the token request with `IETF.RFC.`7521`.Token.request(…clientAuthentication:…)`, or pass it as `clientAuthentication:` to the grant request. A server reads it back with `IETF.RFC.`7521`.Token.clientAuthentication(in:)` or the grant request's `clientAuthentication` property. Malformed input throws `IETF.RFC.`6749`.Error`. The package makes no HTTP requests and does not check what an assertion says.

Class: standard.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-7521", branch: "main")`
- `.product(name: "IETF RFC 7521", package: "ietf-rfc-7521")`

## Products

- `IETF RFC 7521` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_7521

- `IETF.RFC.7521` (enum)
- `IETF.RFC.7521.Assertion` (struct)
- `IETF.RFC.7521.Grant` (enum)
- `IETF.RFC.7521.Grant.Request` (struct)
- `IETF.RFC.7521.Client` (enum)
- `IETF.RFC.7521.Client.Authentication` (struct)

## Laws

- A grant request holds `grant_type`, an absolute URI without a fragment, and exactly one `assertion` (section 4.1). `scope` is optional. A missing parameter is refused as `missingParameter`, a repeated one as `repeatedParameter`.
- Client authentication holds `client_assertion_type`, an absolute URI without a fragment, and exactly one `client_assertion` (section 4.2). One without the other is refused as `missingParameter`. A request without either has no client authentication.
- The client authentication parameters are written after the request's own parameters and before the other `extensions`. An extension with one of their names is refused as `repeatedParameter`.
- An assertion is not empty. Its form is set by the profile, not by this package.
- When an assertion grant is not valid, the server answers `invalid_grant` (`Grant.invalid`, section 4.1.1); when a client assertion is not valid, `invalid_client` (`Client.Authentication.invalid`, section 4.2.1).
- Writing a request and reading it back gives an equal request.
