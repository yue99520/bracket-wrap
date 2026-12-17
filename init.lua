local ZHUYIN = "com.apple.inputmethod.TCIM.Zhuyin"
local ABC = "com.apple.keylayout.ABC"

-- action: wrap 包起來、unwrap 解包、toggle 已包就解、沒包就包（開關同一個字元時用）
local RULES = {
  { source = ZHUYIN, key = "[", shift = false, action = "wrap",   open = "「", close = "」" },
  { source = ZHUYIN, key = "]", shift = false, action = "unwrap", open = "「", close = "」" },
  { source = ZHUYIN, key = "[", shift = true,  action = "wrap",   open = "『", close = "』" },
  { source = ZHUYIN, key = "]", shift = true,  action = "unwrap", open = "『", close = "』" },
  { source = ZHUYIN, key = "'", shift = true,  action = "toggle", open = '"',  close = '"' },
  { source = ABC,    key = "[", shift = false, action = "wrap",   open = "[",  close = "]" },
  { source = ABC,    key = "]", shift = false, action = "unwrap", open = "[",  close = "]" },
  { source = ABC,    key = "[", shift = true,  action = "wrap",   open = "{",  close = "}" },
  { source = ABC,    key = "]", shift = true,  action = "unwrap", open = "{",  close = "}" },
  { source = ABC,    key = "'", shift = true,  action = "toggle", open = '"',  close = '"' },
}

-- Electron 類 App（例如 Claude）預設不公開輔助功能介面，要主動打開才讀得到選取文字
local function enableAccessibility(app)
  if not app then return end
  pcall(function()
    hs.axuielement.applicationElement(app):setAttributeValue("AXManualAccessibility", true)
  end)
end

appAccessibilityWatcher = hs.application.watcher.new(function(_, event, app)
  if event == hs.application.watcher.activated then enableAccessibility(app) end
end)
appAccessibilityWatcher:start()
enableAccessibility(hs.application.frontmostApplication())

local function selectedText()
  local ok, text = pcall(function()
    local el = hs.axuielement.systemWideElement():attributeValue("AXFocusedUIElement")
    return el and el:attributeValue("AXSelectedText")
  end)
  if ok and type(text) == "string" and text ~= "" then return text end
  return nil
end

local function restorePasteboard(saved)
  if saved and next(saved) then
    hs.pasteboard.writeAllData(saved)
  else
    hs.pasteboard.clearContents()
  end
end

local function replaceSelection(newText)
  if newText == "" then
    hs.eventtap.keyStroke({}, "delete", 0)
    return
  end
  local saved = hs.pasteboard.readAllData()
  hs.pasteboard.setContents(newText)
  hs.eventtap.keyStroke({"cmd"}, "v", 0)
  hs.timer.doAfter(0.3, function() restorePasteboard(saved) end)
end

local function unwrapped(text, open, close)
  if #text < #open + #close then return nil end
  if text:sub(1, #open) ~= open or text:sub(-#close) ~= close then return nil end
  return text:sub(#open + 1, -#close - 1)
end

local function findRule(keyCode, shift)
  local source = hs.keycodes.currentSourceID()
  for _, rule in ipairs(RULES) do
    if rule.source == source and hs.keycodes.map[rule.key] == keyCode and rule.shift == shift then
      return rule
    end
  end
  return nil
end

bracketWrapper = hs.eventtap.new({ hs.eventtap.event.types.keyDown }, function(e)
  local f = e:getFlags()
  if f.cmd or f.alt or f.ctrl or f.fn then return false end

  local rule = findRule(e:getKeyCode(), f.shift == true)
  if not rule then return false end

  local text = selectedText()
  if not text then return false end

  local inner = unwrapped(text, rule.open, rule.close)
  if rule.action == "wrap" or (rule.action == "toggle" and not inner) then
    replaceSelection(rule.open .. text .. rule.close)
    return true
  end
  if not inner then return false end
  replaceSelection(inner)
  return true
end)
bracketWrapper:start()

-- macOS 會停用處理太慢的 eventtap，定期把它叫回來
bracketWrapperWatchdog = hs.timer.doEvery(5, function()
  if not bracketWrapper:isEnabled() then bracketWrapper:start() end
end)
