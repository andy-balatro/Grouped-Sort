# Grouped Sort

A [Lovely](https://github.com/ethangreen-dev/lovely-injector) mod for Balatro that keeps the same cards together when the hand is sorted. It doesn't need Steamodded.

The game sorts by rank and suit, then by the order the cards were made in, so a Red Seal Steel King and a Red Seal Gold King of the same suit can end up in any order. With this mod, cards of the same rank and suit are grouped by enhancement, seal and edition:

```
K♠ Steel, Red Seal, +15 chips
K♠ Steel, Red Seal
K♠ Gold, Red Seal
K♠ Gold
K♥ Steel, Red Seal
K♥ (plain)
```

- It works for both the **Rank** and **Suit** buttons, and for the sorting after each draw.
- A card that changed suit (Sigil, a Star, ...) groups with the cards of its new suit. The game otherwise keeps it apart by the suit it started in.
- Cards with an enhancement, seal or edition come before plain ones. Groups follow the game's own order (the one in the collection), except seals: Red, Gold, Blue, then Purple.
- In each group, the cards with the most chips from Hiker go first.
- A **Chips/Seals** button sits after the Rank and Suit buttons and shows the mode clicking it switches to. **Seals** groups as above. **Chips** puts the cards with the most Hiker chips first, whatever their seal and enhancement (rank and suit still come first). The mode is saved with the settings.
- **Seals before enhancements** (off by default) splits by seal first instead: all Red Seal Kings of a suit together, Steel then Gold, then the Blue Seal ones.

Both settings are on the **Grouped Sort** page of the game's settings (Options → Settings → **Andy's Mods**, the tab Andy's mods share), and saved in `config/grouped-sort.jkr` in the game's save folder.

The mod replaces how the hand sorts by rank and by suit, so other mods that change that may not work with it.

## Install

1. Install Lovely: download `lovely-x86_64-pc-windows-msvc.zip` from the [Lovely releases](https://github.com/ethangreen-dev/lovely-injector/releases) and copy `version.dll` into the Balatro game directory (Steam → Balatro → Manage → Browse local files).
2. Download `Grouped-Sort.zip` from the [latest release](https://github.com/andy-balatro/Grouped-Sort/releases/latest) and extract it into `%AppData%\Balatro\Mods`, so you get `Mods\Grouped-Sort\lovely.toml`.

## Development

Link the repo into the mods folder so edits apply on the next game launch (PowerShell, from this repo):

```powershell
New-Item -ItemType Junction -Path "$env:APPDATA\Balatro\Mods\Grouped-Sort" -Target "$PWD"
```

To check what got injected, look at `%AppData%\Balatro\Mods\lovely\dump\main.lua`. Errors go to `Mods\lovely\log`.
