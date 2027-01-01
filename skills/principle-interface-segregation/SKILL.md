---
name: principle-interface-segregation
description: "Apply when shaping an interface, parameter object, config, or module export that has more than one caller, or when a caller depends on far more than it uses. Give each kind of caller only what it needs."
disable-model-invocation: true
---

# Interface Segregation

Callers should not depend on things they do not use. Otherwise a change made for one caller reaches all of them.

- **Start from the callers.** List what each caller uses. Where the lists barely overlap, make separate interfaces, each named for the caller's role.
- **Apply it beyond classes.** A function that needs two fields takes two fields, not the whole record. The same goes for config objects, clients, and package dependencies.
- **Split the interface first, the object only if it divides.** One object can serve several narrow interfaces when they share state. If the state divides too, make two objects.
- **Stop where callers agree.** Callers that use the same methods share one interface. One interface per method is only more to read.

Test: change one method's signature. Callers that never use it should need no edit, no rebuild, and no new stub in their tests.
