local icons = "__AutoIngredients__/graphics/"
data:extend{{
  type = "shortcut",
  name = "ia-ingredients",
  localised_name = {"ia.shortcut"},
  localised_description = {"ia.tip"},
  order = "z[ingredients-add]",
  action = "lua",
  toggleable = true,
  icon = icons .. "ingredients-56.png", icon_size = 56,
  small_icon = icons .. "ingredients-24.png", small_icon_size = 24
}}
