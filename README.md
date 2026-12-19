---
title: README
type: note
permalink: azurite-vtt/readme
---

# Azurite VTT

A custom-built, open source VTT

## Branches
The main branch of Azurite is unfinished, and is not the version of the project featured in Releases.
To access the current, in-development repository, switch to the bentrow branch (maintained by Dawn2Dusk).
The feat/chisel branch is an experimental branch for the development of Facets/UGC support (maintained by Ailment).



# Bentrow Instructions
## Installing

Download the proper package from the Releases page.
Extract this folder so that you see the following:
```
Azurite
├── assets
├── schemas
├── azurite.exe (or other executable)
└── manifest.json
```

### Importing Assets

Imported assets must be uploaded to their correct location inside the assets folder. To ensure Azurite opens them, their instance in manifest.json must also be set to 'true'.

## Controls
### GM ONLY
#### Scene Select
- Numbers: 0-9 (Hold Shift to change the scene for all Users)

#### Music Select
- Number: Control/Alt + 0-9

#### Tokens (keyboard)
- Shift + G: Lock Tokens
- Shift + P: Create Player Token
- Control + P: Create NPC Token
- Alt + P: Create Marker
- P + G: Create All Player Tokens
#### Tokens (mouse)
- Control + Left-Click: Clone Token
- Right-Click: Next Token Sprite
- Shift + Right-Click: Toggle Visibility
- Control + Right-Click: Delete Token
- Alt + Right-Click: Toggle Light

#### General
- F: Light (Hold Control to activate light for all Users)
- H: Handouts (Hold Shift to toggle for all Users)

### ALL USERS
- Left-Click + Drag: Move token. Release to let go
- Shift + L-Click: Claim ownership of a Player token
- Tab: Toggle Menu
- WASD: Movement (Shift to go faster)
- Q (hold): Pointer
- Slider: Volume Slider
