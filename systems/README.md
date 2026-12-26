# Ready systems

Rules for things that many games need, without parts, screens or saving. Fifteen files, no libraries, each with its use in the first lines.
What they are for, how to connect them, sets per genre: [guide 42](https://github.com/zielonyxiom/NekoKit/blob/main/docs/playbook/42-READY-SYSTEMS.md).

```console
gamekit.cmd system                          the list
gamekit.cmd system Quests,Daily ..\MyGame   into a game
luau systems/run.luau                       the tests
```

`SystemsService.luau` connects them with the saving of the starter game.

Tested outside of the engine. Not yet played in a game in Studio in this form.

<!-- nekokit -->
```text
   /\_/\
 _( o.o )_    NekoKit
|__u___u__|   github.com/zielonyxiom/NekoKit
```
