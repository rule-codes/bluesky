import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.App.Video {
    @Coded(nulls: .omitted)
    @frozen public struct Job: JSON.Coded, Hashable, Sendable {
        @Named("jobId")
        public var id: String
        public var state: State
        public var blob: Bluesky.Atproto.Repo.Blob?
        public var error: String?
        @Named("failureCode")
        public var code: String?
        public var message: String?

        public init(
            id: String,
            state: State,
            blob: Bluesky.Atproto.Repo.Blob? = nil,
            error: String? = nil,
            code: String? = nil,
            message: String? = nil
        ) {
            self.id = id
            self.state = state
            self.blob = blob
            self.error = error
            self.code = code
            self.message = message
        }
    }
}
