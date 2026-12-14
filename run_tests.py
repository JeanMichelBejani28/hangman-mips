"""
Automated tests for hangman.asm, run with the MARS simulator in command-line mode.

Usage:
    python tests/run_tests.py path/to/Mars4_5.jar

How it works:
- The game picks a random word with syscall 42. To make tests repeatable,
  this script makes a temporary copy of hangman.asm where the random pick
  is replaced by a fixed word index (only for tests that need a known word).
- Each test sends a list of inputs to the game (one character per line,
  because MARS in command-line mode reads one line per syscall 12)
  and checks that the expected text appears in the output.
- Results are written to tests/test_results.md and the full outputs to tests/outputs/.
"""
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ASM = os.path.join(HERE, "..", "hangman.asm")

RANDOM_BLOCK = """        li   $v0, 42
        li   $a0, 0
        lw   $a1, wordCount
        syscall
"""

# Word indexes in the list
W = {"processor": 0, "register": 1, "memory": 2, "assembler": 3, "pipeline": 4,
     "compiler": 5, "algorithm": 6, "instruction": 7, "computer": 8,
     "binary": 9, "cybersecurity": 10, "encryption": 11}

# (id, name, type, word or None for random, inputs, expected texts, expected texts that must NOT appear, expected result)
TESTS = [
    ("S1", "Demo scenario 1: win with some mistakes", "Normal", "processor",
     list("easotrpc") + ["n"],
     ["YOU WIN! The word was: processor", "Mistakes: 2 / 6", "Goodbye!"], [],
     "Player wins with 2 mistakes (a, t), word is revealed, game exits"),
    ("S2", "Demo scenario 2: loss with invalid and repeated inputs", "Normal + edge", "algorithm",
     ["e", "a", "7", "s", "a", "l", "u", "z", "k", "p", "n"],
     ["YOU LOSE! The word was: algorithm", "Mistakes: 6 / 6", ">> That is not a letter.",
      ">> Letter already played."], [],
     "'7' and the second 'a' are not counted; 6 wrong letters (e s u z k p) end the game"),
    ("T01", "Win with no mistakes", "Normal", "memory",
     list("meory") + ["n"],
     ["YOU WIN! The word was: memory", "Mistakes: 0 / 6"], ["YOU LOSE"],
     "Win, 0 mistakes"),
    ("T02", "Lose with only wrong letters", "Normal", "binary",
     list("qzxwkj") + ["n"],
     ["YOU LOSE! The word was: binary", "Mistakes: 6 / 6"], ["YOU WIN"],
     "Loss after exactly 6 mistakes"),
    ("T03", "Capital letters are accepted", "Edge", "memory",
     list("MEORY") + ["n"],
     ["YOU WIN! The word was: memory", "Mistakes: 0 / 6"], [">> That is not a letter."],
     "Capitals converted to lowercase, win"),
    ("T04", "Digits and symbols are rejected", "Edge", "memory",
     ["5", "!", "?"] + list("meory") + ["n"],
     [">> That is not a letter.", "YOU WIN! The word was: memory", "Mistakes: 0 / 6"], [],
     "Invalid characters show a message and do not count as mistakes"),
    ("T05", "Same correct letter twice", "Edge", "memory",
     list("mmeory") + ["n"],
     [">> Letter already played.", "YOU WIN! The word was: memory", "Mistakes: 0 / 6"], [],
     "Second 'm' refused, letter counter stays correct, win"),
    ("T06", "Same wrong letter twice", "Edge", "memory",
     list("zzmeory") + ["n"],
     [">> Letter already played.", "Mistakes: 1 / 6", "YOU WIN! The word was: memory"], ["Mistakes: 2 / 6"],
     "Second 'z' refused, only 1 mistake counted"),
    ("T07", "Lowercase then uppercase of the same letter", "Edge", "memory",
     ["m", "M"] + list("eory") + ["n"],
     [">> Letter already played.", "YOU WIN! The word was: memory"], [],
     "'M' seen as the same letter as 'm'"),
    ("T08", "Word with repeated letters", "Edge", "processor",
     list("procesn"),
     ["YOU WIN! The word was: processor", "Mistakes: 0 / 6"], [],
     "6 different letters reveal all 9 positions (s, o, r appear twice)"),
    ("T09", "Win with 5 mistakes (one before losing)", "Edge", "binary",
     list("qzxwk") + list("binary") + ["n"],
     ["YOU WIN! The word was: binary", "Mistakes: 5 / 6"], ["YOU LOSE"],
     "Win at the limit, 5 / 6 mistakes"),
    ("T10", "Lose after finding some letters", "Normal", "compiler",
     list("comzxwkjq") + ["n"],
     ["YOU LOSE! The word was: compiler", "Mistakes: 6 / 6"], ["YOU WIN"],
     "Correct letters shown, then loss at 6 mistakes"),
    ("T11", "Longest word", "Edge", "cybersecurity",
     list("cyberstui") + ["n"],
     ["YOU WIN! The word was: cybersecurity", "Mistakes: 0 / 6"], [],
     "13-letter word fully revealed, win"),
    ("T12", "Play again then quit", "Normal", "memory",
     list("meory") + ["y"] + list("meory") + ["n"],
     ["Play again? (y/n)", "Goodbye!"], [],
     "Second game starts after 'y' with a fresh board, 'n' exits"),
    ("T13", "Random word, all 26 letters", "Normal", None,
     list("abcdefghijklmnopqrstuvwxyz") + ["n"],
     ["Goodbye!"], ["Exception", "Error"],
     "Any random word: game always ends (win or loss) and exits cleanly"),
]


def make_asm(word):
    src = open(ASM, encoding="utf-8").read()
    if word is None:
        return src
    assert RANDOM_BLOCK in src, "random block not found in hangman.asm"
    return src.replace(RANDOM_BLOCK, "        li   $a0, %d        # TEST: fixed word\n" % W[word])


def run(jar, asm_text, inputs):
    with tempfile.NamedTemporaryFile("w", suffix=".asm", delete=False) as f:
        f.write(asm_text)
        path = f.name
    try:
        p = subprocess.run(["java", "-jar", jar, "nc", path],
                           input="\n".join(inputs) + "\n",
                           capture_output=True, text=True, timeout=60)
        out = p.stdout + p.stderr
        # drop Java environment notices that are not part of the program output
        return "\n".join(l for l in out.splitlines() if not l.startswith("Picked up ")) + "\n"
    finally:
        os.unlink(path)


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)
    jar = sys.argv[1]
    os.makedirs(os.path.join(HERE, "outputs"), exist_ok=True)
    rows, passed = [], 0
    for tid, name, kind, word, inputs, must, must_not, expected in TESTS:
        out = run(jar, make_asm(word), inputs)
        open(os.path.join(HERE, "outputs", tid + ".txt"), "w").write(out)
        ok = all(m in out for m in must) and not any(m in out for m in must_not)
        if word is None:
            actual = "WIN" if "YOU WIN" in out else ("LOSS" if "YOU LOSE" in out else "no end")
            for line in out.splitlines():
                if "The word was:" in line:
                    actual += " (" + line.split(":")[-1].strip() + ")"
        else:
            lines = [l for l in out.splitlines() if "The word was:" in l or l.startswith("Mistakes")]
            end = [l for l in out.splitlines() if "The word was:" in l]
            mist = [l for l in out.splitlines() if l.startswith("Mistakes")]
            actual = (end[-1].strip() if end else "no end") + (", " + mist[-1].strip() if mist else "")
        passed += ok
        rows.append((tid, name, kind, word or "random", " ".join(inputs), expected, actual, "PASS" if ok else "FAIL"))
        print(tid, "PASS" if ok else "FAIL", "-", name)

    with open(os.path.join(HERE, "test_results.md"), "w") as f:
        f.write("# Test results\n\n")
        f.write("Run with MARS 4.5 in command-line mode (`java -jar Mars4_5.jar nc`).\n")
        f.write("Full outputs are in `tests/outputs/`.\n\n")
        f.write("**%d / %d tests passed.**\n\n" % (passed, len(TESTS)))
        f.write("| ID | Test | Type | Word | Input | Expected | Actual | Result |\n")
        f.write("|---|---|---|---|---|---|---|---|\n")
        for r in rows:
            f.write("| " + " | ".join(r) + " |\n")
    print("%d / %d passed" % (passed, len(TESTS)))


if __name__ == "__main__":
    main()
