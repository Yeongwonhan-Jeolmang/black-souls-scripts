# For tests that play the game's events: set up a save, talk to someone and
# give the answers.
def set(mod, on, name = :ENABLED); ModSettings.set_opt(mod, name, on); end
def sw(id, v = true); $game_switches[id] = v; end
def var(id, v); $game_variables[id] = v; end
def item(id); $game_party.item_number($data_items[id]); end
def armor(id); $game_party.item_number($data_armors[id]) + $game_party.members.map(&:armors).flatten.compact.count { |a| a.id == id }; end
def ss(m, e, c, v = true); $game_self_switches[[m, e, c]] = v; end
def fresh(map, x = 1, y = 1)
  DataManager.create_game_objects; $game_party.setup_starting_members
  $game_party.add_actor(2); $game_party.remove_actor(1)
  $game_map.setup(map); $game_player.moveto(x, y); $game_map.refresh
  $game_self_switches.instance_variable_get(:@data).clear
end
def ev(id); $game_map.events[id]; end
def page(id); $game_map.refresh; e = ev(id); q = e.instance_variable_get(:@page); q && e.instance_variable_get(:@event).pages.index(q) + 1; end
# Runs event id as if you'd pressed Enter on it, giving the answers in turn.
def talk(id, *answers)
  $game_map.refresh; map_scene
  it = Game_Interpreter.new; it.setup(ev(id).list, id); $asked = []; $said = []
  3000.times do
    it.update
    $said.concat($game_message.texts)
    if $game_message.choice?
      $asked << $game_message.choices.dup
      a = answers.shift
      n = a.is_a?(String) ? $game_message.choices.index(a) : a
      raise "no #{a.inspect} in #{$game_message.choices.inspect}" unless n
      $game_message.choice_proc.call(n)
    end
    if $game_message.num_input? 
      var($game_message.num_input_variable_id, answers.shift)
    end
    $game_message.clear
    $game_player.perform_transfer if $game_player.transfer?
    ($game_map.events.values + [$game_player]).each { |c| c.balloon_id = c.animation_id = 0; c.update if c.move_route_forcing }
    return :battle if SceneManager.scene.is_a?(Scene_Battle)
    return :done unless it.running?
  end
  :stuck
end
