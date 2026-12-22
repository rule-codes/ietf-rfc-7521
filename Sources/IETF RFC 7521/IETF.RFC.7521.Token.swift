public import IETF_RFC_6749

extension IETF.RFC.`7521` {

    @frozen public enum Token {}
}

extension IETF.RFC.`7521`.Token {

    public static func request(
        code: IETF.RFC.`6749`.Authorization.Code,
        redirectURI: IETF.RFC.`3986`.URI? = nil,
        clientID: IETF.RFC.`6749`.Client.Identifier? = nil,
        clientAuthentication: IETF.RFC.`7521`.Client.Authentication,
        extensions: [IETF.RFC.`6749`.Parameter] = []
    ) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`6749`.Token.Request {
        try .init(
            code: code,
            redirectURI: redirectURI,
            clientID: clientID,
            extensions: IETF.RFC.`7521`.Client.Authentication.parameters(
                clientAuthentication,
                before: extensions
            )
        )
    }

    public static func clientAuthentication(
        in request: IETF.RFC.`6749`.Token.Request
    ) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`7521`.Client.Authentication? {
        try IETF.RFC.`7521`.Client.Authentication(in: request.extensions)
    }
}
