# Roadmap

- [Networking](#networking)

## Networking

- [ ] ✨ Have GMs stream assets to users without requiring users to have assets locally
- [ ] 🛠️ Switch from high-level to low-level
    - [ ] Integrate custom packets (tokens, join requests, security, etc.)

## Users

- [ ] ✨ Account system
    - [ ] ✨ Username + user ID for creating whitelist[^1]

## UI / UX

- [ ] 🛠️ Implement asset manager GUI
    - [ ] Music, scenes, maps, etc.
    - [ ] Drag-and-drop for assets
- [ ] ✨ Implement Lobby/campaign password
- [ ] 🛠️ Update main menu
    - [ ] Settings, Quit menu
    - [ ] Provide better flow from a "splash-screen" to the lobby scene
- [ ] Dice rolling
    - [ ] Per-campaign dice log
    - [ ] Expression-parsing
- [ ] ✨ Tokens have their own right-click context menus[^2]
    - [ ] Scale, rotation, token image display
    - [ ] Bind to character sheets / statblocks
- [ ] 🛠️ Entire revisit of handout system
    - [ ] ✨ Collection of handouts (GMs) and what's been shared (players)
    - [ ] ✨ Controls for viewing and sharing
- [ ] New in-game tools
    - [ ] Measuring (straight-line distance, overlays)
- [ ] 🛠️ Character sheets[^3]
    - [ ] Refine schema
    - [ ] ✨ Save + Import/Export buttons
- [ ] Statblock viewer

## Systems

- [ ] ✨ Campaign manager
    - [ ] Whitelist system for accounts
- [ ] ✨ Character manager
    - [ ] Allow users to build characters based off a ruleset
    - [ ] Use pre-built characters for new campaigns[^4]
- [ ] ✨ Tool suite
    - [ ] Map prepper
        - [ ] Fog of war
        - [ ] Lighting systems (daytime, nighttime, light sources, etc.)
    - [ ] Layout builder[^5]
    - [ ] Facet creation
- [ ] ✨ Steam integration
- [ ] ✨ 3D integration[^6]

# Footnotes

[^1]: Based off of MAC address? Then each device can have an `aliases` field that specifies other Azurite IDs?
[^2]: Likely will replace many keybinds (TBD which ones)
[^3]: Ideally data-driven?
[^4]: Likely with HTML/CSS?
[^5]: If the ruleset used in character creation does not perfectly intersect with the campaign in question, deny the use for now. Graceful handling ("convert to ruleset", "use allowed values", etc.) can come later
[^6]: NOT a priority. More of a wish.