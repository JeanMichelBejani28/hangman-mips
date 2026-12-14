# Test results

Run with MARS 4.5 in command-line mode (`java -jar Mars4_5.jar nc`).
Full outputs are in `tests/outputs/`.

**15 / 15 tests passed.**

| ID | Test | Type | Word | Input | Expected | Actual | Result |
|---|---|---|---|---|---|---|---|
| S1 | Demo scenario 1: win with some mistakes | Normal | processor | e a s o t r p c n | Player wins with 2 mistakes (a, t), word is revealed, game exits | YOU WIN! The word was: processor, Mistakes: 2 / 6 | PASS |
| S2 | Demo scenario 2: loss with invalid and repeated inputs | Normal + edge | algorithm | e a 7 s a l u z k p n | '7' and the second 'a' are not counted; 6 wrong letters (e s u z k p) end the game | YOU LOSE! The word was: algorithm, Mistakes: 6 / 6 | PASS |
| T01 | Win with no mistakes | Normal | memory | m e o r y n | Win, 0 mistakes | YOU WIN! The word was: memory, Mistakes: 0 / 6 | PASS |
| T02 | Lose with only wrong letters | Normal | binary | q z x w k j n | Loss after exactly 6 mistakes | YOU LOSE! The word was: binary, Mistakes: 6 / 6 | PASS |
| T03 | Capital letters are accepted | Edge | memory | M E O R Y n | Capitals converted to lowercase, win | YOU WIN! The word was: memory, Mistakes: 0 / 6 | PASS |
| T04 | Digits and symbols are rejected | Edge | memory | 5 ! ? m e o r y n | Invalid characters show a message and do not count as mistakes | YOU WIN! The word was: memory, Mistakes: 0 / 6 | PASS |
| T05 | Same correct letter twice | Edge | memory | m m e o r y n | Second 'm' refused, letter counter stays correct, win | YOU WIN! The word was: memory, Mistakes: 0 / 6 | PASS |
| T06 | Same wrong letter twice | Edge | memory | z z m e o r y n | Second 'z' refused, only 1 mistake counted | YOU WIN! The word was: memory, Mistakes: 1 / 6 | PASS |
| T07 | Lowercase then uppercase of the same letter | Edge | memory | m M e o r y n | 'M' seen as the same letter as 'm' | YOU WIN! The word was: memory, Mistakes: 0 / 6 | PASS |
| T08 | Word with repeated letters | Edge | processor | p r o c e s n | 6 different letters reveal all 9 positions (s, o, r appear twice) | YOU WIN! The word was: processor, Mistakes: 0 / 6 | PASS |
| T09 | Win with 5 mistakes (one before losing) | Edge | binary | q z x w k b i n a r y n | Win at the limit, 5 / 6 mistakes | YOU WIN! The word was: binary, Mistakes: 5 / 6 | PASS |
| T10 | Lose after finding some letters | Normal | compiler | c o m z x w k j q n | Correct letters shown, then loss at 6 mistakes | YOU LOSE! The word was: compiler, Mistakes: 6 / 6 | PASS |
| T11 | Longest word | Edge | cybersecurity | c y b e r s t u i n | 13-letter word fully revealed, win | YOU WIN! The word was: cybersecurity, Mistakes: 0 / 6 | PASS |
| T12 | Play again then quit | Normal | memory | m e o r y y m e o r y n | Second game starts after 'y' with a fresh board, 'n' exits | YOU WIN! The word was: memory, Mistakes: 0 / 6 | PASS |
| T13 | Random word, all 26 letters | Normal | random | a b c d e f g h i j k l m n o p q r s t u v w x y z n | Any random word: game always ends (win or loss) and exits cleanly | LOSS (assembler) | PASS |
