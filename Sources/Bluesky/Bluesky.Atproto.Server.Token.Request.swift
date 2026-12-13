import Coder_Macros
public import Form
public import Form_Macros

extension Bluesky.Atproto.Server.Token {
    @Form
    @frozen public struct Request: Form.Coded, Hashable, Sendable {
        @Named("aud")
        public var audience: Bluesky.Atproto.DID
        @Named("exp")
        public var expiry: Cardinal?
        @Named("lxm")
        public var method: String?

        public init(audience: Bluesky.Atproto.DID, expiry: Cardinal? = nil, method: String? = nil) {
            self.audience = audience
            self.expiry = expiry
            self.method = method
        }
    }
}
