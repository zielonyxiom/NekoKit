# Ready systems

Rules for things that many games need, without parts, screens or saving. Twenty-three files, no libraries, each with its use in the first lines.
What they are for, how to connect them, sets per genre: [guide 42](https://github.com/zielonyxiom/NekoKit/blob/main/docs/playbook/42-READY-SYSTEMS.md).

```console
gamekit.cmd system                          the list
gamekit.cmd system Quests,Daily ..\MyGame   into a game
cd base && lune run ../systems/run.luau         the tests
```

`SystemsService.luau` connects them with the saving of the starter game.

Tested outside of the engine, and all but `Events`, `Together` and `Wishes` ran in Studio (December 2026). Not yet played in a finished game with many players.

<!-- nekokit -->
```text
 /\_/\ /\_/\ /\_/\
( o.o | ^.^ | -.- )   NekoKit
 > ^ < > ^ < > ^ <    github.com/zielonyxiom/NekoKit
```
