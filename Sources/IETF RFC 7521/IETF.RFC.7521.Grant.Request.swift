public import IETF_RFC_6749
internal import WHATWG_URL_Form_Encoding

extension IETF.RFC.`7521`.Grant {

    public struct Request: Hashable, Sendable {

        public let type: IETF.RFC.`3986`.URI

        public let assertion: IETF.RFC.`7521`.Assertion

        public let scope: IETF.RFC.`6749`.Scope?

        public let extensions: [IETF.RFC.`6749`.Parameter]

        public init(
            type: IETF.RFC.`3986`.URI,
            assertion: IETF.RFC.`7521`.Assertion,
            scope: IETF.RFC.`6749`.Scope? = nil,
            extensions: [IETF.RFC.`6749`.Parameter] = []
        ) throws(IETF.RFC.`6749`.Error) {
            for parameter in extensions where Self.names.contains(parameter.name) {
                throw .repeatedParameter(parameter.name)
            }
            self.type = try IETF.RFC.`7521`.Grammar.absoluteURI(type, parameter: "grant_type")
            self.assertion = assertion
            self.scope = scope
            self.extensions = extensions
        }
    }
}

extension IETF.RFC.`7521`.Grant.Request {

    static let names: Set<String> = ["grant_type", "assertion", "scope"]

    public static let contentType = "application/x-www-form-urlencoded"

    public var parameters: [IETF.RFC.`6749`.Parameter] {
        var parameters = [
            IETF.RFC.`6749`.Parameter(name: "grant_type", value: type.value),
            assertion.parameter("assertion"),
        ]
        if let scope {
            parameters.append(scope.parameter("scope"))
        }
        return parameters + extensions
    }

    public var body: String {
        WHATWG.Form_URL_Encoded.serialize(parameters.map { ($0.name, $0.value) })
    }

    public init(body: String) throws(IETF.RFC.`6749`.Error) {
        var defined: [String: String] = [:]
        var extensions: [IETF.RFC.`6749`.Parameter] = []
        for (name, value) in WHATWG.Form_URL_Encoded.parse(body) where !value.isEmpty {
            if Self.names.contains(name) {
                guard defined[name] == nil else { throw .repeatedParameter(name) }
                defined[name] = value
            } else {
                extensions.append(.init(name: name, value: value))
            }
        }
        guard let type = defined["grant_type"] else { throw .missingParameter("grant_type") }
        guard let assertion = defined["assertion"] else { throw .missingParameter("assertion") }
        try self.init(
            type: IETF.RFC.`7521`.Grammar.absoluteURI(type, parameter: "grant_type"),
            assertion: IETF.RFC.`7521`.Assertion(assertion),
            scope: defined["scope"].map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Scope(value)
            },
            extensions: extensions
        )
    }
}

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
