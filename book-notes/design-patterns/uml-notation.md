# UML Notation Cheat Sheet

Quick reference for reading and drawing the class diagrams in this repo. Diagrams are written in Mermaid (renders on GitHub), with an ASCII version for plain-text viewers.

**Read an arrow from the source (A) to the target (B).** The head sits at the thing that is used, known, or inherited from.

---

## 1. Reading a class box

```
+---------------------+
|     BankAccount     |   <- class name
+---------------------+
| - balance: double   |   <- fields (state)
| + owner: String     |
+---------------------+
| + deposit(amount)   |   <- methods (behavior)
| - audit()           |
+---------------------+
```

| Mark            | Meaning                          | Dart                                         |
| --------------- | -------------------------------- | -------------------------------------------- |
| `+`             | public                           | normal name                                  |
| `-`             | private                          | `_name` (private to the file, not the class) |
| `#`             | protected                        | no keyword in Dart                           |
| `<<interface>>` | only method signatures, no state | `abstract interface class`                   |
| `<<abstract>>`  | cannot be instantiated           | `abstract class`                             |

```mermaid
classDiagram
    class BankAccount {
        -double balance
        +String owner
        +deposit(amount)
        -audit()
    }
    class Payable {
        <<interface>>
        +pay()
    }
```

---

## 2. The six relations (weakest to strongest)

Memory trick: **Use, Know, Have, Own, Promise, Be**.

```
Dependency      A - - - - - >  B     dashed line, open arrow       "A uses B"
Association     A ---------->  B     solid line, open arrow        "A knows B"
Aggregation     A <>--------->  B    hollow diamond at A           "A has B"
Composition     A <#>-------->  B    filled diamond at A           "A owns B"
Implementation  A - - - - - -|> B    dashed line, hollow triangle  "A promises B's methods"
Inheritance     A ----------|> B     solid line, hollow triangle   "A is a B"
```

| Relation       | Mermaid     | Test question                   | How it looks in Dart                                    |
| -------------- | ----------- | ------------------------------- | ------------------------------------------------------- |
| Dependency     | `A ..> B`   | Does A only touch B briefly?    | B appears in a parameter, local variable or return type |
| Association    | `A --> B`   | Does A keep a reference to B?   | `final B b;` as a field                                 |
| Aggregation    | `A o-- B`   | Does B live on if A is deleted? | B is **passed in** through the constructor              |
| Composition    | `A *-- B`   | Does B die with A?              | A **creates** B itself (`B()` inside A)                 |
| Implementation | `A ..\|> B` | Does A fulfil an interface B?   | `class A implements B`                                  |
| Inheritance    | `A --\|> B` | Is A a kind of B?               | `class A extends B`                                     |

Mixins (`with`) have no official arrow. Draw them like implementation and label them `<<mixin>>`.

---

## 3. All six in one diagram

```mermaid
classDiagram
    class Payable {
        <<interface>>
        +pay()
    }
    Professor ..> Course : dependency
    Professor --> Student : association
    Department o-- Professor : aggregation
    University *-- Department : composition
    Professor ..|> Payable : implementation
    Professor --|> Person : inheritance
```

---

## 4. Multiplicity and labels

Numbers near the line say how many objects take part.

| Mark   | Meaning                |
| ------ | ---------------------- |
| `1`    | exactly one            |
| `0..1` | zero or one (optional) |
| `*`    | zero or many           |
| `1..*` | one or many            |

```mermaid
classDiagram
    Department "1" o-- "*" Professor : employs
    Order "1" *-- "1..*" OrderLine : contains
```

Read it as: one Department employs many Professors. The label after the colon is a short verb describing the link.

---

## 5. Common mistakes

1. **The diamond sits on the whole side** (A, the owner), not on the part.
2. **The hollow triangle points at the parent or interface**, never at the child.
3. **Dashed vs solid**: dashed lines are the looser links (dependency, implementation). Solid lines are lasting ones (association, inheritance).
4. **Aggregation vs composition**: ask "if I delete A, does B still make sense?" Yes means aggregation, no means composition.
5. **Arrowheads on diamonds**: the book draws an open arrow after the diamond. Standard UML often leaves it out. Both mean the same.
6. **Dependency is not association**: a method parameter is a dependency. Only a stored field is an association.

---

## 6. Mermaid syntax cheat sheet (copy and paste)

```
classDiagram
    A ..> B          %% dependency
    A --> B          %% association
    A o-- B          %% aggregation (diamond on A)
    A *-- B          %% composition (diamond on A)
    A ..|> B         %% implementation
    A --|> B         %% inheritance
    A "1" --> "*" B : label     %% multiplicity + label

    class A {
        <<interface>>           %% stereotype
        -privateField
        +publicMethod()
    }
```

---

## 7. Practice

1. Draw the `Transport`, `Engine` and `Driver` example from the design principles note. Which relations appear?
2. Draw `Cat`, `Dog`, `Animal` and `Organism` from the OOP basics note.
3. Open the structure diagram of any pattern chapter and name every arrow in it using this sheet.

Related notes: `00-foundations/relations-between-objects.md` (the six relations with Dart examples).
