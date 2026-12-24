local style = {
  SCREEN_WIDTH = 320,
  SCREEN_HEIGHT = 240,
  CHAR_WIDTH = 8,
  CHAR_HEIGHT = 12,
  FIELD_HEIGHT = 20,
  GAP = 4,

  PANEL_COLOR = 0,
  BUTTON_COLOR = 1,
  LIGHT_COLOR = 2,
  TEXT_COLOR = 3,
  GREEN_COLOR = 18,
  BAR_COLOR = 24,
  SELECTED_COLOR = 25,
}

function style.text_width(string)
  return (utf8.len(string) or #string) * style.CHAR_WIDTH
end

return style
