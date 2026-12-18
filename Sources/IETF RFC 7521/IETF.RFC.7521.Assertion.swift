public import IETF_RFC_6749

extension IETF.RFC.`7521` {

    @frozen public struct Assertion: Hashable, Sendable {

        public let rawValue: String

        public init(_ rawValue: String) throws(IETF.RFC.`6749`.Error) {
            try self.init(rawValue, parameter: "assertion")
        }

        init(_ rawValue: String, parameter: String) throws(IETF.RFC.`6749`.Error) {
            guard !rawValue.isEmpty else {
                throw .invalidParameter(parameter, reason: "must not be empty")
            }
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`7521`.Assertion: CustomStringConvertible {
    public var description: String { rawValue }
}

extension IETF.RFC.`7521`.Assertion {

    func parameter(_ name: String) -> IETF.RFC.`6749`.Parameter {
        IETF.RFC.`6749`.Parameter(name: name, value: rawValue)
    }
}
