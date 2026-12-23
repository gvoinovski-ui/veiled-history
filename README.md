# Veiled History

Flutter mystery game for Android and iOS. Run `flutter pub get`, `flutter test`, then `flutter run` with an Android or iOS target. The application reads assets/chapters.json offline. The catalog contains editorial pitches. Verify each against historical sources before writing the final case and licensing illustrations. All 350 chapters are playable. The first is hand-authored, and later cases combine eight puzzle templates using their own notes, titles and terms. The 1,575 total stages include repeated mechanics. The shorter reports are editorial drafts pending fact-checking. Tap the compass to choose an era or the book to find a specific chapter. The journal and completed stages persist locally. Unfinished moves reset when leaving a puzzle.

Keep IDs permanent. Chapters appear in file order. Insert new records chronologically and use negative years for BCE. Dates anchor the event, discovery, or disclosure. Some dates are approximate. Classifications apply to the central claim only. Each case reserves four or five puzzles. Run `python3 catalog.py` to regenerate the reading copy.

## Chapter 01 • Göbekli Tepe

Restore Pillar 43, unscramble its nickname, sort word cards into evidence trays and distinguish visible traces from proposed motives. The cards and notes are fictional teaching materials. The historical setting is described by [UNESCO](https://whc.unesco.org/en/list/1572/) and [the excavation team](https://www.dainst.blog/the-tepe-telegrams/).

## Photograph licenses

- [Göbekli Tepe, Urfa](https://commons.wikimedia.org/wiki/File:Göbekli_Tepe,_Urfa.jpg) by Teomancimit. The resized site.jpg retains [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).
- [Vulture Stone](https://commons.wikimedia.org/wiki/File:Vulture_Stone,_Gobekli_Tepe,_Sanliurfa,_South-east_Anatolia,_Turkey_(cropped).jpg) by Sue Fleckney. The square crop stone.jpg and its tiles retain [CC BY-SA 2.0](https://creativecommons.org/licenses/by-sa/2.0/).

## New case data

Use a unique permanent id, four or five puzzleSlots, a short historical note, a focus word taken exactly from that note, and four distinct words for the matching game. Flutter tests validate the case data and exercise each game. Progress is keyed by chapter id. Chapter access is open, with sequential unlocks inside each chapter.

The nine adventure illustrations in assets/scenes are AI-generated thematic artwork, shared across cases. They are fictional. Cinzel is bundled under the SIL Open Font License in assets/OFL.txt.
