# Levels

DeepMind Lab comes with several levels, each designed to test specific mental
and cognitive abilities.

The levels are written in Lua. They can be instantiated with either the [Lua
API](/docs/developers/reference/lua_api.md) or
the [Python API](/docs/users/python_api.md).

Most levels have level-specific configuration options. There are also some
standard options, listed here.

Key                    | Default | Description
:--------------------- | :-----: | :----------
`episodeLengthSeconds` | 90      | An episode (one run with potentially many level restarts) ends after this many seconds.
`gadgetSelect`         | false   | Enables gadget selection. See [actions](/docs/users/actions.md)
`gadgetSwitch`         | false   | Enables gadget switching. See [actions](/docs/users/actions.md)
`allowHoldOutLevels`   | false   | Enables hold-out levels that have been decorated with test_only.
`logLevel`             | INFO    | Controls the verbosity of log messages. Must be one of NEVER, ERROR, WARNING, INFO, or any positive integer. See game_scripts/common/log.lua.

The levels that are shipped with DeepMind Lab can be found in
[game_scripts/levels](../game_scripts/levels).

## Delayed match

Run `bazel run :game -- -l delayed_match` to play. Follow the corridor
past two cues. Each is independently an apple or a lemon. At the junction,
take the strawberry if the cues matched, or the mushroom if they differed.
The two choices switch sides randomly. The episode seed determines both
cues and the placement of the choices.

Cue pickups give no reward. The first choice ends the episode with +1
for a correct answer or −1 for a mistake. Timing out gives 0. The default
limit is 60 seconds, configurable with `episodeLengthSeconds`.

The bends hide earlier cues. To evaluate visual memory, use pixel
observations and report accuracy and timeout rate separately. Guessing
on every trial gives 50% expected accuracy.
