import Coder_Macros
public import Form
public import Form_Macros

extension Bluesky.App.Video {
    @Form
    @frozen public struct Upload: Form.Coded, Hashable, Sendable {
        public var did: Bluesky.Atproto.DID
        public var name: String

        public init(did: Bluesky.Atproto.DID, name: String) {
            self.did = did
            self.name = name
        }
    }
}
