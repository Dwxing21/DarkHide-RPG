# DARKHIDE for Kindle browsers

This is a small, text-only browser edition for e-ink displays. It uses
black-and-white styling, large touch targets, a fixed viewport with no page
scrolling, and no image assets or timed animation. Combat keeps only the latest
three log lines visible. The prologue is split into short pages. Chapter 1 has six regular 10-wave
dungeons and a boss-only seventh dungeon. Chapter 2 has seven regular 10-wave
dungeons featuring Organic Mass enemies, then a boss-only eighth dungeon.
Chapter 2's boss is Pantina, the all-seeing god. Both bosses' supplied lore
appears on their post-battle scrolls. Chapter 1's optional boss reveal uses four
tap-advanced ASCII frames rather than timed animation, avoiding continuous
e-ink refreshes. It is a browser game, not a native Kindle or jailbreak app.
The town and store also include a Status menu for viewing character stats and
switching owned weapons and armor. Armor can be purchased and reduces incoming
damage; the equipment data can be extended for cosmetic armor customization
later. **Save & Exit to Title** saves the current state before returning to the
title screen.

## Play offline on a Kindle

The game is a single HTML file with its CSS and JavaScript embedded. It uses no
remote fonts, images, libraries, or game server.

1. Connect the Kindle to your computer with USB.
2. Create `documents/DARKHIDE` on the Kindle and copy `index.html` into it.
3. Eject the Kindle safely.
4. If the Kindle browser allows local files, open:

   `file:///mnt/us/documents/DARKHIDE/index.html`

Once the local file opens, the game works without Wi-Fi or internet. Kindle
browser support for local HTML files and saved browser data varies by
firmware, so test both on the device. If local-file access is blocked, the
browser cannot launch this offline copy; a Kindle-specific app launcher would
be needed instead.

Manual saves use the browser's local storage. They stay on that Kindle and
browser profile, and do not sync with the Godot game or other devices. If the
browser blocks local storage, the game will warn you that saving is
unavailable. The file also opens in a desktop browser at `kindle/index.html`.
