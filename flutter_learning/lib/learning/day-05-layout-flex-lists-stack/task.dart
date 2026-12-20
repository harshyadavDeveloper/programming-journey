/*
========================================================
   FLUTTER — DAY 05: LAYOUT
   (Expanded VS Flexible, OVERFLOW ERRORS, ListView,
    MediaQuery VS LayoutBuilder, Stack)
========================================================

Rules:
- Answer from memory, without looking at the lesson.
- Each answer is 2 to 4 sentences, in your own words.
- If you blank, write "blank". That tells me what to re-teach.
- Lead with the answer in your first sentence.
- After checking, mark each answer: solid / shaky / missed.
- About 35 to 40 minutes in total.

Most asked in interviews: Q1, Q3, Q5.

========================================================
Q1. Expanded VS Flexible (MOST ASKED)
========================================================

"What is the difference between Expanded and Flexible, and when
do you use each?"

Your answer:
Both `Expanded` and `Flexible` are used inside a `Flex` layout, such as `Row` and `Column`, to control how children occupy the available space.
The main difference is that `Expanded` uses `FlexFit.tight`, which forces its child to fill all the space allocated to it.
Whereas `Flexible` uses `FlexFit.loose` by default, allowing its child to occupy up to its allocated space without forcing it to fill everything.
Both support the `flex` property, which distributes available space proportionally. For example, `flex: 2` gets twice the space of `flex: 1`.
I use `Expanded` when I want a widget to fill the remaining space, and `Flexible` when I want a widget to have room to grow but also allow it to remain smaller.

========================================================
Q2. WHY A LONG TEXT OVERFLOWS A ROW
========================================================

"Why does a long Text inside a Row overflow? Explain it with the
constraints rule, and give two fixes."

Your answer:
A long Text inside a Row overflows because Row initially gives its non-flexible children unbounded horizontal constraints.
As a result, the Text tries to occupy its natural content width, and if that exceeds the available width of the Row, we get a RenderFlex overflow error.
There are two common ways to fix this.
First, wrap the Text with Flexible or Expanded so it receives bounded width constraints and can wrap or truncate accordingly.
Second, explicitly constrain its width using a SizedBox or ConstrainedBox.
If I want to display the complete text, I allow it to wrap. If I want to restrict it to one line, I can use TextOverflow.ellipsis.


========================================================
Q3. LISTVIEW INSIDE A COLUMN (MOST ASKED)
========================================================

"Why does a ListView inside a Column throw an unbounded height
error, and what are the ways to fix it?"

Your answer:
A Column gives unbounded height constraints to its non-flexible children during its initial layout pass.
A ListView, however, needs a bounded height to determine how much space its viewport should occupy. This mismatch causes the unbounded height error.
There are two common ways to fix this.
First, wrap the ListView with Expanded or Flexible so it gets a bounded height from the remaining available space.
Second, use `shrinkWrap: true`, which makes the ListView size itself based on its content instead of expanding to fill the available space.
However, shrinkWrap can be less efficient for large lists because it may require measuring more children, so Expanded is generally preferred when working with a fixed 
available viewport.


========================================================
Q4. LISTVIEW VS LISTVIEW.BUILDER
========================================================

"What is the difference between ListView and ListView.builder,
and why does it matter?"

Your answer:

The main difference between ListView and ListView.builder is how their children are created.
The default ListView constructor takes a predefined list of widgets, making it suitable for smaller lists where the items are already known.
Whereas ListView.builder takes an itemCount and an itemBuilder callback, and lazily builds children as they are needed during scrolling.
This makes ListView.builder more efficient for large or dynamic lists because it avoids building all the list items upfront, reducing initial build time and memory usage.
So, I generally use ListView for small, predefined lists and ListView.builder for large or dynamically generated lists.


========================================================
Q5. MediaQuery VS LayoutBuilder (MOST ASKED)
========================================================

"What does MediaQuery give you, what does LayoutBuilder give you,
and when do you use which?"

Your answer:
MediaQuery provides information about the overall application window, such as screen size, orientation, keyboard insets, padding and brightness.
I use it when making screen-level decisions, like adjusting a layout for different screen sizes.
On the other hand, LayoutBuilder provides the constraints available to a particular widget from its parent, such as minimum and maximum width and height.
I use it when building reusable components that need to adapt to the space available to them, rather than the overall screen size.
One important thing is that `MediaQuery.sizeOf(context)` is more efficient than `MediaQuery.of(context)` when I only need the screen size, because it rebuilds specifically 
when that dependency changes.


========================================================
Q6. STACK AND POSITIONED
========================================================

"How does a Stack position its children, and what does
Positioned do?"

Your answer:
Stack is a Flutter widget that allows us to place multiple children on top of each other.
The children are painted in the order they are provided, so the last child appears on top of the previous ones.
By default, non-positioned children are aligned according to the Stack's alignment property, which is top-start by default.
Positioned is used to place a child at specific distances from the Stack's edges using properties like top, bottom, left and right.
Common use cases include displaying badges over icons, text over images and floating buttons over content.


========================================================
Q7. CALCULATE: FLEX SHARES
========================================================

Row(
  children: [
    Expanded(child: Text('Hello')),
    Expanded(child: Text('World')),
    Expanded(flex: 2, child: Text('!')),
  ],
)

"If the Row is 400 px wide, how wide is each child, and why?"

Your answer:
The total flex value is 1 plus 1 plus 2, which equals 4.
Since the Row has 400 pixels of available width, each flex unit gets 100 pixels.
Therefore, the first child gets 100 pixels, the second gets 100 pixels, and the third gets 200 pixels because its flex value is 2.
This is because Expanded distributes the available space proportionally based on the flex values of its children.


========================================================
RECALL PLAN (out loud, cover the page)
========================================================

Tomorrow, in 3 days, in a week:
1. Expanded vs Flexible: the difference and a use for each.
2. Why does a ListView in a Column fail, and the fixes?
3. ListView vs ListView.builder.
4. MediaQuery vs LayoutBuilder.
5. (Day 4) Constraints go down, sizes go up, parent sets position.
*/
