# Day 5: Layout (Expanded, overflow, lists, MediaQuery, Stack)

## 60-second recap

Layout follows one rule: constraints go down, sizes go up, the parent sets the position. A Row or Column gives its non-flex children **unbounded** space along the main axis, and shares the leftover space among `Expanded` and `Flexible` children. That's why a long Text overflows a Row (it grows as wide as it wants) and why a ListView in a Column fails (the list can't size itself to unlimited height). `Expanded` fills its share (tight), `Flexible` takes up to its share (loose), and `flex` sets proportional weights. `ListView.builder` creates items on demand, while the default constructor takes all the child widgets up front. `MediaQuery` describes the whole screen, `LayoutBuilder` describes the space the parent gave this widget. A `Stack` layers children (last on top), `Positioned` places a child relative to the Stack's edges.

## Quick revision

| Concept              | One line                                                              | Why it matters                                                |
| -------------------- | --------------------------------------------------------------------- | ------------------------------------------------------------- |
| Main / cross axis    | Main is the layout direction (horizontal for Row), cross is the other | `mainAxisAlignment`, `crossAxisAlignment`, `mainAxisSize.min` |
| Non-flex children    | Get unbounded main-axis constraints                                   | Cause of Row overflow and the ListView-in-Column error        |
| `Expanded`           | `Flexible` with `FlexFit.tight`: must fill its share                  | Fill the remaining space                                      |
| `Flexible`           | `FlexFit.loose` (default): up to its share, may be smaller            | Let content shrink to fit                                     |
| `flex`               | Proportional weight of the leftover space                             | `flex: 2` gets twice `flex: 1`                                |
| `Spacer`             | An empty `Expanded`                                                   | Push widgets apart                                            |
| `ListView(children)` | All child widgets passed up front                                     | Small lists                                                   |
| `ListView.builder`   | Items created on demand as they scroll into view                      | Long or unknown-length lists                                  |
| `shrinkWrap: true`   | List sizes itself to its children                                     | Costly for long lists, loses laziness                         |
| `MediaQuery`         | Whole screen: size, orientation, padding, keyboard, brightness        | Screen-level decisions                                        |
| `LayoutBuilder`      | Constraints this widget got from its parent                           | Adaptive components                                           |
| `MediaQuery.sizeOf`  | Rebuilds only when the size changes                                   | Cheaper than `MediaQuery.of`                                  |
| `Stack`              | Layers children, last on top                                          | Badges, overlays                                              |
| `Positioned`         | Places relative to the Stack's edges, direct child of a Stack         |                                                               |

## Common layout errors

| Error                                    | Cause                                                        | Fixes                                                    |
| ---------------------------------------- | ------------------------------------------------------------ | -------------------------------------------------------- |
| RenderFlex overflowed                    | Child bigger than the space left in the main direction       | `Expanded` / `Flexible`, `Wrap`, scrolling, shorten text |
| Vertical viewport given unbounded height | `ListView` inside a `Column`                                 | `Expanded`, fixed height (`SizedBox`), or `shrinkWrap`   |
| Incorrect use of ParentDataWidget        | `Expanded` / `Positioned` not a direct child of Flex / Stack | Move it                                                  |
| Flex children with unbounded constraints | `Expanded` in a Column inside a scroll view                  | Remove `Expanded` or give a bounded height               |

## Traps and corrections

- **Q3:** you gave two fixes, and there is a third: a fixed height with `SizedBox`. Also be ready to explain _why_ `Expanded` works: it hands the list a real, bounded height from the leftover space.
- **Q4 (nuance):** with `ListView(children: [...])`, every child **widget** is created up front by your code. The framework still builds elements and render objects lazily for the visible items. `ListView.builder` avoids creating the widgets for off-screen items at all. If asked "does ListView build everything?", give this version.
- **Q2:** besides `Flexible` / `Expanded` and a fixed width, other fixes are `Wrap` (wraps onto the next line) and horizontal scrolling.
- **Q6:** be ready for follow-ups: `Positioned` must be a direct child of a Stack, the Stack sizes itself to its non-positioned children (if all are positioned it takes the biggest size its parent allows), and children that spill outside are clipped by default (`Clip.none` to allow overflow).
- **Q7:** the 100 / 100 / 200 answer assumes the Row has no non-flex siblings. If it did, the flex children would share only what's left after those were laid out.

## Experiments to run

1. Put a long `Text` in a `Row`, see the overflow, then fix it three ways: `Expanded`, `Flexible` with `TextOverflow.ellipsis`, and `Wrap`.
2. Put a `ListView` in a `Column`, see the error, then fix it with `Expanded`, then with a `SizedBox`, then with `shrinkWrap`.
3. Make a badge with a `Stack` and `Positioned` that sticks out of an icon, and see what changes with `clipBehavior: Clip.none`.

## Interview Q&A (say each in about 60 to 90 seconds)

**Q1. Expanded vs Flexible.** Both are used inside a Row, Column, or Flex to share leftover space. `Expanded` is `Flexible` with `FlexFit.tight`, so the child must fill its share. `Flexible` defaults to `FlexFit.loose`, so the child can take up to its share but may stay smaller. Both take a `flex` factor, so `flex: 2` gets twice the space of `flex: 1`. I use `Expanded` to fill the remaining space, like a text field next to a button, and `Flexible` when I want content to shrink to fit but not stretch, like long text next to an icon.

**Q2. Why a long Text overflows a Row.** A Row gives its non-flex children unbounded constraints along the main axis, so the Text sizes itself to its natural width, and if that exceeds the Row's width, you get a RenderFlex overflow. Fixes: wrap the Text in `Expanded` or `Flexible` so it gets a bounded width and can wrap or use `TextOverflow.ellipsis`, or constrain it with a `SizedBox`. `Wrap` or horizontal scrolling also work.

**Q3. ListView in a Column.** A Column gives its non-flex children unbounded height, but a ListView needs a bounded height for its viewport, so it throws the unbounded height error. Fixes: wrap the ListView in `Expanded` so it gets the remaining bounded height, give it a fixed height with a `SizedBox`, or use `shrinkWrap: true`. `shrinkWrap` makes it measure its children, so it's costly for long lists.

**Q4. ListView vs ListView.builder.** The default constructor takes a predefined list of widgets, so it suits small lists. `ListView.builder` takes `itemCount` and an `itemBuilder` and creates items lazily as they scroll into view, which reduces build time and memory for long or dynamic lists.

**Q5. MediaQuery vs LayoutBuilder.** `MediaQuery` gives whole-screen information: size, orientation, keyboard insets, padding, brightness. I use it for screen-level decisions. `LayoutBuilder` gives the constraints this widget received from its parent, and I use it for components that adapt to the space they're given. When I only need the size, `MediaQuery.sizeOf(context)` is cheaper than `MediaQuery.of(context)` because it rebuilds only when the size changes.

**Q6. Stack and Positioned.** A Stack layers its children, painted in order so the last is on top. Non-positioned children follow the Stack's `alignment`, top-start by default. `Positioned` places a child at set distances from the Stack's edges (top, bottom, left, right), and it must be a direct child of the Stack. Common uses are badges on icons, text over images, and floating buttons.

**Q7. Flex shares.** The total flex is 1 + 1 + 2 = 4, so each unit is 100 px: the children are 100, 100, and 200 px wide. This assumes the Row has no non-flex children. Otherwise the shares split only the remaining space.

## Recall plan (out loud, cover the page)

Tomorrow, in 3 days, in a week:

1. `Expanded` vs `Flexible`: the difference and a use for each.
2. Why does a ListView in a Column fail, and what are the three fixes?
3. `ListView` vs `ListView.builder`.
4. `MediaQuery` vs `LayoutBuilder`.
5. (Day 4) Constraints go down, sizes go up, parent sets position: why?
