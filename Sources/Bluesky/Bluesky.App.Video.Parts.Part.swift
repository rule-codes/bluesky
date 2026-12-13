import Coder_Macros
public import Form
public import Form_Macros

extension Bluesky.App.Video.Parts {
    @Form
    @frozen public struct Part: Form.Coded, Hashable, Sendable {
        @Named("jobId")
        public var id: String
        @Named("partNumber")
        public var number: Cardinal

        public init(id: String, number: Cardinal) {
            self.id = id
            self.number = number
        }
    }
}

extension Bluesky.App.Video.Parts.Part {
    public static let type = "application/octet-stream"
}
