public import IETF_RFC_6749

extension IETF.RFC.`7521`.Grant.Request {

    public init(
        type: IETF.RFC.`3986`.URI,
        assertion: IETF.RFC.`7521`.Assertion,
        scope: IETF.RFC.`6749`.Scope? = nil,
        clientAuthentication: IETF.RFC.`7521`.Client.Authentication,
        extensions: [IETF.RFC.`6749`.Parameter] = []
    ) throws(IETF.RFC.`6749`.Error) {
        try self.init(
            type: type,
            assertion: assertion,
            scope: scope,
            extensions: IETF.RFC.`7521`.Client.Authentication.parameters(
                clientAuthentication,
                before: extensions
            )
        )
    }

    public var clientAuthentication: IETF.RFC.`7521`.Client.Authentication? {
        get throws(IETF.RFC.`6749`.Error) {
            try IETF.RFC.`7521`.Client.Authentication(in: extensions)
        }
    }
}
