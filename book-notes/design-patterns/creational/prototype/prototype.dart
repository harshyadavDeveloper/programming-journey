// Prototype (Creational pattern)
// Run: dart run prototype.dart
//
// Idea: copy an existing, already-configured object instead of building a
// new one from scratch. The object knows how to copy itself via clone().

// ---------------------------------------------------------------
// PROTOTYPE INTERFACE: the only thing the client needs to know
// ---------------------------------------------------------------
abstract interface class Prototype<T> {
  T clone();
}

class Weapon {
  String name;
  int damage;
  Weapon(this.name, this.damage);

  Weapon copy() => Weapon(name, damage);
}

// CONCRETE PROTOTYPE: copies itself, including its nested objects.
class Npc implements Prototype<Npc> {
  String name;
  int health;
  final Weapon weapon; // nested mutable object  -> must be copied
  final List<String> inventory; // nested mutable list -> must be copied

  Npc(this.name, this.health, this.weapon, this.inventory);

  @override
  Npc clone() => Npc(
    name,
    health,
    weapon.copy(), // DEEP copy: a new Weapon, not the same one
    List<String>.of(inventory), // new list (Strings are immutable, so fine)
  );

  @override
  String toString() =>
      'Npc($name, hp: $health, ${weapon.name}:${weapon.damage}, items: $inventory)';
}

// Pretend this is expensive: reads files, parses data, calls the network...
Npc loadGoblinFromConfig() {
  print('  ...loading goblin data (expensive)...');
  return Npc('Goblin', 50, Weapon('Club', 5), ['potion']);
}

// ---------------------------------------------------------------
// GOTCHA: a SHALLOW copy shares nested objects with the original
// ---------------------------------------------------------------
class ShallowNpc {
  String name;
  final List<String> inventory;
  ShallowNpc(this.name, this.inventory);

  ShallowNpc clone() => ShallowNpc(name, inventory); // BUG: same list object
}

// ---------------------------------------------------------------
// PROTOTYPE REGISTRY: a store of ready-made prototypes
// ---------------------------------------------------------------
class NpcRegistry {
  final Map<String, Npc> _prototypes = {};

  void register(String key, Npc prototype) => _prototypes[key] = prototype;

  Npc create(String key) {
    final prototype = _prototypes[key];
    if (prototype == null) throw ArgumentError('No prototype named $key');
    return prototype.clone();
  }
}

// ---------------------------------------------------------------
// DART IDIOM: copyWith = "copy, then change a few fields"
// (TextStyle.copyWith and ThemeData.copyWith in Flutter work this way)
// ---------------------------------------------------------------
class Settings {
  final String theme;
  final int fontSize;
  const Settings(this.theme, this.fontSize);

  Settings copyWith({String? theme, int? fontSize}) =>
      Settings(theme ?? this.theme, fontSize ?? this.fontSize);

  @override
  String toString() => 'Settings($theme, $fontSize)';
}

void main() {
  print('--- BAD: rebuild from scratch every time ---');
  for (var i = 0; i < 3; i++) {
    loadGoblinFromConfig(); // the expensive load runs 3 times
  }

  print('\n--- PROTOTYPE: build once, clone many ---');
  final prototype = loadGoblinFromConfig(); // expensive load runs ONCE
  final army = List.generate(
    3,
    (i) => prototype.clone()..name = 'Goblin ${i + 1}',
  );
  army.forEach(print);

  print('\n--- DEEP copy: changing one clone leaves the others alone ---');
  army[0].inventory.add('gold');
  army[0].weapon.damage = 99;
  print(army[0]); // changed
  print(army[1]); // untouched
  print(prototype); // untouched

  print('\n--- GOTCHA: shallow copy shares nested data ---');
  final a = ShallowNpc('Goblin', ['potion']);
  final b = a.clone();
  b.inventory.add('gold');
  print(a.inventory); // [potion, gold]  <- the ORIGINAL changed too!

  print('\n--- REGISTRY: ask for a copy by name ---');
  final registry = NpcRegistry()..register('goblin', prototype);
  print(registry.create('goblin'));

  print('\n--- Dart idiom: copyWith ---');
  const base = Settings('light', 14);
  print(base.copyWith(theme: 'dark')); // Settings(dark, 14)
}
