# Dependency graph (Excalidraw)

The dependency graph of the repository, shown in the [root README](../../../README.md#dependency-graph) (as the SVG), drawn by
hand in [Excalidraw](https://excalidraw.com) so that it stays readable. The drawing is the only source: there is no other
description of the graph to keep in sync.

| File | What |
| ---- | ---- |
| `DEPENDENCY-GRAPH.excalidraw` | the drawing (the source: edit this one) |
| `DEPENDENCY-GRAPH.svg` | its rendering (generated: never edit it) |

**The drawing is part of the change of a feature**: when a PR adds or removes a feature, a `dependsOn`, an `installsAfter` or an
official source, it updates the Excalidraw drawing in the same PR.

**The SVG is generated.** After each push on `main`, the [Automated Maintenance](../../../.github/workflows/automated-maintenance.yaml)
workflow renders the drawing and, if the SVG differs from the committed one, puts the new SVG in its maintenance PR (job
`check-graph`, script [render-graph.sh](../../../.github/scripts/maintenance/render-graph.sh)). You can also render it
yourself (below) and commit it with the drawing: the result is the same, so the maintenance then finds nothing to do.

Edit the drawing with the VS Code extension `pomdtr.excalidraw-editor` (it opens `*.excalidraw`) or on excalidraw.com
(*Open*, then save the file back here).

## What is drawn

Two worlds, one above the other:

- **Official versions** (top, grey dashed frame): the official features the Cleler features are based on or depend on, one dashed
  frame per source repository (`anthropics/devcontainer-features`, `devcontainers/features`, `helpers4/devcontainer`).
- **Cleler** (bottom, green frame): the features of this repository (`Cleler/devcontainer-features`).

The title of each frame is the **full address of the repository** (`github.com/<owner>/<repo>`), and the text carries the
`https://` link (Excalidraw *Link*), so it can be opened from the drawing. A new official source gets its own dashed frame,
named the same way, on **one line** (never wrapped). The frames of the sources that hold a single feature (`anthropics`,
`helpers4`) are in a row **above** the `devcontainers` frame: their arrows go up beside it, not through it. The legend keeps
the short names of the owners.

Three kinds of arrows, **all solid**; the importance is given by the thickness and the colour:

| Arrow | Meaning | Colour | Thickness |
| ----- | ------- | ------ | --------- |
| `dependsOn` | the feature at the end of the arrow is installed along with the other one | red `#e03131` | 3 |
| `installsAfter` | only an order, nothing is installed (concerns one feature, not two of Cleler's) | violet `#7048e8` | 1.5 |
| adapted from | the Cleler feature is a copy of the official one, kept up to date with it | dark grey `#495057` | 1.5 |

`dependsOn` is the main information, then "adapted from" and `installsAfter`, which have the same weight. Every arrow goes
**up**: it starts from the feature that needs something and ends on what it needs.

Colours of the blocks (stroke / fill, same colours for the frame of the group):

| Group | Stroke | Fill |
| ----- | ------ | ---- |
| anthropics | `#e8590c` | `#ffd8a8` |
| devcontainers | `#1971c2` | `#a5d8ff` |
| helpers4 | `#c2255c` | `#fcc2d7` |
| Cleler | `#2f9e44` | `#b2f2bb` |

A legend (arrows and colours) sits in the free area at the bottom right of the green frame, with the **same text size as the
blocks (18)**: keep it up to date, and as small as that allows.

## Rules of the layout

0. **It must stay readable in the root `README.md`**, where GitHub shows the image about 850 wide: keep the drawing around 1200
   wide or less (the text is then shown at about 13). To get there: cut a long name on two or three lines (at a `-`),
   share columns, and prefer a new row to a new column. Check it by rendering the drawing at 850 wide
   (`--scale 0.7`) and reading it.
0b. **Keep a minimum padding everywhere**, so that nothing touches anything else: at least **24** between two blocks and between
   two frames (the frame of `anthropics` and the one of `devcontainers` are 24 apart, not edge to edge), at least 24 between a
   frame and the frame that contains it, and at least 16 between a block and the frame it is in. This applies to the blocks
   of the Cleler frame and to the official ones alike.
1. **Blocks are aligned on rows.** In the Cleler frame, row 1 holds what the others depend on, row 2 what depends on row 1, and so
   on: *what is depended on is above, what depends is below*. A feature with no link (`alpine-fix-...`) takes the first
   free place of a row. Blocks are 54 high, as wide as their name needs (about 10 per character plus 40), their text is 18; a name longer than about
   15 characters goes on two lines (three for `alpine-fix-...`, a taller block). Names are the ids of the features.
2. **Keep the arrows readable by moving blocks, not by bending arrows.** A block that depends on another one can be shifted
   to the right of the one it depends on (as `common` and `github-dev` are), so that its arrows go up *between* two blocks of
   the row above instead of through one.
3. **Official blocks are placed above the block that is adapted from them**, with the same centre as the arrow that leaves
   it, so that an "adapted from" arrow is perfectly vertical. The official blocks that are only a dependency
   (`common-utils`, `git`) sit in the middle of the `devcontainers` frame.
4. **Where an arrow touches a block**:
   - it **leaves from the top** and **arrives on the bottom** of a block, as close as possible to the middle of that side (a
     small margin is fine to keep it natural);
   - when several arrows use the same side, they are taken **as a whole and centred on the side**: spread symmetrically
     around the middle, about 24 apart (less if the block is narrow), never all piled up in one point;
   - on a side, the arrows are in the order that avoids crossing: those that turn left on the left, those that turn right
     on the right; when two arrows turn the same way from the same block, the one with the lowest horizontal run is the
     outermost.
5. **Shape of an arrow**: vertical, then a horizontal run, then vertical again, with **rounded corners** (an Excalidraw
   *elbow arrow*, or a rounded arrow with a point before and after each corner). Never a diagonal.
6. **No overlap**: each arrow has its **own** horizontal run (its own height) and its own vertical lines, so two arrows are
   never drawn on top of each other. Short arrows between two rows of the Cleler frame use the gap between these rows. Longer ones
   (towards the official blocks) use the free height between the two frames, the farthest source on the highest run.
   Crossings are accepted when they cannot be avoided, but keep them few.
7. **Arrows are bound** to their blocks (drag the end of the arrow onto the block) so they follow when a block moves.
8. The title of the Cleler frame is at its **bottom left**, so that no arrow crosses the text.

## Add or change a feature in the drawing

1. Add (or move) the block in the right group and row (colour and size as above).
2. Draw its arrows: `dependsOn` red 3, `installsAfter` violet 1.5, "adapted from" grey 1.5, all solid, from its top to the bottom
   of the target.
3. Re-spread the arrows of the sides that received a new one (centred, 24 apart) and give the new arrows their own run.
4. Update the legend if a new kind of link is introduced.
5. Commit the drawing (the maintenance renders the SVG; render it yourself if you want to see it, below).

## Render the SVG (or PNG)

With the Excalidraw CLI (MIT, Node.js 22+), from the root of the repository:

```bash
.github/scripts/maintenance/render-graph.sh          # writes utils/internal-dependencies/graph/DEPENDENCY-GRAPH.svg
```

which runs `npx -y @excalidraw/cli@1.1.2 render <drawing> --out <svg>` (the version is pinned: the SVG must not change from
one run to the other). Use `--out something.png --scale 2` to get a PNG to look at (not committed).
The CLI drives a Chrome, Chromium, Edge or Firefox that is already installed, nothing is uploaded and no account is needed
([documentation](https://plus.excalidraw.com/docs/cli/rendering)). The runners of GitHub have Chrome.

In a container without browser, install one and point the CLI at it:

```bash
sudo apk add chromium                                   # Alpine; apt install chromium on Debian/Ubuntu
EXCALIDRAW_BROWSER_PATH=/usr/bin/chromium .github/scripts/maintenance/render-graph.sh
```
