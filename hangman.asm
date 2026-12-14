# =============================================================
#  Hangman game in MIPS assembly
#  Simulator: MARS (uses syscall 42 for random numbers)
#  How to run: Assemble (F3) then Run (F5), play in "Run I/O"
# =============================================================

        .data
# ---------- Word list (lowercase) ----------
w0:     .asciiz "processor"
w1:     .asciiz "register"
w2:     .asciiz "memory"
w3:     .asciiz "assembler"
w4:     .asciiz "pipeline"
w5:     .asciiz "compiler"
w6:     .asciiz "algorithm"
w7:     .asciiz "instruction"
w8:     .asciiz "computer"
w9:     .asciiz "binary"
w10:    .asciiz "cybersecurity"
w11:    .asciiz "encryption"
words:      .word w0, w1, w2, w3, w4, w5, w6, w7, w8, w9, w10, w11
wordCount:  .word 12

# ---------- Hangman drawings (0 to 6 mistakes) ----------
d0: .asciiz "\n  +---+\n  |   |\n      |\n      |\n      |\n      |\n=========\n"
d1: .asciiz "\n  +---+\n  |   |\n  O   |\n      |\n      |\n      |\n=========\n"
d2: .asciiz "\n  +---+\n  |   |\n  O   |\n  |   |\n      |\n      |\n=========\n"
d3: .asciiz "\n  +---+\n  |   |\n  O   |\n /|   |\n      |\n      |\n=========\n"
d4: .asciiz "\n  +---+\n  |   |\n  O   |\n /|\\  |\n      |\n      |\n=========\n"
d5: .asciiz "\n  +---+\n  |   |\n  O   |\n /|\\  |\n /    |\n      |\n=========\n"
d6: .asciiz "\n  +---+\n  |   |\n  O   |\n /|\\  |\n / \\  |\n      |\n=========\n"
drawings: .word d0, d1, d2, d3, d4, d5, d6

# ---------- Variables ----------
mask:     .space 32          # displayed word with '_'
guessed:  .space 26          # 1 if the letter was already played

# ---------- Messages ----------
msgTitle:    .asciiz "\n===== HANGMAN =====\n"
msgWord:     .asciiz "Word: "
msgGuessed:  .asciiz "Letters played: "
msgMistakes: .asciiz "Mistakes: "
msgOutOf6:   .asciiz " / 6\n"
msgPrompt:   .asciiz "Guess a letter: "
msgGood:     .asciiz ">> Good guess!\n"
msgMiss:     .asciiz ">> Miss...\n"
msgInvalid:  .asciiz ">> That is not a letter.\n"
msgAlready:  .asciiz ">> Letter already played.\n"
msgWin:      .asciiz "\nYOU WIN! The word was: "
msgLose:     .asciiz "\nYOU LOSE! The word was: "
msgReplay:   .asciiz "\n\nPlay again? (y/n): "
msgBye:      .asciiz "\nGoodbye!\n"

        .text
        .globl main
# =============================================================
# Registers used in main:
#   $s0 = address of the secret word   $s1 = word length
#   $s2 = number of mistakes           $s3 = letters found
#   $s4 = guessed letter
# =============================================================
main:
        li   $v0, 4
        la   $a0, msgTitle
        syscall

new_game:
        # --- Pick a random word (syscall 42: integer in [0, $a1[) ---
        li   $v0, 42
        li   $a0, 0
        lw   $a1, wordCount
        syscall
        sll  $t0, $a0, 2            # index * 4
        la   $t1, words
        addu $t1, $t1, $t0
        lw   $s0, 0($t1)            # $s0 = address of the word

        # --- Build the mask "_____" and compute the length ---
        move $t0, $s0
        la   $t1, mask
        li   $s1, 0
        li   $t3, '_'
init_mask:
        lb   $t2, 0($t0)
        beqz $t2, end_mask
        sb   $t3, 0($t1)
        addi $t0, $t0, 1
        addi $t1, $t1, 1
        addi $s1, $s1, 1
        j    init_mask
end_mask:
        sb   $zero, 0($t1)          # end of string

        # --- Reset played letters ---
        la   $t0, guessed
        li   $t1, 26
reset_letters:
        sb   $zero, 0($t0)
        addi $t0, $t0, 1
        addi $t1, $t1, -1
        bnez $t1, reset_letters

        li   $s2, 0                 # mistakes = 0
        li   $s3, 0                 # letters found = 0

# ---------------- Main loop ----------------
game_loop:
        move $a0, $s2
        jal  print_state

        li   $v0, 4
        la   $a0, msgPrompt
        syscall
        li   $v0, 12                # read a character
        syscall
        move $s4, $v0
        li   $v0, 11
        li   $a0, 10                # '\n'
        syscall

        # Uppercase -> lowercase
        blt  $s4, 'A', check_letter
        bgt  $s4, 'Z', check_letter
        addi $s4, $s4, 32
check_letter:
        blt  $s4, 'a', invalid_letter
        bgt  $s4, 'z', invalid_letter

        # Already played?
        la   $t0, guessed
        addi $t1, $s4, -97          # index 0..25
        addu $t0, $t0, $t1
        lb   $t2, 0($t0)
        bnez $t2, already_played
        li   $t2, 1
        sb   $t2, 0($t0)

        # Look for the letter in the word
        move $a0, $s4
        move $a1, $s0
        la   $a2, mask
        jal  find_letter            # $v0 = number of occurrences
        beqz $v0, missed_letter

        add  $s3, $s3, $v0
        li   $v0, 4
        la   $a0, msgGood
        syscall
        beq  $s3, $s1, win          # whole word found
        j    game_loop

missed_letter:
        addi $s2, $s2, 1
        li   $v0, 4
        la   $a0, msgMiss
        syscall
        li   $t0, 6
        beq  $s2, $t0, lose
        j    game_loop

invalid_letter:
        li   $v0, 4
        la   $a0, msgInvalid
        syscall
        j    game_loop

already_played:
        li   $v0, 4
        la   $a0, msgAlready
        syscall
        j    game_loop

# ---------------- End of game ----------------
win:
        move $a0, $s2
        jal  print_state
        li   $v0, 4
        la   $a0, msgWin
        syscall
        j    show_word

lose:
        move $a0, $s2
        jal  print_state
        li   $v0, 4
        la   $a0, msgLose
        syscall

show_word:
        li   $v0, 4
        move $a0, $s0
        syscall

        li   $v0, 4
        la   $a0, msgReplay
        syscall
        li   $v0, 12
        syscall
        move $t0, $v0
        li   $v0, 11
        li   $a0, 10                # '\n'
        syscall
        beq  $t0, 'y', new_game
        beq  $t0, 'Y', new_game

        li   $v0, 4
        la   $a0, msgBye
        syscall
        li   $v0, 10                # exit program
        syscall

# =============================================================
# find_letter
#   $a0 = letter, $a1 = address of the word, $a2 = address of the mask
#   Reveals the letter in the mask.
#   Returns: $v0 = number of occurrences found
# =============================================================
find_letter:
        li   $v0, 0
fl_loop:
        lb   $t0, 0($a1)
        beqz $t0, fl_end
        bne  $t0, $a0, fl_next
        sb   $a0, 0($a2)            # reveal the letter
        addi $v0, $v0, 1
fl_next:
        addi $a1, $a1, 1
        addi $a2, $a2, 1
        j    fl_loop
fl_end:
        jr   $ra

# =============================================================
# print_state
#   $a0 = number of mistakes
#   Prints the drawing, the masked word, the played letters
#   and the mistake counter.
# =============================================================
print_state:
        move $t9, $a0               # keep the number of mistakes

        # Drawing for the current number of mistakes
        la   $t0, drawings
        sll  $t1, $t9, 2
        addu $t0, $t0, $t1
        lw   $a0, 0($t0)
        li   $v0, 4
        syscall

        # Masked word, letters separated by spaces
        li   $v0, 4
        la   $a0, msgWord
        syscall
        la   $t0, mask
ps_word:
        lb   $a0, 0($t0)
        beqz $a0, ps_word_end
        li   $v0, 11
        syscall
        li   $a0, ' '
        syscall
        addi $t0, $t0, 1
        j    ps_word
ps_word_end:
        li   $v0, 11
        li   $a0, 10                # '\n'
        syscall

        # Letters already played
        li   $v0, 4
        la   $a0, msgGuessed
        syscall
        la   $t0, guessed
        li   $t1, 0
ps_letters:
        beq  $t1, 26, ps_letters_end
        addu $t2, $t0, $t1
        lb   $t3, 0($t2)
        beqz $t3, ps_next
        addi $a0, $t1, 97           # index -> letter
        li   $v0, 11
        syscall
        li   $a0, ' '
        syscall
ps_next:
        addi $t1, $t1, 1
        j    ps_letters
ps_letters_end:
        li   $v0, 11
        li   $a0, 10                # '\n'
        syscall

        # Mistake counter
        li   $v0, 4
        la   $a0, msgMistakes
        syscall
        li   $v0, 1
        move $a0, $t9
        syscall
        li   $v0, 4
        la   $a0, msgOutOf6
        syscall

        jr   $ra
