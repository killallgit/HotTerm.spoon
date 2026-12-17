local HotTerm = {}
HotTerm.__index = HotTerm

HotTerm.name = "HotTerm"
HotTerm.version = "1.0"
HotTerm.author = "killallgit"
HotTerm.homepage = "https://github.com/killallgit/HotTerm.spoon"

HotTerm.bundleID = "com.apple.Terminal"
HotTerm.height = 2 / 3
HotTerm.args = {}

-- Persisted so a Hammerspoon reload finds the same terminal instead of opening another.
local pidSetting = "HotTerm.pid"

local function savedApp(bundleID)
    local pid = hs.settings.get(pidSetting)
    local app = pid and hs.application.applicationForPID(pid)
    -- macOS reuses pids, so the saved one may belong to some other app by now.
    if app and app:bundleID() == bundleID then return app end
end

local function show(app, screenFrame, height)
    local window = app:mainWindow()
    local frame = hs.geometry.rect(screenFrame.x, screenFrame.y, screenFrame.w, screenFrame.h * height)
    app:unhide()
    window:setFrame(frame, 0)
    window:focus()
end

local function runningPids(bundleID)
    local pids = {}
    for _, app in ipairs(hs.application.applicationsForBundleID(bundleID)) do pids[app:pid()] = true end
    return pids
end

function HotTerm:launch(screenFrame)
    local existing = runningPids(self.bundleID)
    local function newApp()
        for _, app in ipairs(hs.application.applicationsForBundleID(self.bundleID)) do
            if not existing[app:pid()] and app:mainWindow() then return app end
        end
    end

    hs.task.new("/usr/bin/open", nil, { "-n", "-b", self.bundleID, "--args", table.unpack(self.args) }):start()
    -- Timers are held on self because Hammerspoon garbage-collects unreferenced ones.
    self.wait = hs.timer.waitUntil(newApp, function()
        self.timeout:stop()
        self.wait = nil
        local app = newApp()
        hs.settings.set(pidSetting, app:pid())
        show(app, screenFrame, self.height)
        -- Terminals restore their remembered size just after opening, over the top of ours.
        self.settle = hs.timer.doAfter(0.5, function() show(app, screenFrame, self.height) end)
    end, 0.1)
    self.timeout = hs.timer.doAfter(5, function()
        self.wait:stop()
        self.wait = nil
    end)
end

function HotTerm:toggle()
    if self.wait then return end

    local app = savedApp(self.bundleID)
    local window = app and app:mainWindow()
    if window and app:isFrontmost() then
        app:hide()
        return
    end

    -- Read before focusing: the main screen is the one with the focused window.
    local screenFrame = hs.screen.mainScreen():frame()
    if window then
        show(app, screenFrame, self.height)
        return
    end

    if app and not app:isHidden() then app:kill() end
    self:launch(screenFrame)
end

function HotTerm:bindHotkeys(mapping)
    hs.spoons.bindHotkeysToSpec({ toggle = function() self:toggle() end }, mapping)
    return self
end

return HotTerm
