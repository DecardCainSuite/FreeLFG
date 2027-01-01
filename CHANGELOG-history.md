# Free LFG — changelog

Newest first. Each release's notes come from `CHANGELOG.md` at the time it was published.

## Free LFG 1.6.0

- **Class column**: the icon of the leader's class. The + beside its header shows the whole composition of each group or raid instead, one icon per class with its number. Click the header to sort by class.
- **Tooltip of a group**: its whole composition by class. "?" counts the members whose class the game does not give.
- **Column widths**: the room you take from a column goes to Comment, no longer to the next column.
- **Sort by up to three columns**, like the Raids tab of Free Guild: click a header to sort by it, Shift-click another to add it, right-click to take one out. Numbers show the order, and "Reset sort" gives back the game's own.
- **Find the classes you need**: type `mage or priest` in the filter, or `solo and (mage or priest)` for single players.

## Free LFG 1.5.1

- **New icon**: the whole Free suite has new icons, one object per addon in the same colours, easier to tell apart in the AddOns list and in Free Hub.

## Free LFG 1.5.0

- **{pvprank}**: a new wildcard for your messages, your current PvP rank from R0 to R14.
- **Two Msg messages**: one for battlegrounds, one for everything else (Options, Messages). Defaults: `{class} {pvprank} LFG {dungeon}` for battlegrounds, `{class} {level} LFG {dungeon}` for the rest. A message you wrote yourself is kept, for both.
- **Browse, category and activity**: a ticked activity comes back with its own category after a /reload or a login (Darkspear Islands could show up under Dungeons).
- **Column widths**: drag the border between two column headers to widen Comment or any other column. The widths are saved in your profile and come back after the window is resized (a smaller window narrows all the columns alike); double click a border for the original ones.
- **Clearer headers**: visible borders that light up under the mouse, an arrow and an orange line on the sorted column, a grey arrow on the ones you can sort.
- **`comment:` in the filter**: the game shows comments on screen but does not let addons read them, so this filter could never find a word. It no longer hides groups by mistake, the filter line says why, and it is gone from the help.

## Free LFG 1.4.3

- **Your own listing** is recognised by your full name (first name and surname), and a leader with the same first name is no longer taken for you.

## Free LFG 1.4.2

- **Drop-down lists in Free Hub**: clicking a line of an open list works again.

## Free LFG 1.4.1

- **Narrower options**: rows, tabs and the side list are tighter, so the options fit in a much smaller Free Hub window.

## Free LFG 1.4.0

- **Create tab, "List my group"**: no more action blocked by the game when a group is listed. The comment box is now the game's own, shown in the tab: type the comment there and the game sends it with the listing.
- **Create tab, same choices as the game's window**: play style (required by the game), voice chat, New player friendly, and your roles when you are alone.
- **Clear answers**: the tab says what is missing before sending (play style, comment, more than 16 activities, group already full) and whether the game accepted the listing.
- **Create tab**: the list of activities follows the height of the window; the mouse wheel shows the rest.

## Free LFG 1.3.1

- **Tooltips**: long unbroken words in wrapped tooltip lines can now break; text measurements that come back as secret values are treated as zero.
- **Whispers**: a whisper is refused with a clear message while the game locks chat, instead of failing silently.

## Free LFG 1.3.0

- **Whispers**: a leader whose name the game hides is no longer whispered to by mistake; a custom whisper the game does not open falls back to opening the chat box and setting the target by hand.
- **Messages**: colour codes and control characters are removed from the template, and it is cut at 255 bytes without splitting a letter.
- **Results read at once**: a search result is read as soon as it arrives instead of on the next frame.

## Free LFG 1.1.1

- **Profiles under your full name**: names have a space on this server and the game gave the first name only, so two characters with the same first name (Decard Exe, Decard Cainn) shared their profile. Each character is now known by its full name and takes over the profile it had (its own copy when it was its old personal profile).
- **Windows in combat**: the options window closes when a fight starts and opens again when it ends (open in a fight, it could not be closed and Escape only emptied it).
- **Create tab**: choose the category (Dungeons, Quests & Zones, Custom…) and "Activities at my level" or "All activities" as in Browse; Tick all / Clear, the number ticked, activities in as many columns as the window allows.

## Free LFG 1.1.0

- **Channels tab**: the group searches posted in chat channels ("LFM DM need heal") in a table: age, channel, who, dungeon, roles asked, message, with Msg / Custom to answer (names with a space work). One line per poster, kept 15 minutes; filter box and Clear list.
- **Create tab**: list your own group in the group finder: tick the activities, write a comment, List my group; Remove listing takes it down. `/flfg api` prints the group finder functions of this client (if the game does not accept the listing).
- **Options › Channel posts**: the channels listened to (all public channels by default), the words of a group search, the short names of each dungeon (dm, vc, sfk, sm, cath…), only posts naming a known dungeon, how long they stay.

## Free LFG 1.0.21

- **Options tab**: a side list (window and text, messages, game and minimap, columns and filters, profiles), one column, every control aligned. Profiles moved into it.
- Profiles: a character whose realm the game never gives (seen on this server) keeps its own profile.
- Next to the Msg / Custom / Invite buttons, the table now shows when you last whispered that leader: "42s ago", then "3m 07s ago", "14m ago", "1h05 ago". It counts Msg and any whisper you send yourself (Custom included), ticks every second, and is kept across /reload for 3 hours.
- The group tooltip shows the same line ("Already whispered ... ago") under your message.
- New filter counters by class: `rogue >= 1`, `priest = 0`, `mages >= 2` (warrior, paladin, hunter, rogue, priest, shaman, mage, warlock, druid; the plural works too). They count the members the game describes, leader included; `unknown` counts the members whose class the game did not give.
- The "?" next to the filter box opens a new syntax sheet in the style of the group tooltip: roles and open slots, group values, classes in their colours, operators, ranges, text fields and ready-made examples.

## Free LFG 1.1.0

- **Channels tab**: the group searches posted in chat channels ("LFM DM need heal") in a table: age, channel, who, dungeon, roles asked, message, with Msg / Custom to answer (names with a space work). One line per poster, kept 15 minutes; filter box and Clear list.
- **Create tab**: list your own group in the group finder: tick the activities, write a comment, List my group; Remove listing takes it down. `/flfg api` prints the group finder functions of this client (if the game does not accept the listing).
- **Options › Channel posts**: the channels listened to (all public channels by default), the words of a group search, the short names of each dungeon (dm, vc, sfk, sm, cath…), only posts naming a known dungeon, how long they stay.

## Free LFG 1.0.21

- **Options tab**: a side list (window and text, messages, game and minimap, columns and filters, profiles), one column, every control aligned. Profiles moved into it.
- Profiles: a character whose realm the game never gives (seen on this server) keeps its own profile.
- Next to the Msg / Custom / Invite buttons, the table now shows when you last whispered that leader: "42s ago", then "3m 07s ago", "14m ago", "1h05 ago". It counts Msg and any whisper you send yourself (Custom included), ticks every second, and is kept across /reload for 3 hours.
- The group tooltip shows the same line ("Already whispered ... ago") under your message.
- New filter counters by class: `rogue >= 1`, `priest = 0`, `mages >= 2` (warrior, paladin, hunter, rogue, priest, shaman, mage, warlock, druid; the plural works too). They count the members the game describes, leader included; `unknown` counts the members whose class the game did not give.
- The "?" next to the filter box opens a new syntax sheet in the style of the group tooltip: roles and open slots, group values, classes in their colours, operators, ranges, text fields and ready-made examples.

## Free LFG 1.0.21

- **Options tab**: a side list (window and text, messages, game and minimap, columns and filters, profiles), one column, every control aligned. Profiles moved into it.
- Profiles: a character whose realm the game never gives (seen on this server) keeps its own profile.
- Next to the Msg / Custom / Invite buttons, the table now shows when you last whispered that leader: "42s ago", then "3m 07s ago", "14m ago", "1h05 ago". It counts Msg and any whisper you send yourself (Custom included), ticks every second, and is kept across /reload for 3 hours.
- The group tooltip shows the same line ("Already whispered ... ago") under your message.
- New filter counters by class: `rogue >= 1`, `priest = 0`, `mages >= 2` (warrior, paladin, hunter, rogue, priest, shaman, mage, warlock, druid; the plural works too). They count the members the game describes, leader included; `unknown` counts the members whose class the game did not give.
- The "?" next to the filter box opens a new syntax sheet in the style of the group tooltip: roles and open slots, group values, classes in their colours, operators, ranges, text fields and ready-made examples.

## Free LFG 1.0.20

- Group tooltip: the members no longer disappear when the game does not answer again on hover. Free LFG keeps the members it read with the search results, and shows any member still unknown as "member" under its role, next to the open slots.
- The tooltip redraws itself when the game sends new details while it is open.
- New `/flfg members` command: lists the member data the game left incomplete (helps with bug reports).

## Free LFG 1.0.19

- "Searching..." no longer stays in the footer once the results are in.
- Changing the category clears the results of the previous one until you press Refresh.
- The Custom message preview no longer shows a `/w` command (names with a space are always handled by the game's whisper box).

## Free LFG 1.0.18

- First release: the group finder as a compact, sortable table, live filters, one-click whisper from a template, **Custom** message start, invite for solo players, detailed tooltip with members and roles.

