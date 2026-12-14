# Demo video script (about 4 minutes)

Record your screen with OBS, the Xbox Game Bar (Win + G) or Zoom.
Before recording: open MARS, load `hangman.asm`, and make the Run I/O panel big.

To get the same words as in the report, replace these 4 lines in `hangman.asm`:

```
        li   $v0, 42
        li   $a0, 0
        lw   $a1, wordCount
        syscall
```

with `li   $a0, 0` for "processor" (scenario 1) or `li   $a0, 6` for "algorithm" (scenario 2).
Put the original lines back after recording.

---

## 0:00 – 0:40 · Introduction (Jean-Michel, on the title slide)

"Hi, we are Jean-Michel Bejani and Ron Chemla. Our project is a hangman game written in MIPS assembly and run on the MARS simulator. The program picks a random word, the player guesses one letter at a time, and after six mistakes the hangman is complete and the game is lost. We chose this project because it uses almost everything from the course: memory, strings, loops, branches, functions and system calls."

## 0:40 – 1:30 · How it works (Ron, on the design and implementation slides)

"Every turn follows the same steps: show the board, read a letter, check it, and test if the game is won or lost. Capital letters are turned into lowercase, and anything that is not a letter is refused. A table of 26 bytes remembers which letters were played. The function find_letter looks for the letter in the word, reveals it and returns how many times it was found, so winning is just comparing that total with the word length. The function print_state draws the screen."

## 1:30 – 2:30 · Scenario 1: a win (Jean-Michel, in MARS)

Load the version with `li $a0, 0`. Press F3, then F5.

"First scenario. The word is processor. We expect two mistakes, a and t, and the letters that appear twice should all show up at once."

Type, slowly: **e, a, s, o, t, r, p, c**. Comment as you go:
- after **s**: "Both s appear at once."
- after **a** and **t**: "That's a miss, the counter goes up and the drawing grows."

At the end: "YOU WIN with 2 mistakes out of 6, exactly what we expected." Type **n** to quit.

## 2:30 – 3:30 · Scenario 2: a loss with bad inputs (Ron, in MARS)

Load the version with `li $a0, 6`. Press F3, then F5.

"Second scenario. The word is algorithm. We will also type a wrong character and repeat a letter, to show that they don't count as mistakes."

Type: **e, a, 7, s, a, l, u, z, k, p**. Comment:
- after **7**: "Not a letter: the game says so and the counter does not change."
- after the second **a**: "Already played: no penalty."
- at the end: "Six wrong letters, the drawing is complete: YOU LOSE, and the word is shown. That is the expected result."

Type **n** to quit.

## 3:30 – 4:15 · Tests and conclusion (Jean-Michel, on the results slide, or show `tests/test_results.md`)

"Besides the demo, we wrote a Python script that runs 15 tests in MARS: normal cases and edge cases like capital letters, symbols, repeated letters, winning with 5 mistakes, the longest word and replaying. All 15 pass. The main limits are that the game only runs in MARS because of the random syscall, and the word list is fixed. Next we would add a two-player mode and difficulty levels. Thanks for watching."
