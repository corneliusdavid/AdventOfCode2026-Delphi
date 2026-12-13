# Day 6: Obscured Airfield

**Who did what:** AI wrote both parts, after explaining each one.
**Code:** [Solvers.Day06.pas](../Solvers/Solvers.Day06.pas)

## Part 1: find the light in the middle

A square grid of lights is tangled up. All we have is a list of which lights are wired together.

**Where I was stuck:** how to untangle the lights.

**The idea:** you don't have to. Count steps along the wires instead.

1. **Find the corners.** They are the only lights with exactly 2 wires (edges have 3, inside lights 4).
2. **Count the steps from each corner to every light.** The corner is 0, its neighbors are 1, their unvisited neighbors are 2, and so on, like a ripple. This is a *breadth-first search*; a queue keeps the order right.
3. **Pick the light whose farthest corner is nearest.**

Steps to the farthest corner, for each light in the sample:

```
4--3--4
|  |  |
3--2--3      <- the 2 is the middle
|  |  |
4--3--4
```

**Trap to avoid:** each wire is listed only once, and some lights never start a line. Record every wire in both directions, or the corner counts will be wrong.

## Part 2: orient the grid

Lights 1, 2 and 3 are given real coordinates. Flip and rotate the grid to fit, then say where another light ends up.

**Where I was stuck:** I really didn't know how to approach this one.

**The idea:** never work out the flip or rotation.

1. **Make a map in any orientation.** Call one corner (A) column 0, row 0. The nearest other corner (B) is at the far end of the same side, `Width` steps away. The steps from those two corners give every light's position:
   - `Col = (StepsA - StepsB + Width) / 2`
   - `Row = (StepsA + StepsB - Width) / 2`
2. **Write directions from light 1 to the target, using 1 -> 2 and 1 -> 3 as the units.** In the sample, 1 -> 7 is "1 of (1 -> 2) plus 2 of (1 -> 3)".
3. **Follow the same directions with the real coordinates.** Flipping or rotating changes the arrows, but not the recipe.

With the sample's coordinates, 1 -> 2 is (-1, +2) and 1 -> 3 is (+1, 0):

```
1 x (-1,+2)  +  2 x (+1,0)  =  (+1,+2)
11,20        +  (+1,+2)     =  12,22
```

Finding the "1" and the "2" means solving two equations with two unknowns (*Cramer's rule*). In the code those are `A`, `B` and `Scale`.

**Trap to avoid:** looking for the spot that is the right number of steps from lights 1, 2 and 3 isn't enough. In the real input, several different spots fit.

## In the code

- `ReadWires` / `AddWire`: record the wires, both ways
- `StepsFrom`: the breadth-first search, used by both parts
- `FindMiddle`: part 1
- `MapGrid` and `PlaceLight`: part 2

The three real coordinates and the target light are constants in `Part2`, because they come from the puzzle text and not the input file.

## Worth remembering

- A grid's shape can be recovered just by counting steps from its corners.
- Breadth-first search gives the fewest steps from one place to everywhere else.
