# Hangman in MIPS Assembly

A hangman game written in MIPS assembly for the MARS simulator.
Project by **Jean-Michel Bejani** and **Ron Chemla**.

**Demo video:** https://youtu.be/bZdvkSggbhs

The program picks a random word from a list of 12 computer words. The player guesses one letter at a time and is allowed 6 mistakes. Each mistake adds a part to an ASCII hangman drawing. The game handles capital letters, rejects anything that is not a letter, and does not punish a letter played twice.

```
  +---+
  |   |
  O   |
  |   |
      |
      |
=========
Word: p r o _ e s s o r
Letters played: a e o p r s t
Mistakes: 2 / 6
Guess a letter:
```

## Repository content

| Path | What it is |
|---|---|
| `hangman.asm` | The game (source code) |
| `tests/run_tests.py` | Script that runs the 15 tests in MARS |
| `tests/test_results.md` | Results of the last test run (15 / 15 passed) |
| `tests/outputs/` | Full console output of every test |
| `docs/` | Report (PDF), presentation and demo video script |

## How to run the game

1. Install Java (for example from https://adoptium.net).
2. Download MARS 4.5: https://github.com/dpetersanderson/MARS/releases/download/v.4.5.1/Mars4_5.jar
3. Open MARS (double-click the `.jar`, or run `java -jar Mars4_5.jar`).
4. **File > Open** and choose `hangman.asm`.
5. Press **F3** (Assemble), then **F5** (Run).
6. Play in the **Run I/O** tab at the bottom. Type one letter at a time (no need to press Enter). At the end, type `y` to play again or any other key to quit.

You can also run it from a terminal. In this mode, type each letter and press Enter:

```
java -jar Mars4_5.jar nc hangman.asm
```

## How to run the tests

Requires Python 3 and Java.

```
python tests/run_tests.py path/to/Mars4_5.jar
```

The script makes a temporary copy of `hangman.asm` where the random word is replaced by a fixed one, so the results are always the same. It sends the inputs to MARS, checks the output and writes `tests/test_results.md`.

## Test summary

15 tests: 2 demo scenarios, 5 normal cases and 8 edge cases. **All 15 pass.**

| ID | Test | Word | Input | Result |
|---|---|---|---|---|
| S1 | Demo 1: win with some mistakes | processor | e a s o t r p c | Win, 2 / 6 mistakes |
| S2 | Demo 2: loss with invalid and repeated inputs | algorithm | e a 7 s a l u z k p | Loss, 6 / 6 mistakes |
| T01 | Win with no mistakes | memory | m e o r y | Win, 0 / 6 |
| T02 | Lose with only wrong letters | binary | q z x w k j | Loss, 6 / 6 |
| T03 | Capital letters accepted | memory | M E O R Y | Win, 0 / 6 |
| T04 | Digits and symbols rejected | memory | 5 ! ? m e o r y | Win, 0 / 6 |
| T05 | Same correct letter twice | memory | m m e o r y | Win, 0 / 6 |
| T06 | Same wrong letter twice | memory | z z m e o r y | Win, 1 / 6 |
| T07 | `m` then `M` | memory | m M e o r y | Win, 0 / 6 |
| T08 | Word with repeated letters | processor | p r o c e s | Win, 0 / 6 |
| T09 | Win with 5 mistakes | binary | q z x w k b i n a r y | Win, 5 / 6 |
| T10 | Lose after finding letters | compiler | c o m z x w k j q | Loss, 6 / 6 |
| T11 | Longest word (13 letters) | cybersecurity | c y b e r s t u i | Win, 0 / 6 |
| T12 | Play again, then quit | memory | m e o r y, y, m e o r y, n | 2 wins, then exit |
| T13 | Random word, all 26 letters | random | a to z | Game ends and exits cleanly |

See `tests/test_results.md` for expected vs actual results.

## Limitations

- Random words use syscall 42, which only exists in MARS (not SPIM).
- The word list is fixed in the code (12 English words, lowercase, at most 31 letters).
- In terminal mode, pressing Enter on an empty line stops MARS with "invalid char input". This does not happen in the MARS window.

## Sources

- MARS simulator and its syscall documentation: https://dpetersanderson.github.io/
- Course material on MIPS assembly.
- Claude (Anthropic), an AI assistant, was used to help write and review the code, the tests and the documentation.
