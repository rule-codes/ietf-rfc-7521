import IETF_RFC_7521
import Testing

enum `IETF.RFC.7521 Tests` {}

extension `IETF.RFC.7521 Tests` {
    @Suite struct `RFC Example` {}
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
}

extension `IETF.RFC.7521 Tests` {

    typealias Grant = IETF.RFC.`7521`.Grant
    typealias Authentication = IETF.RFC.`7521`.Client.Authentication

    static let saml2Grant = "urn:ietf:params:oauth:grant-type:saml2-bearer"
    static let saml2Client = "urn:ietf:params:oauth:client-assertion-type:saml2-bearer"

    static func uri(_ string: String) throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI {
        try IETF.RFC.`3986`.URI(string)
    }
}

extension `IETF.RFC.7521 Tests`.`RFC Example` {

    @Test
    func `4.1 an assertion is written as an authorization grant`() throws {
        let request = try `IETF.RFC.7521 Tests`.Grant.Request(
            type: `IETF.RFC.7521 Tests`.uri(`IETF.RFC.7521 Tests`.saml2Grant),
            assertion: .init("PHNhbWxwOl...ZT4")
        )
        #expect(
            request.body
                == "grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Asaml2-bearer"
                + "&assertion=PHNhbWxwOl...ZT4"
        )
        #expect(try `IETF.RFC.7521 Tests`.Grant.Request(body: request.body) == request)
    }

    @Test
    func `4.2 an assertion authenticates the client of a code grant`() throws {
        let request = try IETF.RFC.`7521`.Token.request(
            code: .init("n0esc3NRze7LTCu7iYzS6a5acc3f0ogp4"),
            clientAuthentication: .init(
                type: `IETF.RFC.7521 Tests`.uri(`IETF.RFC.7521 Tests`.saml2Client),
                assertion: .init("PHNhbW...ZT")
            )
        )
        #expect(
            request.body
                == "grant_type=authorization_code&code=n0esc3NRze7LTCu7iYzS6a5acc3f0ogp4"
                + "&client_assertion_type=urn%3Aietf%3Aparams%3Aoauth%3Aclient-assertion-type%3Asaml2-bearer"
                + "&client_assertion=PHNhbW...ZT"
        )
        let read = try IETF.RFC.`6749`.Token.Request(body: request.body)
        #expect(read == request)
        #expect(try IETF.RFC.`7521`.Token.clientAuthentication(in: read)?.type.value == `IETF.RFC.7521 Tests`.saml2Client)
        #expect(try IETF.RFC.`7521`.Token.clientAuthentication(in: read)?.assertion.rawValue == "PHNhbW...ZT")
    }
}

extension `IETF.RFC.7521 Tests`.Unit {

    @Test
    func `4.1 the scope and the extensions follow the assertion`() throws {
        let request = try `IETF.RFC.7521 Tests`.Grant.Request(
            body: "grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Ajwt-bearer"
                + "&assertion=eyJ.e30.sig&scope=read%20write&client_id=s6BhdRkqt3"
        )
        #expect(request.type.value == "urn:ietf:params:oauth:grant-type:jwt-bearer")
        #expect(request.scope?.rawValue == "read write")
        #expect(request.extensions == [.init(name: "client_id", value: "s6BhdRkqt3")])
        #expect(try request.clientAuthentication == nil)
        #expect(try `IETF.RFC.7521 Tests`.Grant.Request(body: request.body) == request)
    }

    @Test
    func `4.2 a grant request carries client authentication`() throws {
        let authentication = try `IETF.RFC.7521 Tests`.Authentication(
            type: `IETF.RFC.7521 Tests`.uri(`IETF.RFC.7521 Tests`.saml2Client),
            assertion: .init("client")
        )
        let request = try `IETF.RFC.7521 Tests`.Grant.Request(
            type: `IETF.RFC.7521 Tests`.uri(`IETF.RFC.7521 Tests`.saml2Grant),
            assertion: .init("grant"),
            clientAuthentication: authentication
        )
        let read = try `IETF.RFC.7521 Tests`.Grant.Request(body: request.body)
        #expect(try read.clientAuthentication == authentication)
    }

    @Test
    func `4.1.1 and 4.2.1 name invalid_grant and invalid_client`() {
        #expect(`IETF.RFC.7521 Tests`.Grant.invalid.rawValue == "invalid_grant")
        #expect(`IETF.RFC.7521 Tests`.Authentication.invalid.rawValue == "invalid_client")
    }
}

extension `IETF.RFC.7521 Tests`.`Edge Case` {

    @Test
    func `4.1 a grant request without an assertion is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.missingParameter("assertion")) {
            try `IETF.RFC.7521 Tests`.Grant.Request(body: "grant_type=urn%3Aa%3Ab")
        }
    }

    @Test
    func `4.1 a grant request with two assertions is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("assertion")) {
            try `IETF.RFC.7521 Tests`.Grant.Request(body: "grant_type=urn%3Aa%3Ab&assertion=x&assertion=y")
        }
    }

    @Test
    func `4.1 a grant type that is not an absolute URI is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.invalidParameter("grant_type", reason: "must be an absolute URI")) {
            try `IETF.RFC.7521 Tests`.Grant.Request(body: "grant_type=authorization_code&assertion=x")
        }
    }

    @Test
    func `4.2 a client assertion without its type is refused`() throws {
        let request = try IETF.RFC.`6749`.Token.Request(
            body: "grant_type=authorization_code&code=abc&client_assertion=x"
        )
        #expect(throws: IETF.RFC.`6749`.Error.missingParameter("client_assertion_type")) {
            try IETF.RFC.`7521`.Token.clientAuthentication(in: request)
        }
    }

    @Test
    func `4.2 a client assertion type without the assertion is refused`() throws {
        let request = try IETF.RFC.`6749`.Token.Request(
            body: "grant_type=authorization_code&code=abc&client_assertion_type=urn%3Aa%3Ab"
        )
        #expect(throws: IETF.RFC.`6749`.Error.missingParameter("client_assertion")) {
            try IETF.RFC.`7521`.Token.clientAuthentication(in: request)
        }
    }

    @Test
    func `4.2 two client assertions are refused`() throws {
        let request = try IETF.RFC.`6749`.Token.Request(
            body: "grant_type=authorization_code&code=abc&client_assertion_type=urn%3Aa%3Ab"
                + "&client_assertion=x&client_assertion=y"
        )
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("client_assertion")) {
            try IETF.RFC.`7521`.Token.clientAuthentication(in: request)
        }
    }

    @Test
    func `4.2 an extension named client_assertion is refused when the initializer writes one`() {
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("client_assertion")) {
            try IETF.RFC.`7521`.Token.request(
                code: .init("abc"),
                clientAuthentication: .init(
                    type: `IETF.RFC.7521 Tests`.uri("urn:a:b"),
                    assertion: .init("x")
                ),
                extensions: [.init(name: "client_assertion", value: "y")]
            )
        }
    }

    @Test
    func `4.1 an empty assertion is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.invalidParameter("assertion", reason: "must not be empty")) {
            try IETF.RFC.`7521`.Assertion("")
        }
    }
}
