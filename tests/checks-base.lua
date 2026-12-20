-- Append only to the test copy of control.lua in a base-only install.
script.on_init(function()
  for _, mod in ipairs{"space-age","quality","recycler","elevated-rails"} do
    assert(not script.active_mods[mod], mod)
  end
  local force = game.forces.player
  force.research_all_technologies()
  local function check(name, id, x)
    local entity = game.surfaces[1].create_entity{name=name,position={x,0},force=force}
    local section = entity.get_logistic_point(id).add_section()
    local function put(slot, item, amount)
      section.set_slot(slot, {value={type="item",name=item,quality="normal"},min=amount})
    end
    put(1,"iron-plate",12)
    put(2,"iron-gear-wheel",5)
    assert(replace(section,2,force,false))
    assert(section.get_slot(1).min==22 and not section.get_slot(2).value)
    put(2,"copper-cable",5)
    assert(replace(section,2,force,false))
    assert(section.get_slot(2).value.name=="copper-plate" and section.get_slot(2).min==3)
    put(3,"processing-unit",11)
    assert(replace(section,3,force,false))
    assert(section.get_slot(3).min==220 and section.get_slot(4).min==22 and not section.get_slot(5).value)
    put(5,"processing-unit",11)
    assert(replace(section,5,force,true))
    assert(section.get_slot(5).value.name=="sulfuric-acid-barrel" and section.get_slot(5).min==2)
    put(6,"iron-ore",10)
    assert(not replace(section,6,force,true) and section.get_slot(6).min==10)
    log("Base tests passed: "..name)
  end
  check("character",member.character_requester,8)
  check("requester-chest",member.logistic_container,0)
  check("buffer-chest",member.logistic_container,4)
end)
