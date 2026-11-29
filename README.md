<p align="center">
  <img src="docs/icon.png" width="160" alt="dimwit icon: a half-dimmed monitor wearing a dunce cap">
</p>

<h1 align="center">dimwit</h1>

<p align="center">A tiny macOS menu bar app that dims every screen you aren't using.</p>

It follows your focus first, so moving between windows with AltTab, Cmd-Tab, Cmd-` or window-manager hotkeys lights up whichever screen the focused window is on. It follows the mouse too: move the pointer onto another screen and that screen lights up alongside the focused one. The menu can instead make the mouse's screen take over, dimming the focused one.

## Why

I keep things like Slack and Linear inboxes open on my second screen so I can check them whenever I like, but a lit screen full of unread badges in the corner of my eye is a constant pull away from whatever I'm actually working on. I have a hunch this is why I feel more productive when working on my laptop only, but there's no denying that a widescreen has enjoyable moments. Dimming the second screen (laptop) to 85% black keeps it quiet, and parking the mouse on it is enough to light it back up for quick actions.

That's also why the main screen stays lit while the mouse is away: a scan only lasts a few seconds, and my main screen is mostly static stuff that isn't going to distract me in the meantime. Existing apps either dim windows rather than screens, change monitor brightness by hand, or bring a whole scripting runtime along for one job, so I wrote something small that does just this and costs close to nothing to leave running.

## Install

```sh
make install   # builds dimwit.app, copies it to ~/Applications and launches it
```

Then tick **Launch at login** in the menu bar item (a little screen wearing a dunce hat).

`make run` runs the bare binary from the terminal instead, which is handy while hacking on it. Launch at login only works from the `.app`.

## Use

The menu bar screen is half dark while dimming is on and empty when it's off.

<p align="center">
  <img src="docs/menubar.png" width="576" alt="Menu bar icon on light and dark menu bars: a screen wearing a dunce hat, half filled when on and empty when off">
</p>

| Control                           | What it does                                                                      |
| --------------------------------- | --------------------------------------------------------------------------------- |
| Menu → Dim inactive screens       | Turn dimming on or off (or use a hotkey, below)                                   |
| Menu → Follow mouse               | Turn off to make focus the only signal                                            |
| Menu → Mouse screen lights up too | Hovering another screen lights it alongside the focused window's screen (default) |
| Menu → Mouse screen takes over    | Hovering another screen lights it and dims the focused window's screen            |
| Menu → Dim level                  | 30%, 50%, 70% or 85% black (default 85%)                                          |

Settings persist in `defaults read dev.helse.dimwit` (or the bare binary's domain when run with `make run`).

### Hotkey with Raycast

dimwit has no built-in shortcut; it answers `dimwit://toggle`, `dimwit://on` and `dimwit://off` links instead, so any launcher can bind a key to them. For Raycast, add this repo's `raycast/` folder as a script directory (Settings → Extensions → **+** → Add Script Directory), then give **Toggle dimwit** a hotkey.

The script opens the link with `open -g`, which leaves your focus where it is. A plain `open` (or a Raycast quicklink) brings dimwit to the front and takes focus away from the window you were working in.

## How it stays light

- **No permissions.** The focused window comes from `CGWindowListCopyWindowInfo`: the frontmost app's topmost normal-layer window is its focused window, and window bounds don't need Accessibility or Screen Recording access.
- **One cheap poll.** Switching windows inside the same app (Cmd-`, most window hotkeys) sends no notification, so dimwit checks focus and the mouse four times a second with a timer tolerance that lets macOS batch the wakeups. App switches also trigger an immediate check. The poll stops while dimming is off.
- **No drawing.** Each screen gets one borderless black window that ignores the mouse and sits above everything, including the menu bar and full-screen apps. Dimming is just that window's alpha, faded by the window server.

With one screen connected it does nothing.
