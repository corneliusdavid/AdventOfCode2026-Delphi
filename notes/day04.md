# Day 4: Perilous Pier

**Who did what:** AI wrote part 1; I did part 2 on my own, by joining all the lines into one long barcode and reusing `FewestInstructions`.
**Code:** [Solvers.Day04.pas](../Solvers/Solvers.Day04.pas)

## The problem (part 1)

A printer repeats a short sequence of colors until a barcode is full. Find the shortest sequence that reproduces each barcode, where `?` is an unreadable color that can be anything. Add up the lengths.

## Where I was stuck

I didn't know how to solve it, so I pasted in the description and asked.

## The idea

Don't work out *which* colors to print. Ask a yes/no question instead: **could a sequence of length N work?** Try N = 1, 2, 3... and stop at the first yes.

To answer it, picture N empty slots that the printer cycles through. Character `i` of the barcode always comes from slot `(i - 1) mod N + 1`. Go through the barcode:

- `?`: skip it
- the slot is empty: put the color in it
- the slot already has the same color: carry on
- the slot has a different color: N is impossible

Example, `o??v???y`:

| N | Result |
|---|---|
| 1 | `o` and `v` share a slot: clash |
| 2 | `v` and `y` share slot 2: clash |
| 3 | `o` and `v` share slot 1: clash |
| 4 | `v` and `y` share slot 4: clash |
| 5 | slots are `o ? y v ?`, no clash: the answer is 5 |

It always ends, because at the barcode's full length every character has a slot to itself.

## In the code

- `CanRepeat` answers the yes/no question for one length.
- `FewestInstructions` tries the lengths in order.

## Trap to avoid

Comparing each character only with the one N places later doesn't work. In `r?v` with N = 1, `r` next to `?` looks fine, and so does `?` next to `v`, but `r` and `v` still clash. Remembering the color in each slot avoids this.

## Worth remembering

- "Is this size possible?" is often much easier to answer than "what is the best one?"
- `mod` is the tool for anything that repeats.
