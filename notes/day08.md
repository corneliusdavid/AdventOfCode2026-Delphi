# Day 8: Word Pass

**Who did what:** I did part 1; AI helped with part 2.
**Code:** [Solvers.Day08.pas](../Solvers/Solvers.Day08.pas)

## Part 1: extend the string

Start with a seed. On step N, take the N letters starting at the Nth letter and add them to the end in reverse order. Then read the password from a given position. My solution, `AddStrContainer`, builds the string.

## Part 2: the same, 100,000,000,000,000 letters further along

**Where I was stuck:** the program ran out of memory.

**My idea:** cut letters off the front as the string grows, since they won't be used again.

**Why that isn't enough:** it's true that most of the string is never needed, but nearly all of the waste is at the *back*. The reading position moves forward one letter per step, while the string grows by N letters.

| | |
|---|---|
| Steps needed | about 14 million |
| Letters that could be cut off the front | about 14 million |
| Furthest letter ever copied from | about 28 million |
| Length of the string | 100,000,000,000,000 |

### What works: don't build the string

Every letter after the seed is a copy of an earlier one. So start at the position you want and keep asking "where was this copied from?" until you land in the seed. With the sample seed `abcde`:

```
letter 60  <-  letter 10  <-  letter 4  =  d
```

Each hop jumps back a huge distance, so even part 2 takes only a handful of hops per letter.

One hop, in `CharAt`:

1. **Which step added this letter?** Steps 1, 2, 3... add 1, 2, 3... letters, so `N * (N-1) / 2` letters were added before step N. A square root runs that backwards, and two small loops correct any rounding.
2. **How far into that step's piece is it?** That is `Offset`.
3. **Where did it come from?** The piece was reversed, so count back from the end of what was copied.

## The off-by-one

The first part 2 answer was rejected. The puzzle counts letters from 1, but the code was counting from 0.

- Part 1 was right when it used `string`, which counts from 1.
- Switching to `TStringBuilder`, which counts from 0, shifted every position by one. Part 1 wasn't run again after the switch.
- The AI based part 2 on that version of part 1 without checking it against the puzzle text. It had even run the sample, and didn't notice that the result didn't match the puzzle's example.

The fix was to subtract 1 in the places that turn a puzzle position into a code position.

| Counts from 1 | Counts from 0 |
|---|---|
| `S[1]`, `Copy`, `Pos` | `TStringBuilder` |
| | string helpers: `S.Chars`, `S.Substring`, `S.IndexOf` |
| | dynamic arrays and `TList` |

## Worth remembering

- When something is too big to build, see if you can work backwards from the one piece you need.
- After changing a data type, run the sample again.
- Check against the puzzle's own example, not just against other code that might share the same mistake.
