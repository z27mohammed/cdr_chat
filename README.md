# cdr_chat: free FiveM chat theme for Qbox, QBCore and ESX

A chat theme for the chat your FiveM server already has, plus the roleplay commands `/me`, `/do`, `/ooc` and `/announce`. Three looks, real right-to-left text for Arabic, no dependency.

<p><img src=".github/media/look-hud.jpg" width="49%" alt="FiveM chat theme in the look hud: dark plates, teal, round gauges"> <img src=".github/media/look-captions.jpg" width="49%" alt="FiveM chat theme in the look captions: black boxes behind the words"></p>
<p><img src=".github/media/look-notepad.jpg" width="49%" alt="FiveM chat theme in the look notepad: typed letters on a yellow pad"> <img src=".github/media/arabic.jpg" width="49%" alt="FiveM chat in Arabic, right to left"></p>

*UI renders: the real chat page on backgrounds we drew.*

> **v1.0.0, free.** Made by Cedar Scripts. Support, feedback and bug reports: https://discord.gg/N7MJxzhPAS

**[▶ Try it in your browser](https://z27mohammed.github.io/cedar-demos/chat/)**

- **Frameworks:** Qbox, QBCore, ESX (auto-detected), or none
- **Languages:** English, Italiano, العربية, Deutsch, Français, Español, Português (Brasil), Türkçe, Polski, Nederlands. Better wording? Tell us on [Discord](https://discord.gg/N7MJxzhPAS)
- **Dependencies:** none
- **License:** MIT, free

## Features
- **A theme, not a new chat.** FiveM's own `chat` keeps running. Every `chat:addMessage`, suggestion, template, mode and message hook of your other scripts goes on working
- **Three looks:** `hud` (matches our free HUD, [cdr_hud](https://github.com/z27mohammed/cdr_hud)), `captions` (like subtitles, no panel) and `notepad` (typed on a yellow pad)
- **Right to left, line by line:** Arabic, Persian and Hebrew lines run from the right, all others from the left, also while typing. Commands, names and numbers inside an Arabic line stay readable
- **Every kind of message has its own look:** chat, `/me`, `/do`, `/ooc`, announcement, system, error, join and leave. The "Missing arguments" line of qb-core, the `/ooc` of Qbox and QBCore, the wrong-argument line of ox_lib and the join and leave lines of the chat are recognised without any change
- **Roleplay commands on the server:** character name, distance, same routing bucket, length limit, pause between messages, cleaned text
- **Each player sets** size, place, background, time stamps and less motion, saved on his PC
- No loop on client or server, fonts are inside the script, 250 KB

## Install the FiveM chat theme
**[Download cdr_chat.zip](https://github.com/z27mohammed/cdr_chat/releases/latest/download/cdr_chat.zip)** and unpack it.

1. Drop `cdr_chat` in your resources and add to server.cfg, below your framework:
```cfg
ensure chat
ensure cdr_chat
add_ace group.admin cdr_chat.announce allow
```
2. Stop other chat themes, for example `qbx_chat_theme` or `esx_chat_theme`.
3. Language: `setr ox:locale "en"` (or `it`, `ar`, `de`, `fr`, `es`, `pt-br`, `tr`, `pl`, `nl`) in server.cfg. Without that line every player gets the language of his game.

## Choose a look
In `config.lua`: `Config.Look = 'hud'`, `'captions'` or `'notepad'`, then `restart cdr_chat`.

## Roleplay commands: /me, /do, /ooc, /announce
| Command | Who reads it |
|---|---|
| `/me text` | players within 20 metres |
| `/do text` | players within 20 metres |
| `/ooc text` | players within 20 metres, or everyone with `distance = false` |
| `/announce text` | everyone. Only with the ace `cdr_chat.announce` |
| `/chatlook` | shows the player's own settings and how to change them |

Each one can be renamed or switched off in `config.lua`.

**Qbox and QBCore bring their own `/me` and `/ooc`.** A command that another script has always belongs to that script, whichever starts first. The server console says so once, and players get no suggestion from us. When that script stops, the command is ours again. If you want ours, give them other names, or remove those two from your framework.

How it works: FiveM gives a command nobody has registered to the chat, and we answer there (`registerMessageHook`). So `/me` and the others work in the chat and in a player's F8 console, not in the server console.

### /chatlook
| | |
|---|---|
| `/chatlook size big` | `small`, `normal`, `big` |
| `/chatlook place bottom right` | `top`, `bottom`, `left`, `right`. Bottom is above the minimap |
| `/chatlook background 40` | 0 to 100 |
| `/chatlook time on` | time in front of every message |
| `/chatlook motion off` | nothing slides or fades |
| `/chatlook reset` | back to the values of the server |

## Config
| Setting | What it does |
|---|---|
| `Look` | the look for the whole server |
| `Locale` | `auto` or a fixed language |
| `Commands` | name, distance and ace of each command |
| `Names` | character name or FiveM name |
| `MaxLength`, `Cooldown` | characters per message, pause between two messages |
| `LookCommand`, `Defaults` | the settings command and the values before a player changes them |

## Make your own chat look
1. Copy one of the files in `theme/looks/`, for example `hud.css` to `mine.css`.
2. Set `Config.Look = 'mine'` and `restart cdr_chat`.
3. Colours and fonts are at the top of the file. `--cdr-tone` is `dark` for light text on dark and `light` for dark text on light: colours that other scripts send are adjusted to it. The classes of all message kinds are listed at the top of `theme/base.css`.

## For developers
Your normal `chat:addMessage` calls get the look without a change. To send one of our kinds, on the server:
```lua
-- target: player id, a list of ids, or -1. kind: 'me' | 'do' | 'ooc' | 'announce' | 'system' | 'error'
exports.cdr_chat:Send(source, 'system', nil, 'Your boat is ready.')
exports.cdr_chat:Send(-1, 'announce', nil, 'Storm at 21:00.')
exports.cdr_chat:Send({ 4, 9 }, 'me', 'Mara Voss', 'opens the gate')
-- true when at least one player got it. Players who have left are skipped
```
Name and text are cleaned like player text: no HTML, no colour codes, one line, up to 1,000 characters.

If you send player text with a `template` of your own, put it into `args`, never into the template. The chat escapes only `args`.

## Troubleshooting
- **The chat looks as before:** `chat` has to run, and the folder has to be started with `ensure cdr_chat`. The server console says when `chat` is missing.
- **Two looks at once, wrong colours:** another chat theme is running (`qbx_chat_theme`, `esx_chat_theme`). The server console names it.
- **You use another chat script that replaces `chat`:** a theme only works with FiveM's own chat.
- **"this chat is too old for our commands" in the console:** your `chat` has no `registerMessageHook`. Remove your own copy of `chat`, the one of the FiveM server has it. The looks work either way.
- **"config.lua: ..." in the console:** that entry cannot work and is left out, everything else runs.
- **`/me` or `/ooc` looks different or shows text over the head:** it belongs to your framework, see above.
- **A player sees nobody's `/me`:** distance needs OneSync, which all three frameworks use.
- **`/announce` says you are not allowed:** the `add_ace` line is missing, or your player is not in `group.admin`.

## What was tested
The `chat` that comes with the FiveM server, in its current version and in the one of FiveM for GTAV Enhanced: the real page of the chat with all three looks, ten languages and three screen sizes in a browser, and the server part on Qbox, QBCore, ESX and without a framework.

## Support
Discord: https://discord.gg/N7MJxzhPAS (#support, #bug-reports). English, Italiano, العربية.

## More from Cedar Scripts
**The HUD this chat was made to match, free:** [cdr_hud](https://github.com/z27mohammed/cdr_hud). **[Drive with it in your browser](https://z27mohammed.github.io/cedar-demos/hud/)**

**Want more of this on your server?** [HUD Pro](https://cedarscripts.gumroad.com/l/cdr-hud-pro) (€19.99): players move every element themselves. **[Try it](https://z27mohammed.github.io/cedar-demos/hud-pro/)** · [Cedar UI](https://cedarscripts.gumroad.com/l/cdr-ui) (€19.99): menus, dialogs, notifications and progress bars in one style. **[Try it](https://z27mohammed.github.io/cedar-demos/ui/)** · [Both together](https://cedarscripts.gumroad.com/l/cdr-interface-pack) for €29.99.

- **Free:** [cdr_chess](https://github.com/z27mohammed/cdr_chess), chess at a table, others can watch live. **[Play it in your browser](https://z27mohammed.github.io/cedar-demos/chess/)**
- **Free:** [cdr_boombox](https://github.com/z27mohammed/cdr_boombox), a boombox everybody nearby hears, with its own music. **[Hear it in your browser](https://z27mohammed.github.io/cedar-demos/boombox/)**
- **Free:** [cdr_pocket](https://github.com/z27mohammed/cdr_pocket), a phone game for LB Phone and sd-phone. **[Play it in your browser](https://z27mohammed.github.io/cedar-demos/pocket/)**
- **Free:** [cdr_skyline](https://github.com/z27mohammed/cdr_skyline), an arcade cabinet game with leaderboards. **[Play it in your browser](https://z27mohammed.github.io/cedar-demos/skyline/)**
- **Free:** [cdr_fireworks](https://github.com/z27mohammed/cdr_fireworks), firework show designer. **[Try it in your browser](https://z27mohammed.github.io/cedar-demos/fireworks/)**
- **Free:** [cdr_loading](https://github.com/z27mohammed/cdr_loading), a loading screen you can play. **[Play it in your browser](https://z27mohammed.github.io/cedar-demos/loading/)**
- **Free:** [cdr_deathscreen](https://github.com/z27mohammed/cdr_deathscreen), [cdr_busking](https://github.com/z27mohammed/cdr_busking)

**All demos on one road:** [scroll to drive past every script](https://z27mohammed.github.io/cedar-demos/).

Changelog: [CHANGELOG.md](CHANGELOG.md)

License: MIT. The fonts Figtree, Barlow Semi Condensed, Courier Prime, Vazirmatn, Cairo and Noto Naskh Arabic are under the SIL Open Font License, see `theme/fonts/`.
