public import IETF_RFC_6749

extension IETF.RFC.`7521` {

    @frozen public enum Grant {}
}

extension IETF.RFC.`7521`.Grant {

    public static let invalid: IETF.RFC.`6749`.Token.Error.Code = .invalidGrant
}
