# Auto Ingredients

<img src="AutoIngredients_1.0.0/thumbnail.png" alt="Auto Ingredients" width="112" align="right">

Auto Ingredients is a Factorio 2.1 mod that converts a new logistic request into requests for the recipe’s direct ingredients. It works in personal logistics, requester chests and buffer chests. With Space Age, you can also use it in a space platform hub.

[Download v1.0.0](https://github.com/savva9/AutoIngradients-FactorioMod/releases/download/v1.0.0/AutoIngredients_1.0.0.zip) · [Changelog](AutoIngredients_1.0.0/changelog.txt) · [MIT license](LICENSE)

## Install and try it

1. Download **AutoIngredients_1.0.0.zip** from the release. Keep the archive intact and place it in your Factorio mods folder. The default Windows location is `%APPDATA%\Factorio\mods`.
2. Restart Factorio and check that **Auto Ingredients** is enabled in **Mods**.
3. Click **Ingredient requests** on the shortcut bar. Look for the gear with three arrows. The button stays highlighted while the mode is on.
4. Add a new request in an empty slot, set a positive minimum and confirm. Toggle the shortcut off when you want to request finished items again.

![Ingredient requests enabled on the shortcut bar, highlighted in yellow](screenshots/shortcut.png)

## What changes in the group

These examples use standard recipes. The numbers are request quantities.

| Where | New request | Result |
| --- | --- | --- |
| Personal inventory | 10 transport belts | 5 iron plates and 5 iron gear wheels. An existing request for 20 matching iron plates increases to 25. |
| Requester chest | 10 processing units | 200 electronic circuits and 20 advanced circuits. With barrel requests enabled, the group also requests 1 sulfuric acid barrel. |

The mod expands one recipe level. For example, the circuits in the second row stay as circuits. Matching requests in the same group increase in place when the item and exact quality match.

**Personal logistics**

![Personal logistics with two rows of requests and an empty slot in each row](screenshots/personal-logistics.png)

**Ingredient requests with legendary quality**

![Four ingredient requests marked with the orange legendary quality badge](screenshots/quality.png)

## Per-player settings

| Setting | Default | Effect when enabled |
| --- | --- | --- |
| **Fill from the first slot** | Off | Start at the first free slot in the group. Otherwise, start at the slot you selected. Both modes skip occupied slots. |
| **Request fluids in barrels** | Off | Request whole, normal-quality barrels for supported fluids, rounding up. Other fluids are skipped. |

![Auto Ingredients settings with Request fluids in barrels and Fill from the first slot both unchecked](screenshots/settings.png)

## Recipe selection

When multiple researched recipes have requestable ingredients, the picker previews each option. The new slot stays empty until you choose. **Keep original request** restores the finished item. **Cancel** leaves the slot empty.

For **100 uranium-238**, the picker shows the ingredients for each recipe and warns that the Kovarex enrichment process consumes more uranium-238 than it returns.

![Recipe choices for 100 uranium-238 with a warning under Kovarex enrichment](screenshots/uranium-238.png)

- A single eligible recipe normally applies immediately. Recipes that return no net gain of the requested item still prompt for confirmation.
- When no recipe is unlocked, the mod tries one fallback recipe. If it finds no requestable ingredients, it keeps the original request.
- Calculations use average output for random products. Actual yields can vary. For recipes that consume and return the requested item, the calculation assumes that returned inputs are reused.

## Source and tests

- [Recipe calculations](AutoIngredients_1.0.0/ingredients.lua) cover outputs, quality and barrel conversion.
- [Request handling](AutoIngredients_1.0.0/control.lua) controls slot placement and merging.
- [Recipe picker](AutoIngredients_1.0.0/picker.lua) handles previews and selection.
- [Test instructions](tests/README.md) cover the base game and Space Age. The scripted checks passed on Factorio 2.1.25 in both configurations. They exercise the request logic without automating the game UI.
