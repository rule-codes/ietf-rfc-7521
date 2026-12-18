internal import IETF_RFC_6749

extension IETF.RFC.`7521` {

    enum Grammar {}
}

extension IETF.RFC.`7521`.Grammar {

    static func absoluteURI(
        _ uri: IETF.RFC.`3986`.URI,
        parameter: String
    ) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`3986`.URI {
        guard uri.scheme != nil else {
            throw .invalidParameter(parameter, reason: "must be an absolute URI")
        }
        guard uri.fragment == nil else {
            throw .invalidParameter(parameter, reason: "must not include a fragment")
        }
        return uri
    }

    static func absoluteURI(
        _ value: String,
        parameter: String
    ) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`3986`.URI {
        let uri: IETF.RFC.`3986`.URI
        do throws(IETF.RFC.`3986`.Error) {
            uri = try IETF.RFC.`3986`.URI(value)
        } catch {
            throw .invalidParameter(parameter, reason: "\(error)")
        }
        return try absoluteURI(uri, parameter: parameter)
    }

    static func single(
        _ name: String,
        in parameters: [IETF.RFC.`6749`.Parameter]
    ) throws(IETF.RFC.`6749`.Error) -> String? {
        var found: String?
        for parameter in parameters where parameter.name == name && !parameter.value.isEmpty {
            guard found == nil else { throw .repeatedParameter(name) }
            found = parameter.value
        }
        return found
    }
}
