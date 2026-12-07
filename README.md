# bluesky

Shared root namespace for Bluesky's documents. It declares `Bluesky` and nothing else; a package named `bluesky-x` extends it with `Bluesky.X`.

## Laws

- `Bluesky` is an uninhabited namespace. A package named `bluesky-x` declares `Bluesky.X` beneath it and depends on this package.
