# Roadmap

What is planned, roughly in order. Done items move to the [changelog](../CHANGELOG.md).

## Next

- **First real-printer test** (PM290C over Bluetooth): print characteristic, chunk size and pacing on real hardware.
- **Template editor**: make your own template from the same data the built-in ones use (masthead kind, fonts, section style, cover). Saved as JSON on the phone; shareable as a file.
- **Official weather alerts**: MeteoAlarm feeds (EUMETNET) for the region of the first place, in the headline rules. Check the data reuse terms first.
- **Killer sudoku**: cages with sums, generated with a uniqueness check.
- **More riddles**, in Italian and English; possibly a list shared by the office.

## Later

- **Crossword ("enigmistica")**: needs clue data under an open licence (Italian and English).
- **Chess: mate in two**, from an open puzzle database (Lichess, CC0).
- **Nonogram and kakuro**, with uniqueness checks.
- **Photo verification** of solved games (on the phone).
- **Photos and stickers**: quick prints of a dithered photo, labels.
- **Google and Microsoft accounts**: the app side is done, with rules for important mail; needs the OAuth client ids ([ACCOUNTS.md](ACCOUNTS.md)). University Microsoft 365 is out of scope (its calendar arrives through the phone's Calendar).
- **Other personal mailboxes (IMAP)**: an app password pasted once; no registration needed. POP3 is not suitable (no read or flagged state).
- **On-device language model** (where the phone has one) as an option for the headline; rules stay the default.
- **Notion and Obsidian** as sources.
- **Morning reminder**: an opt-in notification at a chosen time.
- **Distribution** without paid accounts: AltStore/SideStore on iOS, APK on Android.

## Paused

- **Discord** (sign-in, channel digests): the relay is ready in `relay/`; it needs an admin of the office server to add the bot.
