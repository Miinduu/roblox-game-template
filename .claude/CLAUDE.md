# game-template

Roblox game synced to Studio with Azul. Single script architecture; UI is made with React (jsdotlua 17.x).

## Layout

`sync/` is Azul's live mirror of the Studio place. Studio is the source of truth.

Server (`ServerScriptService`):
- `Services` — game rules, one per feature. They check everything the client sends.
- `Repositories` — the only code that uses DataStores. They load and save; no game rules. Start before `Services`.

Client (`ReplicatedStorage/Client`):
- `Controllers` — one per feature. Handle input, send packets and give the UI its data. Never decide prices or rewards.
- `UI` — React. Only draws its props, never sends packets. `components` are shared pieces; each UI gets a folder in
  `features`.

Both sides (`ReplicatedStorage/Shared`):
- `Config` — prices, items and other settings.
- `Network` — packet definitions, one module per feature. Never define a packet anywhere else.
- `Modules` — other code both sides use.

Packages (`ReplicatedStorage/Packages`):
- Packet, ProfileStore, Signal, Trove — copied in by hand.
- `WallyPackages` — React and other Wally packages. Generated, never edit by hand. Require them with
  `ReplicatedStorage.Packages.WallyPackages.React`.

A request goes UI → Controller → Network → Service → PlayerRepository.

Services and controllers are ModuleScripts with optional `Init` (own setup only, can't wait for anything) and `Start`
(can wait and use other services). `ServerStartup` and `ClientStartup` run them. When one gets big, put its helper
modules inside it.

## Workflow

- Daily: open the place, run `azul` in this folder, then click Connect in the Azul Studio plugin.
- Adding/updating Wally packages: edit `wally.toml`, stop `azul` (Ctrl+C), then `npm run packages` and click
  Connect (twice: once for the push, once when the daemon restarts).

## Gotchas

- Only connect `azul` to this game's own place. It deletes local scripts that aren't in the connected place.
- `azul push` and the `azul` daemon both use port 8080, so they can't run at the same time.
- Never delete files under `sync/` while the daemon is running — it deletes them in Studio too.
- Push Wally packages with `--rojo`, or `require` breaks. `npm run packages` does this.
- Wally packages that are a single file (e.g. ProfileStore) push incorrectly. Copy those into `Packages` instead.
