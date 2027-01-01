# Apni Duniya 2.8.3+27 · Voice room review

31 December 2026 client batch, prepared 1 January 2027 (PKT).
Roman Urdu listening notes in recording order. Repetitions are condensed. These are paraphrases, not literal quotations. Times are WhatsApp filename suffixes from 12.52 PM.

1. **17** · Purana reaction style pasand hai. Welcome aur Toss coins ki ungliyan, Sing ka mic, Dance ki ungli, Bye ka haath, Ask gift ka gift, crying ka chehra aur angel ka par poora ho. Couple kissing reaction bhi chahiye.
2. **17 (1)** · Sheet ke chauthe aur paanchwe kiss ki direction ulat ho. Crown wale kiss ka bhi doosri taraf wala version ho.
3. **18** · Emoji sirf bhejne wale ke mic par aaye. Chat ya screen ke beech mein na aaye. Bar bar tap karne par panel aur page wahin rahen.
4. **19** · Sending banner pe X se 5, 10, 20, 30 minute ki khamoshi. Mic par reaction, chairs bari, chat ka hissa chhota.
5. **19 (1)** · Hoby ki 20 mic screen se muqabla karein. All, Chat, Gifts, Notify neeche hon. Lucky, Box, Games right side par rahen. Mic controls lifafe ke saath neeche wale menu mein hon.
6. **20** · Keyboard likha hua message na chhupaye. Send button aur keyboard Send dono kaam karein.
7. **20 (1)** · Keyboard ke bilkul upar likhne ki jagah ho, 20 mics nazar aate rahen.
8. **21** · Pehle ek line, phir do, phir teen. Chauthi se andar scroll ho.
9. **21 (1)** · Host ka crown hata dein. Khali seat par number, bhari seat par poora naam aur neeche sending amount.
10. **21 (2)** · Chat, emoji, gift, music aur message icons ka safed background saaf karein. Mic jaisa hai waisa rahe.
11. **22** · Trophy ke saath room sending, paas mein paanch ya chhe DPs aur sab logon ki ginti, listeners bhi. Example amounts aur counts fixed nahi hain.
12. **22 (1)** · Trophy se Daily, Weekly aur Monthly Contribution khule.
13. **23** · Paanch columns rahen. 20 mics bari aur 30 mics chhoti hon.

## Implementation and limits

- The picker keeps the first 34 entries in order, replaces eight clipped drawings with new artwork and adds 28 sheet-derived reactions including mirrored pairs. Source artwork is retained. The extra 60-minute pause remains available. The pause applies in the current room view and can be cancelled from Room menu.
- More actions beside Messages contains mic tools. The right rail stays in chat while browsing and hides during keyboard input. The grid shrinks to clear the keyboard and gift sheet.
- Reactions use the current local user's occupied seat. A listener must take a mic first. Sender totals use recorded sent gifts for the current user. Other members need a supplied sentCoins value, otherwise a dash is shown. The audience count combines distinct known listeners and seats including self. The trophy uses the room total.
- The reference images and video are design inputs. Two physical phones running Hoby and Apni Duniya were not compared. Flutter tests simulate keyboard insets and feed events. Actual cross-device reactions, audience updates, verified room sending, contribution, payments, sign-in and rankings require live services. Production signing is deferred. No example amounts, profiles or payouts were added to production.
- The Android review configuration has a separate package ID and local review data. Keep it internal. It cannot update the production app. No GitHub push.
