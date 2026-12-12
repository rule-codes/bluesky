public import Bluesky
public import HTTP
public import HTTP_Router
public import HTTP_Router_Interface
public import Interface

extension Bluesky.API {
    public enum Laws {}
}

extension Bluesky.API.Laws {
    public static func reads(_ call: Bluesky.API.Call) throws(HTTP.Router.Error) -> Bool {
        try HTTP.Law.reads(call, with: Bluesky.API.router)
    }

    public static func answers<Head: HTTP.Answered>(
        _ operation: Head.Type,
        _ input: Head.Input,
        at path: Interface.Path<Bluesky.API, Head.Owner>,
        as implementation: Bluesky.API
    ) async -> Bool
    where Head.Input: Copyable, Head.Output: Equatable & Copyable, Head.Failure: Equatable {
        await HTTP.Law.answers(operation, input, at: path, as: implementation)
    }
}
