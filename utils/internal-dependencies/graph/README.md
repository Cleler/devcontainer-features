# Dependency graph (Excalidraw)

The same graph as the Mermaid one of the [root README](../../../README.md#dependency-graph), drawn by hand in
[Excalidraw](https://excalidraw.com) so that it stays readable:

| File | What |
| ---- | ---- |
| `DEPENDENCY-GRAPH.excalidraw` | the drawing (the source: edit this one) |
| `DEPENDENCY-GRAPH.png` | its export (generated: never edit it, regenerate it) |

**The drawing and the PNG are part of the change of a feature**, like the Mermaid graph of the root `README.md`: when a PR adds
or removes a feature, a `dependsOn`, an `installsAfter` or an official source, it updates the Mermaid graph, the Excalidraw
drawing **and the PNG**, all in the same PR. If the `.excalidraw` changes, the PNG is regenerated and committed with it.

Edit the drawing with the VS Code extension `pomdtr.excalidraw-editor` (it opens `*.excalidraw`) or on excalidraw.com
(*Open*, then save the file back here).

## What is drawn

Two worlds, one above the other:

- **Official versions** (top, grey dashed frame): the official features our features are based on or depend on, one dashed
  frame per owner (`anthropics`, `devcontainers`, `helpers4`).
- **Ours** (bottom, green frame `Cleler/devcontainer-features`): our features.

Three kinds of arrows, **all solid**; the importance is given by the thickness and the colour:

| Arrow | Meaning | Colour | Thickness |
| ----- | ------- | ------ | --------- |
| `dependsOn` | the feature at the end of the arrow is installed along with the other one | red `#e03131` | 3 |
| `installsAfter` | only an order, nothing is installed (concerns one feature, not two of ours) | violet `#7048e8` | 1.5 |
| adapted from | our feature is a copy of the official one, kept up to date with it | dark grey `#495057` | 1.5 |

`dependsOn` is the main information, then "adapted from" and `installsAfter`, which have the same weight. Every arrow goes
**up**: it starts from the feature that needs something and ends on what it needs.

Colours of the blocks (stroke / fill, same colours for the frame of the group):

| Group | Stroke | Fill |
| ----- | ------ | ---- |
| anthropics | `#e8590c` | `#ffd8a8` |
| devcontainers | `#1971c2` | `#a5d8ff` |
| helpers4 | `#c2255c` | `#fcc2d7` |
| ours | `#2f9e44` | `#b2f2bb` |

A legend (arrows and colours) sits in the free area at the bottom right of the green frame: keep it up to date and as small
as its text allows.

## Rules of the layout

1. **Blocks are aligned on rows.** In our frame, row 1 holds what the others depend on, row 2 what depends on row 1, and so
   on: *what is depended on is above, what depends is below*. A feature with no link (`alpine-fix-...`) takes the first
   free place of a row. All our blocks are 240 wide and 48 high (a long name goes on two lines); official blocks are as wide as
   their name needs. Names are the ids of the features.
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
   never drawn on top of each other. Short arrows between two rows of ours use the gap between these rows. Longer ones
   (towards the official blocks) use the free height between the two frames, the farthest source on the highest run.
   Crossings are accepted when they cannot be avoided, but keep them few.
7. **Arrows are bound** to their blocks (drag the end of the arrow onto the block) so they follow when a block moves.
8. The title of our frame is at its **bottom left**, so that no arrow crosses the text.

## Add or change a feature in the drawing

1. Add (or move) the block in the right group and row (colour and size as above).
2. Draw its arrows: `dependsOn` red 3, `installsAfter` violet 1.5, "adapted from" grey 1.5, all solid, from its top to the bottom
   of the target.
3. Re-spread the arrows of the sides that received a new one (centred, 24 apart) and give the new arrows their own run.
4. Update the legend if a new kind of link is introduced.
5. Regenerate the PNG (below) and commit both files, with the Mermaid graph of the root `README.md`.

## Export the PNG (or SVG)

From the root of the repository:

```bash
# once: the browser used by the exporter (Playwright's Firefox)
npx playwright install firefox

# PNG (scale 2, white background, no scene embedded)
npx -y excalidraw-brute-export-cli \
  -i utils/internal-dependencies/graph/DEPENDENCY-GRAPH.excalidraw \
  -o utils/internal-dependencies/graph/DEPENDENCY-GRAPH.png \
  -f png -b true -d false -e false -s 2 --headless true

# SVG instead: same command with -f svg and a .svg output
```

The exporter drives the real Excalidraw web app in a headless Firefox, so the image is what Excalidraw shows, and it needs
network access. Commit the new `DEPENDENCY-GRAPH.png` with the `.excalidraw`.

> **Not on Alpine.** Playwright's Firefox is a glibc build: it does not start in an Alpine container (`spawn ... ENOENT`).
> Run the export on the host or in a Debian/Ubuntu container, or export by hand from Excalidraw (*Export image*: PNG, scale
> 2x, background on, "embed scene" off).
