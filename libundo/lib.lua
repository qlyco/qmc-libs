-- Remembers the states of a file, so a tool can go back and forward.
local MOST_STATES = 100

local undo = {}

function undo.new(first_state, most_states)
  return { states = { first_state }, index = 1, most_states = most_states or MOST_STATES }
end

function undo.add(history, state)
  while #history.states > history.index do
    table.remove(history.states)
  end

  table.insert(history.states, state)

  if #history.states > history.most_states then
    table.remove(history.states, 1)
  end

  history.index = #history.states
end

function undo.has_back(history)
  return history.index > 1
end

function undo.has_forward(history)
  return history.index < #history.states
end

function undo.back(history)
  if not undo.has_back(history) then
    return nil
  end

  history.index -= 1

  return history.states[history.index]
end

function undo.forward(history)
  if not undo.has_forward(history) then
    return nil
  end

  history.index += 1

  return history.states[history.index]
end

return undo
