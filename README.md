# Leave Me Alone

A small AddOn for **WoW: Forever** that puts a round button on your HUD to toggle automatic refusal of party invites.

| State | Icon | Behaviour |
|-------|------|-----------|
| **Accept party invites** (default) | icon ID `442272` | Party invites behave as usual. |
| **Deny party invites** | icon ID `132344` | Incoming party invites are declined automatically. |

Click the button to switch between the two states. The current state is remembered between sessions.

## Installation

1. Download or clone this repository.
2. Copy the `LeaveMeAlone` folder (the one containing `LeaveMeAlone.toc`) into your AddOns directory:

   ```
   <WoW: Forever>/Interface/AddOns/LeaveMeAlone/
   ```

3. Start the game (or `/reload` if it is already running) and make sure **LeaveMeAlone** is enabled in the AddOns menu.

## Usage

- **Click** the button to toggle between *Accept* and *Deny*.
- **Shift + drag** the button to move it. The position is saved.
- Hover the button to see the current state in a tooltip.

Slash commands (optional):

| Command | Effect |
|---------|--------|
| `/lma` | Toggle between accept and deny |
| `/lma accept` | Set to accept party invites |
| `/lma deny` | Set to deny party invites |
| `/lma reset` | Move the button back to its default position |

When a party invite is declined, a short message is printed in your chat frame.

## Notes

- The AddOn only reacts to the `PARTY_INVITE_REQUEST` event and calls the standard `DeclineGroup()` function, so it does not interfere with other invite handling.
- The TOC file declares `## Interface: 120001`. If the game reports the AddOn as "out of date", update that number to match your client build.

## Repository layout

```
LeaveMeAlone/
├── LeaveMeAlone.toc   # AddOn manifest
└── LeaveMeAlone.lua   # Button, state handling and invite logic
LICENSE                # MIT
README.md
```

## License

Released under the [MIT License](LICENSE).
