# Roblox Rivals Game

A competitive PvP game built for Roblox using Lua. Players spawn and compete against rivals in an arena-based experience.

## Features

- **Player Spawning**: Players spawn at designated spawn points
- **Combat System**: Basic combat mechanics for engaging rivals
- **Team System**: Optional team-based gameplay
- **Leaderboard**: Track player stats and rankings
- **Game States**: Lobby, Active Game, and Results states

## Project Structure

```
roblox-rivals-game/
├── src/
│   ├── server/
│   │   ├── GameManager.lua
│   │   ├── PlayerManager.lua
│   │   └── CombatSystem.lua
│   ├── client/
│   │   ├── LocalPlayer.lua
│   │   └── UI.lua
│   └── shared/
│       ├── Constants.lua
│       └── Utils.lua
├── config/
│   └── GameConfig.lua
└── README.md
```

## Setup Instructions

1. Create a new Roblox game or open an existing one
2. Copy the Lua scripts into ServerScriptService and StarterPlayer
3. Configure game settings in `config/GameConfig.lua`
4. Customize maps, spawns, and gameplay balance to your needs

## Getting Started

See individual script files for documentation and implementation details.
