# DARKHIDE for Kindle browsers

This is a small, text-only browser edition for e-ink displays. It offers
switchable light and dark monochrome themes, large touch targets, a fixed
viewport with no page scrolling, and no image assets or timed animation.
Combat keeps only the latest three log lines visible. Chapter 1 has six
regular 10-wave dungeons and a separate boss-only seventh dungeon. Chapter 2
has seven Organic Mass dungeons with 10 waves each, followed by Pantina in the
boss-only eighth dungeon. Both bosses' lore appears on readable post-battle
scrolls. Chapter 1's optional boss reveal uses four tap-advanced ASCII frames
rather than timed animation, avoiding continuous e-ink refreshes.

The town and store include status/equipment menus, purchasable weapons and
armor, and armor-based damage reduction. **Save & Exit to Title** saves before
returning to the title. In town, open the admin console with F5 or its touch
button; commands include `help`, `heal`, `gold`, `level`, and `unlock`.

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
