// Resize and centre an app's front window on the screen it's on, below
// SketchyBar, like the Arch scratchpad scripts (resize + move
// position). Usage: osascript -l JavaScript center.js <bundle-id>
ObjC.import('AppKit');

const BAR = 32;          // SketchyBar height (it replaces the hidden menu bar)
const FRACTION = 0.8;    // of the usable width/height
const MAX_W = 1600, MAX_H = 1000;

function run(argv) {
  const se = Application('System Events');
  const procs = se.applicationProcesses.whose({ bundleIdentifier: argv[0] });
  if (procs.length === 0 || procs[0].windows.length === 0) return;
  const win = procs[0].windows[0];

  // Pick the screen holding the window's centre (top-left coordinates).
  const [wx, wy] = win.position(), [ww, wh] = win.size();
  const cx = wx + ww / 2, cy = wy + wh / 2;
  const screens = $.NSScreen.screens, primaryH = screens.objectAtIndex(0).frame.size.height;
  let best = $.NSScreen.mainScreen;
  for (let i = 0; i < screens.count; i++) {
    const f = screens.objectAtIndex(i).frame;
    const top = primaryH - (f.origin.y + f.size.height);
    if (cx >= f.origin.x && cx < f.origin.x + f.size.width && cy >= top && cy < top + f.size.height) {
      best = screens.objectAtIndex(i);
    }
  }

  const f = best.frame, v = best.visibleFrame;
  const left = v.origin.x;
  const screenTop = primaryH - (f.origin.y + f.size.height);
  // macOS reserves the notch strip even with the menu bar hidden; the bar sits
  // in it there, and needs its own BAR on displays without a notch.
  const inset = (f.origin.y + f.size.height) - (v.origin.y + v.size.height);
  const top = screenTop + Math.max(inset, BAR);
  const W = v.size.width, H = v.size.height - (Math.max(inset, BAR) - inset);
  const w = Math.round(Math.min(W * FRACTION, MAX_W));
  const h = Math.round(Math.min(H * FRACTION, MAX_H));
  const x = Math.round(left + (W - w) / 2), y = Math.round(top + (H - h) / 2);
  // AeroSpace may still be resizing a window it just floated, so re-apply
  // until the size and position stick (up to ~1.5s).
  for (let i = 0; i < 10; i++) {
    win.size = [w, h];
    win.position = [x, y];
    delay(0.15);
    const [sw, sh] = win.size(), [px, py] = win.position();
    if (Math.abs(sw - w) <= 2 && Math.abs(sh - h) <= 2 && Math.abs(px - x) <= 2 && Math.abs(py - y) <= 2) return;
  }
}
