import Byte
public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110
import JSON

extension Bluesky.Failure {
    @frozen public struct Refusal: Sendable {
        public init() {}
    }
}

extension Bluesky.Failure.Refusal: Coding {
    public typealias Input = HTTP.Router.Response

    public typealias Output = Bluesky.Failure

    public typealias Buffer = HTTP.Router.Response

    public typealias Failure = HTTP.Router.Error

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Response) throws(HTTP.Router.Error) -> Bluesky.Failure {
        guard input.status.isClientError || input.status.isServerError else { throw .mismatch }
        var said = Bluesky.Error()
        if let content = input.content, !content.isEmpty {
            do throws(JSON.Error) {
                said = try Bluesky.Error.coder.parse(content.span)
            } catch {
                said = Bluesky.Error()
            }
        }
        input.content = nil
        return .refused(said, input.status)
    }

    public func serialize(_ output: Bluesky.Failure, into buffer: inout HTTP.Router.Response) throws(HTTP.Router.Error) {
        guard case .refused(let error, let status) = output else { throw .unprintable }
        var text: [UInt8] = []
        do throws(JSON.Error) {
            try Bluesky.Error.coder.serialize(error, into: &text)
        } catch {
            throw .unprintable
        }
        buffer.status = status
        buffer.headers.remove(.contentType)
        buffer.headers.append(HTTP.Field(name: .contentType, value: .init(unchecked: "application/json")))
        buffer.content = text.map(Byte.init(bitPattern:))
    }
}
