# Auto Ingredients

<img src="AutoIngredients_1.0.0/thumbnail.png" alt="Auto Ingredients" width="112" align="right">

[Download Auto Ingredients 1.0.0](https://raw.githubusercontent.com/savva9/AutoIngradients-FactorioMod/main/AutoIngredients_1.0.0.zip) · [Changelog](AutoIngredients_1.0.0/changelog.txt) · [MIT License](LICENSE)

**Auto Ingredients turns a single logistic request into a shopping list for the recipe.** Choose the item and how many you want to craft. The mod calculates the ingredients and adds them to the same logistic group.

Works in **Factorio 2.1** with or without Space Age.

## Installation

1. Download **AutoIngredients_1.0.0.zip** using the link above.
2. Put the unopened ZIP in your Factorio mods folder. On Windows, open `%APPDATA%\Factorio\mods` in File Explorer.
3. Restart Factorio and check that **Auto Ingredients** is enabled in **Mods**.

The GitHub **Download ZIP** button packages the entire repository. Use the mod archive linked above for installation.

## Examples

### Personal inventory

Want to handcraft **10 transport belts**? Open your inventory and add a personal logistic request for 10 belts. With the standard recipe, each craft makes two belts, so your robots will bring **5 iron plates** and **5 iron gear wheels**. If the group already requests 20 iron plates, that request increases to 25 in the same slot.

### Requester chest

To supply an assembling machine, request **10 processing units** in a requester chest. The standard recipe gives you requests for **200 electronic circuits** and **20 advanced circuits**. Enable barrel requests to include **1 barrel of sulfuric acid**. You will need to empty the barrel before feeding the acid into the machine.

## How to use

1. Click **Ingredient requests** on the shortcut bar (the gear with three arrows). If the button is hidden, use the shortcut bar’s three-dot menu.
2. Add a new request in personal logistics, a requester chest or a buffer chest. Choose the item and quantity. If Quality is enabled, you can also select a quality.
3. Confirm with the green checkmark. If several researched recipes have requestable ingredients, pick a recipe to replace the item in the same group. A single eligible recipe is applied immediately.

The shortcut stays highlighted while the mode is active. Toggle it off to request finished items again. Each player controls their own mode.

## How quantities work

- The mod accounts for recipe output and rounds each ingredient up to a whole item. For example, 5 copper cables require 3 copper plates.
- Only one recipe level is expanded. A request for processing units stops at circuits, even if you can craft those circuits yourself.
- By default, new ingredients fill free slots in recipe order starting at the selected slot. Enable **Fill from the first slot** in the per-player mod settings to use the earliest free slots in the group. Both modes skip occupied slots and leave existing requests in place.
- Ingredient quality follows the recipe. If the same item and quality are already requested in that group, the new quantity is added to the existing request.
- The recipe picker shows the quantities each option would add. For example, enable barrels and request solid fuel to compare light oil, heavy oil and petroleum gas. The new slot stays empty during selection. Choose **Keep original request** to request the finished item, or **Cancel** to leave the slot empty.
- Secondary products count too. For uranium processing, quantities use the average yield, so actual output can vary.
- For Kovarex enrichment, the calculation assumes you reuse returned inputs. Producing 10 extra uranium-235 requires 40 uranium-235 to start and 32 uranium-238. When you select uranium-238 instead, the picker warns that this process consumes more than it returns. In that case the quantity refers to gross output.
- If no recipe is unlocked, the mod falls back to a single known recipe, preferring one with the same internal name as the item.
- If there are no ingredients that can be requested, the original request stays in place.

## Fluids

Fluids are skipped by default. Under **Settings → Mod settings → Per player → Auto Ingredients**, enable **Request fluids in barrels** to request filled barrels of normal quality. Quantities round up to full barrels. Fluids without a supported filling recipe are skipped.

## Compatibility

The same ZIP works with or without Space Age. With Space Age enabled, you can also use the shortcut in a space platform hub. New ingredient requests inherit the original import planet.

Available in English, Russian, German, French, Spanish, Polish, Ukrainian, Brazilian Portuguese, Simplified Chinese and Japanese.
