do
  local function reloadConfig(files)
    doReload = false
    for _, file in pairs(files) do
      if file:sub(-4) == ".lua" then
        doReload = true
        print("-- Loading config: " .. file)
      end
    end
    if doReload then
      hs.reload()
    end
  end
  -- Use Global Variables for preventing GC
  pathWatcher = hs.pathwatcher.new(os.getenv("HOME") .. "/.hammerspoon/", reloadConfig)
  pathWatcher:start()
end

require("keymap")
require("key-shortcut")

notificationHide = require("notification_hide")
notificationHide:start()

-- Keep OpenIn only when macOS asks to switch the default browser to Chrome.
do
  local question = "Do you want to change your default web browser to “Chrome” or keep using “OpenIn”?"

  local function keepOpenIn(window)
    local matches, keep = false, nil
    for _, child in ipairs(window:attributeValue("AXChildren") or {}) do
      local role = child:attributeValue("AXRole")
      if role == "AXStaticText" and child:attributeValue("AXValue") == question then
        matches = true
      elseif role == "AXButton" and child:attributeValue("AXTitle") == "Keep “OpenIn”" then
        keep = child
      end
    end
    if matches and keep then
      keep:performAction("AXPress")
    end
  end

  keepOpenInTimer = hs.timer.doEvery(0.5, function()
    for _, app in ipairs(hs.application.applicationsForBundleID("com.apple.coreservices.uiagent") or {}) do
      local agent = hs.axuielement.applicationElement(app)
      if agent then
        for _, window in ipairs(agent:attributeValue("AXWindows") or {}) do
          keepOpenIn(window)
        end
      end
    end
  end, true)
end
