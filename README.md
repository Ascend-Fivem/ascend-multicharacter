# ascend-multicharacter

Several characters for each player, for `ascend-base`, on ZexM.

It needs `ascend-base`, `ox_lib` and the database (`zex_sql`), started before it. With `zex_character`, each character also has its own look:

```cfg
ensure zex_character
ensure ascend-multicharacter
```

As long as it runs, `ascend-base` lets the players choose. Without it, their last character is loaded, as before.

It makes its table `ascend_looks` by itself. The characters that are already in the table `players` are kept, with their look.

## For the players

- When they join, they see their characters. A click on one shows it, with its clothes. The green button, or a double click, plays it where it was left.
- **+** makes a new one: name, nationality, gender and date of birth. Then the screen of `zex_character` opens to choose the person and the clothes. The starter items of `ascend-base` are in the inventory.
- A character without a look yet gets that screen the first time it is played.
- The red button deletes a character for good, with its money, its items and its vehicles.
- They are alone in their own world while they choose.

## Commands

| Command | Who | What |
|---|---|---|
| `/logout` | admin | Goes back to the choice of the character. Not in a vehicle, not while down |
| `/deletechar <citizen id>` | god | Deletes the character of a player, even if they are playing it: they are sent out |
| `/closeNUI` | everybody | Closes the window if it stays open while they play |

## Settings

They are in `config.lua`: where the players stand and the camera, how many characters each one can have, the delete button, the ages. The names have 2 to 16 letters, without the words of `data/badwords.json`. The countries are in `data/countries.json`.

The language is the one of `qb_locale`. A text that is not translated yet is shown in English.

## For your scripts

After `Ascend.Player.Logout(source)`, this shows the choice again:

```lua
TriggerClientEvent('ascend-multicharacter:client:chooseChar', source)
```

`zex_character` only keeps one look for each player, in its table `zex_character`: the one of the character they play. The others wait in `ascend_looks`. To read the look of the one they play, use `exports.zex_character:GetCharacter(source)`.

## What is not here any more

`ascend-spawn`, `ascend-apartments`, `ascend-houses` and `ascend-clothing` are not on this server: a new character arrives at `Ascend.Config.DefaultSpawn`, the others where they were left. So `Config.SkipSelection` is gone.

# License

    Ascend Framework
    Copyright (C) 2021 Joshua Eger

    This program is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 3 of the License, or
    (at your option) any later version.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <https://www.gnu.org/licenses/>
