public import Bluesky
import IETF_RFC_9110

extension Bluesky.Atproto.Server.API {
    public static func holding(_ session: Bluesky.Atproto.Server.Session, password: String) -> Self {
        Self(
            session: { input throws(Bluesky.Failure) in
                let creation = input.creation
                guard creation.identifier == session.handle || creation.identifier == session.did.description, creation.password == password else {
                    throw .refused(.authentication, .unauthorized)
                }
                return session
            },
            token: { input throws(Bluesky.Failure) in
                Bluesky.Atproto.Server.Token(token: "service " + input.request.audience.description + " " + (input.request.method ?? ""))
            }
        )
    }
}
