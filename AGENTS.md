# dimwit

A menu bar app that dims the screens Brodie isn't using. `README.md` covers what it does and why; lightness is the point, so a change that adds idle CPU, memory or permissions needs a reason Brodie has agreed to.

## Working here

Work directly on `master` in this checkout, which overrides the usual worktree rule. Brodie runs the installed app all day, so every change ends with it committed and installed:

1. Build with `swift build -c release`, with zero errors or warnings.
2. Run `make install`, which replaces the running copy in `~/Applications` and relaunches it.
3. Run `swift scripts/check.swift` with dimwit running. It briefly moves the mouse onto each other screen and back, printing each overlay's dim level, so confirm the output matches the behaviour the change intends. Changes to focus tracking also need a focus switch tested, such as activating an app whose window is on the other screen.
4. Commit the change as its own small commit. Never push.

A change is done when the installed app shows the new behaviour in step 3 and `git status` is clean.

## Gotchas

- Testing settings through `defaults write dev.helse.dimwit` saves an explicit value that overrides the registered defaults in `Dimmer.swift`, so `defaults delete dev.helse.dimwit <key>` each key you wrote once you're done.
- The check script and dimwit need at least two displays to show any dimming. With one screen connected, dimwit deliberately does nothing.
