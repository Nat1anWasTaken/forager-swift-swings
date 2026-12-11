// Swift Swings
// Lets spam clicking actually speed up mining/attacking, with a floor on the interval.
//
// Forager gates each swing behind a cooldown on the player (atkCd). Holding the mouse
// keeps the normal rate. With this mod, every fresh left click clears that cooldown, so
// clicking faster swings faster, but never more often than once every msMinMs ms
// (default 40 ms, rounded up to whole 60 fps frames).
//
// We run in OnStepBegin, before the player's own step, so the click lands on a cleared
// cooldown in the same frame.
//
// In-game commands (press t to open the console):
//   /msinterval <ms>  minimum time between click swings (16-1000, default 40)
//   /mstoggle         turn the mod on or off
//   /msdebug          print the player's swing variables on every click (to verify behavior)
//   /msstatus         print current settings

#define Main
// ---- Defaults: values reset to these on recompile / game restart ----
global.msMinMs   = 40;   // minimum ms between click swings
global.msEnabled = true;
global.msDebug   = false;

global.msFrame     = 0;
global.msLastFrame = -100000;
global.msResets    = 0;
global.msClicks    = 0;
MsUpdateFrames();

CommandCreate("msinterval", false, ScriptWrap(MsCmdInterval), "ms");
CommandCreate("mstoggle", false, ScriptWrap(MsCmdToggle));
CommandCreate("msdebug", false, ScriptWrap(MsCmdDebug));
CommandCreate("msstatus", false, ScriptWrap(MsCmdStatus));

Trace("[Swift Swings] loaded");
MsPrintStatus();

#define OnStepBegin
global.msFrame += 1;
if (!global.msEnabled) exit;
if (!instance_exists(objPlayer)) exit;
if (instance_exists(parMenu)) exit;
if (!mouse_check_button_pressed(mb_left)) exit;

global.msClicks += 1;
if (global.msDebug) MsDebugTrace("click");

if (global.msFrame - global.msLastFrame < global.msMinFrames) exit;
global.msLastFrame = global.msFrame;

with (objPlayer) {
	if (bool("atkCd" in self)) {
		if (atkCd > 0) {
			atkCd = 0;
			global.msResets += 1;
		}
	}
}

#define MsUpdateFrames
// Convert the ms floor into whole frames, rounding up so we never go below it.
global.msMinFrames = max(1, ceil(global.msMinMs * 60 / 1000)); // Forager runs at a fixed 60 fps

#define MsDebugTrace(tag)
// Prints whichever of these swing-related variables exist on the player.
var _s = "[Swift Swings] " + tag + " f" + string(global.msFrame) + ":";
with (objPlayer) {
	if (bool("atkCd" in self)) _s += " atkCd=" + string(atkCd);
	if (bool("atkSpd" in self)) _s += " atkSpd=" + string(atkSpd);
	if (bool("attackDelay" in self)) _s += " attackDelay=" + string(attackDelay);
	if (bool("attackCharge" in self)) _s += " attackCharge=" + string(attackCharge);
	if (bool("swingAnim" in self)) _s += " swingAnim=" + string(swingAnim);
	if (bool("toSwing" in self)) _s += " toSwing=" + string(toSwing);
	if (bool("toolSwing" in self)) _s += " toolSwing=" + string(toolSwing);
	if (bool("canAttack" in self)) _s += " canAttack=" + string(canAttack);
	if (bool("singleClickAttack" in self)) _s += " singleClickAttack=" + string(singleClickAttack);
}
Trace(_s);

#define MsPrintStatus
var _state = "on";
if (!global.msEnabled) _state = "off";
var _dbg = "off";
if (global.msDebug) _dbg = "on";
Trace("[Swift Swings] " + _state + ", min interval " + string(global.msMinMs) + " ms ("
	+ string(global.msMinFrames) + " frames), debug " + _dbg + " | clicks "
	+ string(global.msClicks) + ", cooldowns cleared " + string(global.msResets));

#define MsCmdInterval(args)
if (is_array(args)) {
	if (array_length(args) >= 1) {
		var _d = string_digits(string(args[0]));
		if (string_length(_d) > 0) {
			global.msMinMs = clamp(real(_d), 16, 1000);
			MsUpdateFrames();
		}
	}
}
MsPrintStatus();

#define MsCmdToggle(args)
global.msEnabled = !global.msEnabled;
MsPrintStatus();

#define MsCmdDebug(args)
global.msDebug = !global.msDebug;
MsPrintStatus();
if (global.msDebug) MsDebugTrace("now");

#define MsCmdStatus(args)
MsPrintStatus();
