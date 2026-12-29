---
name: roblox-ui
description: "Design or fix Roblox UI: HUD, menus, shop, prompts, icons, dialogs, loading screen, phone, PC and controller layout. Use for overlapping, off-center, too small, cluttered or ugly screens and for every new screen."
---
# Make a screen
Page: `docs/playbook/08-UI.md`. Look: `docs/DESIGN.md`. Screenshots to follow, or a ready style: `docs/playbook/39-GUI-STYLES.md`.

1. **Question**: what is the one thing the player does here? Remove what doesn't help it.
2. **Sketch** as a picture for a new or big screen: a quick mockup in Studio or HTML. Owner's yes. Small fixes: go.
3. **Gate**: which focus is it, what may stay visible beside it (`Stage`)?
   A window: HUD hidden, game behind blurred and darker, header with icon, at most four cards in a row, big buttons in the card.
4. **Build** with the UI library this game already has. Plain Instances: `Kit/Ui`, `Kit/Device`, `Kit/Icon` (in adopted games under `tools/client/`). Rows by `UIListLayout`, anchors 0.5, 0.5, one scale per device.
5. **States**: empty, normal, too poor, owned, locked, loading, huge numbers, long names.
6. **Feedback**: hover, press, sound, open and close motion, result of the action. Getting something goes through one system (`Moments`).
7. **Measure**: icon center against badge center under 1 px, everything inside its frame and inside the screen. Print the numbers.
   Phone: `UiCheck.report(PlayerGui)` in the device emulator, for each window.
8. **Pictures** at 1920x1080, 1366x768, 844x390, 667x375. Look at each. Then touch, mouse, controller, for every button on the HUD too.
9. Fix what looks cheap: `docs/playbook/02-ANTIRULES.md`.
   Icons unclear at button size? "Icons drawn from code" in `docs/playbook/08-UI.md`. There is a reference? Measure it first, the section below that one.
10. The same fault elsewhere? Search and fix all.

The UI never computes a price or reward, it shows what the server says.

<!-- nekokit -->
<!-- /\_/\ ( o.o ) NekoKit, github.com/zielonyxiom/NekoKit -->
