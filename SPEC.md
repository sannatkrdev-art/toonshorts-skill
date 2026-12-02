# toonshorts — build spec (internal; delete before publishing)

A free Claude Code skill given away from an Instagram bio link. Promise made in the reel:
"16 animation styles, the topics that already get views, and the story formula, all in one place."
The reader is a beginner in India or anywhere who wants to start a faceless animated Shorts/Reels page
as a side hustle. They have Claude Code. They are not animators and many are not programmers.

What the skill does when a user says "make me an animated Short":
1. setup check (ffmpeg, node, Chrome)
2. helps pick a TOPIC from the researched topic bank (or takes the user's), and checks the facts
3. writes the SCRIPT with the story formula (hook, beats, twist, loop), in the user's language
4. helps pick one of the 16 STYLES (shows what each looks like and what it suits)
5. storyboard table -> user says yes
6. builds the film in code (canvas / three.js page with window.seek(t)), using the style's guide + example
7. review gate with contact sheets (thumbnail-size check), fixes
8. sound (code-made) and optional voice-over, encode for Shorts/Reels
9. posting pack: title, caption, hashtags, first-comment, and an honest note on what is weak

Folder layout
- SKILL.md                       stages (written last by the lead)
- README.md                      for GitHub
- references/topics.md           topic bank: niches, proof, example channels, ready ideas   [research A]
- references/story-formula.md    formulas, beat sheets, word counts                         [research B]
- references/hooks.md            hook patterns with examples                                [research B]
- references/voice-and-sound.md  voice options, pace, music/sfx                              [research B]
- references/posting.md          cadence, titles, captions, loop, series                     [research B]
- references/money-and-rules.md  honest: what Shorts pay, YouTube/Instagram rules, risks     [research B]
- references/styles.md           the 16 styles: look, best for, difficulty, pitfalls         [builder]
- references/styles/<slug>.md    per-style build guide                                       [builder]
- references/build-rules.md      page/seek contract, safe area, review gate                  [builder]
- kits/base/                     tools (shoot, still, render), starter page                  [builder]
- examples/<slug>/               working source of each of the 16 styles                     [builder]
- scripts/setup.sh, new_project.sh, review                                                   [builder]
- research/                      raw research notes with every source URL (kept in repo)

Rules for every file
- Plain, simple English. Short sentences. No hype. No promises of income.
- Every number has a source URL and the date it was read. Mark anything unverified.
- No personal names, no client or company names, no private paths (use <skill> and <project>).
- No brand characters or trademarks in examples. No real people.
