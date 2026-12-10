# PlayStation Icons for Trackmania

A small [Openplanet](https://openplanet.dev) plugin prototype for Trackmania (2020). It shows PlayStation button prompts when the game sees your DualSense as an XInput (Xbox) pad, as happens under Wine.

## Status

This is a **prototype written by an AI (Claude)** and tested on one setup: a DualSense over Bluetooth, Trackmania under Wine on macOS, Openplanet 1.29.14. The icons switched correctly in game. Rumble has not been confirmed with the plugin active.

- It is **unsigned**, so it only loads in Openplanet's **Developer** signature mode. That mode enables School Mode, which blocks leaderboard times and online play on most maps.
- It is **not submitted to the Openplanet website**: the [plugin terms](https://openplanet.dev/docs/plugin-tos) do not allow mostly AI-generated plugins.

## Install

1. Download this repository and put `info.toml` and `Main.as` in a folder named `PlayStationIcons` inside `C:\Users\<you>\OpenplanetNext\Plugins\`.
2. Start the game, open the Openplanet overlay (F3) and set the signature mode to **Developer**.
3. Switch back to **Regular** to set records or play online. The plugin is then unloaded.

The plugin has one setting, "Show PlayStation icons", to turn it on or off.

## How it works

The game keeps a `CInputScriptPad` object for each controller, and the UI uses its `Type` to choose the icons. The plugin:

1. asks Openplanet's reflection API for the memory offset of `Type`;
2. looks for pads of type `XBox` in `GetApp().InputPort.Script_Pads`;
3. checks that the memory matches what the game reports, and stops without writing if it does not;
4. writes `PlayStation` instead;
5. restores the original type when it is disabled or unloaded.

It does not write to inputs, bindings or rumble settings. All XInput pads are changed, including real Xbox controllers.

## License

[MIT](LICENSE)
