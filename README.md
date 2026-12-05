# How this project works

- [Structure](#structure)
- [Adding a feature](#adding-a-feature)
- [Working on the game](#working-on-the-game)
- [Publishing](#publishing)
- [Setting up a new computer](#setting-up-a-new-computer)

## Structure

The shop and vehicle files below are examples. They show where things go and don't exist in the project.

```
ServerScriptService
├─ ServerStartup                 starts everything in Repositories, then Services
├─ Repositories                  the only code that uses DataStores
│  └─ PlayerRepository           loads and saves player data
└─ Services                      game rules, one per feature
   ├─ ShopService                checks the player can afford an item, then sells it
   └─ VehicleService             spawns vehicles
      ├─ Vehicle                 what every vehicle can do
      ├─ Car                     what only cars do
      └─ Boat                    what only boats do

ReplicatedStorage
├─ Client                        only runs on the player's computer
│  ├─ Controllers                one per feature
│  │  ├─ ShopController          opens the shop and asks the server to buy things
│  │  └─ VehicleController       driving input, camera and engine sounds
│  └─ UI                         React, only draws what it's given
│     ├─ createScreen            makes a ScreenGui to draw in
│     ├─ components              pieces used by several UIs
│     │  └─ Button
│     └─ features                one folder per UI
│        └─ Shop
│           ├─ Shop              the whole screen
│           └─ ShopItem          one item in the list
├─ Shared                        used by the server and the client
│  ├─ Config                     settings and numbers
│  │  ├─ ShopItems               names and prices
│  │  └─ Vehicles                speed, price and class of each vehicle
│  ├─ Network                    packets: what the client and server can send each other
│  │  └─ ShopNetwork
│  └─ Modules                    other code both sides use
│     ├─ startServices           runs each service's Init, then Start
│     └─ formatNumber            1500 -> "1.5K"
└─ Packages                      code by other people
   ├─ Packet, ProfileStore,      copied in by hand
   │  Signal, Trove
   └─ WallyPackages              installed by Wally: React. Don't edit these.

StarterPlayer
└─ StarterPlayerScripts
   └─ ClientStartup              starts everything in Controllers
```

### Where does my code go?

| It... | Put it in |
|---|---|
| decides something a cheater would want to change | `Services` |
| loads or saves data | `Repositories` |
| reacts to the player's input, or asks the server for something | `Client/Controllers` |
| draws something on screen | `Client/UI` |
| is a price, name or other setting | `Shared/Config` |
| describes a message between client and server | `Shared/Network` |
| is a helper both sides need | `Shared/Modules` |

If only one service uses a module, put it inside that service, like `Car` in `VehicleService`.

## Adding a feature

Buying an item goes through the layers in this order, and the answer comes back the same way:

```
Shop (UI) -> ShopController -> ShopNetwork -> ShopService -> PlayerRepository
```

1. **Config:** add the items and prices.
2. **Network:** add the packets.
3. **Service:** write the rules. Never trust what the client sends: look up the price on the server.
4. **Controller:** send the packets and give the UI its data.
5. **UI:** draw it.

To save something new for players, add it to `TEMPLATE` in `PlayerRepository`.

Services and controllers can have two functions, and both are optional:

- `Init` sets up the service itself. It can't wait for anything (`WaitForChild`, `task.wait`).
- `Start` runs after every `Init`, so it can wait and use other services.

## Working on the game

1. Open the place (the `.rbxl` file, or the published game) in Studio.
2. Run `azul` in this folder. If Studio doesn't connect by itself, click **Connect** in the Azul plugin.
3. Edit scripts in VS Code or Studio. They sync both ways.
4. Save in Studio with Ctrl+S. Azul doesn't save the place.

> **Only run `azul` while this game's own place is open in Studio.** It deletes local scripts that aren't in the
> connected place.

**Adding a Wally package:** add it to `wally.toml`, stop `azul` with Ctrl+C, then run `npm run packages`.

**Making a new game:** double-click `new-game.cmd` in the `GameTemplate` folder.

## Publishing

**The first time**

1. In Studio, choose **File > Publish**, fill in the game's details and click **Save**. Only you and people with
   access can play it for now.
2. Play it on Roblox to check that data saves. Playtests in Studio use temporary data.
3. To let everyone play, choose **File > Publish** again, click **Continue** and answer the content question. Roblox
   requires an age check first, and has extra requirements for reaching players under 16.

**Updates**

1. Playtest in Studio, then choose **File > Publish**.
2. Servers that are already running keep the old version. To update them, open the game in the
   [Creator Dashboard](https://create.roblox.com/dashboard/creations), go to **Configurations > Server management**,
   and restart only the servers with outdated versions.

More: [publishing](https://create.roblox.com/docs/production/publishing/publish-games-and-places),
[updates](https://create.roblox.com/docs/projects/update-games)

## Setting up a new computer

1. Install [Node.js](https://nodejs.org) and [Rokit](https://github.com/rojo-rbx/rokit).
2. Run `npm install -g azul-sync`.
3. Run `rokit install` in this folder.
4. Install the Azul plugin in Studio.
