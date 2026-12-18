public import IETF_RFC_6749

extension IETF.RFC.`7521`.Client {

    public struct Authentication: Hashable, Sendable {

        public let type: IETF.RFC.`3986`.URI

        public let assertion: IETF.RFC.`7521`.Assertion

        public init(
            type: IETF.RFC.`3986`.URI,
            assertion: IETF.RFC.`7521`.Assertion
        ) throws(IETF.RFC.`6749`.Error) {
            self.type = try IETF.RFC.`7521`.Grammar.absoluteURI(type, parameter: "client_assertion_type")
            self.assertion = assertion
        }
    }
}

extension IETF.RFC.`7521`.Client.Authentication {

    public static let invalid: IETF.RFC.`6749`.Token.Error.Code = .invalidClient

    static let names: Set<String> = ["client_assertion_type", "client_assertion"]

    public var parameters: [IETF.RFC.`6749`.Parameter] {
        [
            .init(name: "client_assertion_type", value: type.value),
            assertion.parameter("client_assertion"),
        ]
    }

    init?(in parameters: [IETF.RFC.`6749`.Parameter]) throws(IETF.RFC.`6749`.Error) {
        let type = try IETF.RFC.`7521`.Grammar.single("client_assertion_type", in: parameters)
        let assertion = try IETF.RFC.`7521`.Grammar.single("client_assertion", in: parameters)
        switch (type, assertion) {
        case (nil, nil):
            return nil

        case (nil, _):
            throw .missingParameter("client_assertion_type")

        case (_, nil):
            throw .missingParameter("client_assertion")

        case (let type?, let assertion?):
            try self.init(
                type: IETF.RFC.`7521`.Grammar.absoluteURI(type, parameter: "client_assertion_type"),
                assertion: IETF.RFC.`7521`.Assertion(assertion, parameter: "client_assertion")
            )
        }
    }

    static func parameters(
        _ authentication: Self,
        before extensions: [IETF.RFC.`6749`.Parameter]
    ) throws(IETF.RFC.`6749`.Error) -> [IETF.RFC.`6749`.Parameter] {
        for parameter in extensions where names.contains(parameter.name) {
            throw .repeatedParameter(parameter.name)
        }
        return authentication.parameters + extensions
    }
}
