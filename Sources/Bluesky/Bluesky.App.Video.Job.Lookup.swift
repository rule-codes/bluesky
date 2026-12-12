import Coder_Macros
public import Form
public import Form_Macros

extension Bluesky.App.Video.Job {
    @Form
    @frozen public struct Lookup: Form.Coded, Hashable, Sendable {
        @Named("jobId")
        public var id: String

        public init(id: String) {
            self.id = id
        }
    }
}
