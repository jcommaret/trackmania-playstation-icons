// Shows PlayStation button prompts for a pad the game sees as an XInput (Xbox) pad.
// Fairly specific use case: mainly for macOS and Linux players running the game through Wine,
// which can present a PlayStation controller as an Xbox one. Tested on macOS only.
// Only the pad *type* reported to the UI is changed: inputs, bindings and rumble are untouched.

[Setting name="Show PlayStation icons"]
bool S_Enabled = true;

const uint XBOX = uint(CInputScriptPad::EPadType::XBox);
const uint PLAYSTATION = uint(CInputScriptPad::EPadType::PlayStation);

uint g_typeOffset = 0;     // 0 = unknown, the plugin then does nothing
int[] g_patchedIds;        // ControllerId of the pads we changed
uint g_writes = 0;         // how many times we had to write (the game may reset the value)

void Main()
{
	auto type = Reflection::GetType("CInputScriptPad");
	if (type is null) { warn("CInputScriptPad not found"); return; }

	auto member = type.GetMember("Type");
	if (member is null) { warn("CInputScriptPad.Type not found"); return; }

	uint offset = member.Offset;
	print("CInputScriptPad.Type offset = " + offset + ", class size = " + type.Size);

	// 0 / 0xFFFF mean "no direct memory offset"
	if (offset == 0 || offset == 0xFFFF || offset + 4 > type.Size) {
		warn("No usable offset for Type, nothing will be changed");
		return;
	}
	g_typeOffset = offset;

	// Diagnostics for the prototype
	uint lastWrites = 0;
	while (true) {
		sleep(10000);
		if (g_writes != lastWrites) {
			print("Writes so far: " + g_writes);
			lastWrites = g_writes;
		}
	}
}

void Update(float dt)
{
	if (g_typeOffset == 0) return;
	if (!S_Enabled) { Restore(); return; }

	auto port = GetApp().InputPort;
	if (port is null) return;

	for (uint i = 0; i < port.Script_Pads.Length; i++) {
		auto pad = port.Script_Pads[i];
		if (pad is null || uint(pad.Type) != XBOX) continue;

		// Never write unless memory matches what the game's own API reports
		if (Dev::GetOffsetUint32(pad, g_typeOffset) != XBOX) {
			warn("Memory does not match the pad type, plugin stopped");
			g_typeOffset = 0;
			return;
		}

		Dev::SetOffset(pad, g_typeOffset, PLAYSTATION);
		g_writes++;

		if (g_patchedIds.Find(pad.ControllerId) < 0) {
			g_patchedIds.InsertLast(pad.ControllerId);
			print("Pad " + pad.ControllerId + " (" + string(pad.ModelName) + "): type is now " + uint(pad.Type));
		}
	}
}

void Restore()
{
	if (g_typeOffset == 0 || g_patchedIds.Length == 0) return;

	auto port = GetApp().InputPort;
	if (port is null) return;

	for (uint i = 0; i < port.Script_Pads.Length; i++) {
		auto pad = port.Script_Pads[i];
		if (pad is null || g_patchedIds.Find(pad.ControllerId) < 0) continue;
		if (Dev::GetOffsetUint32(pad, g_typeOffset) == PLAYSTATION) {
			Dev::SetOffset(pad, g_typeOffset, XBOX);
		}
	}
	g_patchedIds.RemoveRange(0, g_patchedIds.Length);
	print("Original pad type restored");
}

void OnDisabled() { Restore(); }
void OnDestroyed() { Restore(); }
