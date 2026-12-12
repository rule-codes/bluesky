import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.App.Video.Parts {
    @Coded
    @frozen public struct End: JSON.Coded, Hashable, Sendable {
        @Named("jobId")
        public var id: String

        public init(id: String) {
            self.id = id
        }
    }
}
