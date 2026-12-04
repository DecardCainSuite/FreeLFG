## Free LFG 1.1.1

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
