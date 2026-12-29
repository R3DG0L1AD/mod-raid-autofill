# mod-raid-autofill

An AzerothCore Eluna (`mod-ale`) Lua script that fills dungeon and raid groups with `mod-playerbots` roster bots by role (tanks, healers, then DPS) matching the group leader's faction.

## Requirements

- [AzerothCore](https://github.com/azerothcore/azerothcore-wotlk) 3.3.5a
- [mod-ale](https://github.com/azerothcore/mod-ale) (Eluna Lua Engine)
- [mod-playerbots](https://github.com/mod-playerbots/mod-playerbots)

## Installation

1. Configure `ROSTER_CONFIG.ACCOUNT_MIN` / `ROSTER_CONFIG.ACCOUNT_MAX` and the `HORDE` / `ALLIANCE` bot character rosters at the top of `lua_scripts/raid_autofill.lua` to match your server's dedicated playerbot accounts.
2. Copy `lua_scripts/raid_autofill.lua` into your server's `lua_scripts/` directory.
3. Run `.reload ale` in-game or restart `worldserver`.

## Commands

- `.fill [5|10|20|25|40]` or `.raidfill [5|10|20|25|40]` - fill your group to the requested size.
- `.raidfill on|off` - toggle automatic fill on instance entry (when `AUTO_ON_ENTRY` is enabled).
- `.raidfill status` - show current autofill state.
- `.raidfill gear` - gear up roster bots in the group.
- `.raidfill clear` - dismiss roster bots from the group.
- `.raidfill setup horde|alliance` (GM) - run initial epic/spec/BiS gear setup for the faction roster.

## License

MIT - see [LICENSE](LICENSE).