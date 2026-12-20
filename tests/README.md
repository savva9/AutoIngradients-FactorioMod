# Test scripts

These scripts run inside Factorio in a disposable copy of the mod. Keep them out of the release archive.

1. Copy the mod folder into an isolated test mod directory.
2. Choose `checks-base.lua` for base Factorio with all expansions disabled, or `checks.lua` for Space Age.
3. Replace the final `end)` of the chosen script with the contents of `checks-picker.lua`. Append the combined script to the copy of `control.lua`.
4. Run Factorio with `--mod-directory <test-mod-directory> --create <new-test-save.zip> --map-gen-seed 123`.

The tests research technologies and create test entities. Use a new test map. A successful run exits with code 0 and prints `First free and defaults PASS`.
