/*
========================================================
   DART — DAY 10: EQUALITY, COLLECTIONS, DART 3
========================================================

Run ONE question at a time (Q2, Q3, Q4, Q5 are runnable).
Write your prediction BEFORE running the code.

========================================================
Q1. == AND hashCode
========================================================

"What does == do by default in Dart? Why should you override
== and hashCode together, and what breaks if you only
override ==?"

Your answer:
By default, Dart's == checks object identity for ordinary objects. Built-in types like String and int override it to provide value-based equality.

When implementing custom equality, we must override hashCode as well. HashMap and HashSet use hash codes to locate objects and == to compare them. If two objects 
are equal but have different hash codes, collections may fail to find an existing key or may store duplicate logical values

*/

/*
========================================================
Q2. PREDICT THE OUTPUT
========================================================
*/
import 'dart:io';

class P0 {
  P0(this.x, this.y);
  final int x, y;
}

class P1 {
  P1(this.x, this.y);
  final int x, y;
  @override
  bool operator ==(Object o) => o is P1 && x == o.x && y == o.y;
}

class P2 {
  P2(this.x, this.y);
  final int x, y;
  @override
  bool operator ==(Object o) => o is P2 && x == o.x && y == o.y;
  @override
  int get hashCode => Object.hash(x, y);
}

void q2() {
  print(P0(1, 2) == P0(1, 2));
  print([1] == [1]);
  print('${P1(1, 2) == P1(1, 2)} ${{P1(1, 2), P1(1, 2)}.length}');
  print('${P2(1, 2) == P2(1, 2)} ${{P2(1, 2), P2(1, 2)}.length}');
}
/*
Questions:
- What is the exact output?
- Why does the Set of P1 have a different length than the
  Set of P2?
- Why is [1] == [1] false?

Your answer:
output: 
false
false
true 2
true 1

When a class overrides ==, it should also override hashCode. HashSet and HashMap use hash codes to determine the bucket where an object belongs, then use 
equality to identify matching objects.

P1 overrides only ==, so two logically equal instances can have different hash codes. They may end up in different buckets and both get stored in the Set.

P2 overrides both methods, ensuring equal objects have equal hash codes. The Set can then identify the duplicate and store only one.

[1] == [1] is false because Dart Lists use identity-based equality by default, not content-based equality

*/

/*
========================================================
Q3. PREDICT THE OUTPUT — LAZY ITERABLES
========================================================
*/
void q3() {
  final nums = [1, 2, 3];
  final doubled = nums.map((n) {
    print('map $n');
    return n * 2;
  });
  print('created');
  print(doubled.first);
  print(doubled.toList());
}
/*
Questions:
- What is the exact output?
- Why did nothing print at the map line?
- Why does 'map 1' print twice?

Your answer:
output: 
created
map 1
2
map 1
map 2
map 3
[2, 4, 6]

In Dart, map returns a lazy Iterable. Its callback isn't executed when the map operation is created. It executes when we iterate over the
Iterable or request an element.

In this example, .first evaluates only the first element. Later, .toList() iterates from the beginning and evaluates all elements again. That's why map 1 prints twice.

Lazy Iterables don't cache transformed results. If I need to evaluate the transformation once and reuse the results, I can call toList().

*/

/*
========================================================
Q4. LIVE CODING — VALUE EQUALITY
========================================================

Write a User class with id (int) and name (String), both final,
with == and hashCode overridden (use Object.hash). Prove it
works: two Users with the same fields are ==, and a Set holding
both has length 1.

Then answer:
- Which fields would be dangerous to use in hashCode if they
  were mutable, and why?
- How would you get the same result with Equatable?

Write your code below:
*/
class User {
  final int id;
  final String name;
  const User(this.id, this.name);

  @override
  bool operator ==(Object o) => o is User && id == o.id && name == o.name;

  @override
  int get hashCode => Object.hash(id, name);
}

void q4() {
  print(User(3, "test") == User(3, "test"));
  print({User(3, "test"), User(3, "test")}.length);
}
/*
Your answer:
Mutable fields: Fields used in equality and hash calculations should not change while an object is stored in a HashSet or used as a HashMap key. Otherwise, 
lookups can fail because the object's hash code changes.

Equatable: Extend Equatable and override its props getter with the fields that determine equality. Equatable handles == and hashCode automatically.

*/

/*
========================================================
Q5. LIVE CODING — RECORD AND SEALED
========================================================

1. Write a function that returns (min, max) of a List<int> as a
   record, and destructure the result.
2. Write a sealed class Result with Success(data) and
   Failure(error), and a function that returns a String using
   a switch expression.

Then answer:
- What happens if you add a third subtype and don't update
  the switch? Why is that useful?

Write your code below:
*/

int findMax(List<int> nums) {
  int max = 0;
  for (int i = 0; i < nums.length; i++) {
    if (nums[i] > max) {
      max = nums[i];
    }
  }
  return max;
}

int findMin(List<int> nums) {
  int min = 0;
  for (int i = 0; i < nums.length; i++) {
    if (nums[i] < min) {
      min = nums[i];
    }
  }
  return min;
}

sealed class Result {}

class Success extends Result {
  Success(this.data);
  final String data;
}

class Failure extends Result {
  Failure(this.data);
  final String data;
}

String show(Result r) => switch (r) {
  Success(:final data) => 'ok $data',
  Failure(:final data) => 'err $data',
};

void q5() {
  List<int> nums = [2, 1, 5, 7, 9];
  (int, int) maxMin(List<int> nums) => (findMax(nums), findMin(nums));
  final (max, min) = maxMin(nums);
  print('min: $min, max: $max');
  show(Success("ok"));
}
/*
Your answer:

A sealed class restricts its subtypes, allowing Dart to know the possible variants at compile time. When I use a switch expression with a sealed class, 
Dart checks exhaustiveness. If I add another subtype but don't handle it, the compiler reports an error. This prevents missing cases and makes code easier 
to maintain when the state model changes.

*/

/*
========================================================
Q6. SCENARIO — THE BLOC THAT WON'T UPDATE
========================================================

  // inside a Bloc handler
  state.items.add(newItem);
  emit(state.copyWith(items: state.items));

The UI doesn't update after adding an item.

Questions:
- Why doesn't it update? (think about Equatable and the list)
- How do you fix it?
- What would the opposite bug look like (UI rebuilding when
  nothing changed)?

Your answer:

The UI doesn't update because we're mutating the existing list instead of creating a new one. Since Equatable compares the old and new states, and both contain 
the same mutated list reference, they can be considered equal, causing Bloc to suppress the emission.

I would use immutable updates, such as [...state.items, newItem], and ensure the list is included in Equatable's props.

The opposite problem is unnecessary state emissions and rebuilds when nothing meaningfully changes, usually because value equality isn't implemented correctly.

*/

/*
========================================================
Q7. COLLECTIONS AND IMMUTABILITY
========================================================

Questions:
- When would you use a List, a Set and a Map? What does a Set
  rely on to keep items unique?
- What is the difference between final, const and
  List.unmodifiable for a list?
- What is a shallow copy, and how can it bite you?

Your answer:
- List: Ordered collection that allows duplicates and supports index-based access.
Set: Collection of unique elements. It uses hashCode and == to maintain uniqueness.
Map: Stores key-value pairs with unique keys

- final prevents reassignment but allows modification of the List.
const creates a compile-time constant immutable List.
List.unmodifiable creates a new List whose structure cannot be modified at runtime.

- A shallow copy creates a new collection but retains references to the original objects inside it. Therefore, modifying a nested mutable object through the copied 
collection also affects the original collection. To avoid this, we can use immutable objects and create new instances when updating nested data.

*/

void main() {
  // Run ONE question at a time.
  // q2();
  // q3();
  // q4();
  // q5();
}
