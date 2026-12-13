# Day 7: Lava Flows

**Who did what:** I did part 1; AI explained and wrote part 2.
**Code:** [Solvers.Day07.pas](../Solvers/Solvers.Day07.pas)

## Part 1: find the shovel

Each clue describes a location: an exact position, an offset from another location, or halfway between two others. My solution was a recursive function, `LocationOf`, that looks up a name and works out whatever it depends on.

## Part 2: find X

**Where I was stuck:** `X` has no clue of its own. It is only mentioned inside another location's clue, so the recursion has nowhere to start. Reddit was talking about systems of linear equations and something called Z3, and I wondered if I had to rewrite everything.

**Short answer:** no rewrite and no Z3. The parsing functions were reused, and `LocationOf` still does part 1. Part 2 needed one new technique. (Working the clues backwards isn't enough either: we tried it on the real input, and it stalls before reaching `X`.)

### Clues are equations

| Clue | Equation |
|---|---|
| `A is at 5,9` | A = 5 |
| `B is +17,-161 from A` | B - A = 17 |
| `M is between A and X` | 2M - A - X = 0 |

Those are for x. The y equations are the same, with different totals.

### A column for each name

A row of numbers can't hold the name `A`, so give each name a slot in an array. Take these clues (x only):

```
A is at 10
B is at 12
M is +3 from B
M is between A and X
```

With the columns in the order A, B, M, X, each clue becomes one row:

```
            A   B   M   X  | total
row 0       1   0   0   0  |  10
row 1       0   1   0   0  |  12
row 2       0  -1   1   0  |   3
row 3      -1   0   2  -1  |   0
```

### Cancel out one name at a time

Adding one row to another keeps everything true, so use that to make zeros:

1. Add row 0 to row 3, and A is gone: `0 0 2 -1 | 10`
2. Add row 1 to row 2, and B is gone: `0 0 1 0 | 15`
3. Subtract 2 x row 2 from row 3, and M is gone: `0 0 0 -1 | -20`

The last row says -X = -20, so **X = 20**. This is *Gaussian elimination*. `X` goes in the last column so that it is the one left standing.

## In the code

| Step | Function |
|---|---|
| Find the names in a clue | `NamesIn` |
| Turn a clue into a row | `EquationFor` |
| Cancel one name out of one row | `SubtractRow` |
| Number the columns, clear them, read off X | `SolveFor` |

Two details that aren't in the small example:

- Each row has two totals, x and y, because the counts are the same for both.
- `Double` arithmetic can leave something like 0.0000000001 where there should be a zero, so anything smaller than `Tiny` is set to zero.

## Worth remembering

- There can be more names than clues. You can't find every location then, but you may still find `X`.
- Some locations have more than one clue. Use them all; the extra ones are what make `X` solvable.
- Part 2's sample can't be tested with part 1's sample file, because that never mentions `X`.
- To watch it work, put the four clues above in `inputs\input07-sample2.txt` (with y values added) and set a breakpoint on the `SubtractRow` call in `SolveFor`.
