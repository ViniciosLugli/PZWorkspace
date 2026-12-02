-- Spawn select draws one image, vanilla's spawnSelectImagePyramid, for every region, so a mod map shows
-- vanilla's paper map under it (or nothing, east of it). Each listed map gets its own preview image,
-- drawn over vanilla's, and the view bounds grow to cover them.
-- The engine draws spawn-select pyramids in reverse order of adding: added first, drawn on top.
-- With no vanilla image listed (a server without Muldraugh), vanilla falls back to vector data; when
-- every listed map has a preview they replace that view, so each still shows as a paper map.
-- A preview shows for every map in this world's Map=, not only those listed: Road to Bedford and Atlas
-- ship no spawnpoints.lua, so they are never a spawn region, but their land is in the world.
local M = LugliMapFixes
M.previews = M.previews or {}
M.previewOrder = M.previewOrder or {}

M.PREVIEW_FILE = "spawnSelectImagePyramid.zip"

-- The folders of the regions vanilla listed, read from its filled list: calling getSpawnRegions again
-- would reload every spawn file and run every mod's OnSpawnRegionsLoaded a second time.
local function listedFolders(screen)
    local items = screen.listbox and screen.listbox.items
    if type(items) ~= "table" then return nil end
    local folders = {}
    for _, entry in ipairs(items) do
        local region = type(entry) == "table" and type(entry.item) == "table" and entry.item.region
        if type(region) == "table" and type(region.name) == "string" then
            folders[string.match(region.name, "^[^;]+")] = true
        end
    end
    return folders
end

-- This world's Map= folders (an MP client's are the server's).
local function worldFolders()
    local list = getLotDirectories()
    local folders = {}
    for i = 0, list:size() - 1 do
        folders[list:get(i)] = true
    end
    return folders
end

-- With the world's folders unknown, no preview: vanilla's spawn map stays as it is.
local function shown()
    local out = {}
    if M.worldFolders == nil then return out end
    for i = 1, #M.previewOrder do
        local folder = M.previewOrder[i]
        if M.worldFolders[folder] then
            out[#out + 1] = M.previews[folder]
        end
    end
    return out
end

-- Whether every listed map has a preview. One without (a map this mod does not know) keeps vanilla's
-- vector view, which draws it; clearing that for our previews would leave it blank.
local function allPreviewed(folders)
    if folders == nil then return false end
    for folder in pairs(folders) do
        if M.previews[folder] == nil and getMapInfo(folder) ~= nil then return false end
    end
    return true
end

local function previewsOnly(panel, list)
    panel.lugliCleared = true
    panel:clear()
    for i = 1, #list do
        panel.mapAPI:addImagePyramid(list[i].path)
    end
    panel.pyramidFileName = list[1].path
    panel.lugliPreviews = list
    panel.lugliPreviewsOnly = true
    panel.mapAPI:setBoolean("ImagePyramid", true)
end

local function afterFill(screen, panel)
    M.spawnFolders = listedFolders(screen)
    local pending = shown()
    if panel and panel.pyramidFileName == nil and #pending > 0 and allPreviewed(M.spawnFolders) then
        previewsOnly(panel, pending)
    end
end

-- Vanilla sets the view bounds to its own image on the first frame; widen them to every preview's.
local function widenView(self)
    local list = self.lugliPreviews
    if list and #list > 0 and not self.hasResetView and self.pyramidFileName and self:getWidth() >= 1
            and self.mapAPI:getDataCount() == 0 then
        local x0, y0, x1, y1
        if self.lugliPreviewsOnly then
            x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
        else
            x0, y0 = 0, 0
            x1 = self.mapAPI:getImagePyramidWidthInSquares(self.pyramidFileName)
            y1 = self.mapAPI:getImagePyramidHeightInSquares(self.pyramidFileName)
        end
        for i = 1, #list do
            local b = list[i].bounds
            x0, y0 = math.min(x0, b[1]), math.min(y0, b[2])
            x1, y1 = math.max(x1, b[3]), math.max(y1, b[4])
        end
        self.mapAPI:setBoundsInSquares(x0, y0, x1, y1)
        self.mapAPI:resetView()
        self.hasResetView = true
    end
end

-- Every step of ours runs under pcall: whatever another mod or a bad file does, the spawn screen
-- falls back to exactly what vanilla would show, and the failure is logged once.
local function logOnce(key, msg)
    M.spawnFailed = M.spawnFailed or {}
    if not M.spawnFailed[key] then
        M.spawnFailed[key] = true
        M.log(msg)
    end
end

local function hookSpawnSelect()
    local originalFill = MapSpawnSelect.fillList
    MapSpawnSelect.fillList = function(self, ...)
        local panel = self.mapPanel
        if panel then
            panel.lugliPreviews = nil
            panel.lugliPreviewsOnly = nil
            panel.lugliCleared = nil
        end
        local okWorld, folders = pcall(worldFolders)
        M.worldFolders = okWorld and folders or nil
        if not okWorld then logOnce("world", "spawn previews off, the world's maps are unknown: " .. tostring(folders)) end
        local result = originalFill(self, ...)
        local ok, err = pcall(afterFill, self, panel)
        if not ok then
            logOnce("fill", "spawn previews failed, vanilla view kept: " .. tostring(err))
            if panel and panel.lugliCleared then
                -- previewsOnly cleared vanilla's vector view; fillList clears and rebuilds it whole
                panel.lugliPreviews = nil
                panel.lugliPreviewsOnly = nil
                panel.lugliCleared = nil
                result = originalFill(self, ...)
            end
        end
        return result
    end

    local originalSet = MapSpawnSelectImage.setImagePyramid
    MapSpawnSelectImage.setImagePyramid = function(self, fileName, ...)
        local list = shown()
        local ok, err = pcall(function()
            for i = 1, #list do
                self.mapAPI:addImagePyramid(list[i].path)
            end
        end)
        if ok then
            self.lugliPreviews = list
        else
            logOnce("image", "spawn previews failed, vanilla image kept: " .. tostring(err))
        end
        return originalSet(self, fileName, ...)
    end

    local originalPrerender = MapSpawnSelectImage.prerender
    MapSpawnSelectImage.prerender = function(self, ...)
        local ok, err = pcall(widenView, self)
        if not ok then logOnce("view", "spawn preview view failed, vanilla view kept: " .. tostring(err)) end
        return originalPrerender(self, ...)
    end
end

function M.installPreview(map)
    if type(map.preview) ~= "table" then
        error("no preview bounds declared")
    end
    local relative = "media/maps/" .. M.oursFor(map.folder) .. "/" .. M.PREVIEW_FILE
    local path = M.modFile(relative)
    if path == nil then
        error("generated preview missing: " .. relative)
    end
    if not M.previewHooked then
        if type(MapSpawnSelect) ~= "table" or type(MapSpawnSelect.fillList) ~= "function"
                or type(MapSpawnSelectImage) ~= "table" or type(MapSpawnSelectImage.setImagePyramid) ~= "function"
                or type(MapSpawnSelectImage.prerender) ~= "function" then
            error("spawn select not found")
        end
        hookSpawnSelect()
        M.previewHooked = true
    end
    if M.previews[map.folder] == nil then
        M.previewOrder[#M.previewOrder + 1] = map.folder
    end
    M.previews[map.folder] = { path = path, bounds = map.preview }
end

for i = 1, #M.MAPS do
    local map = M.MAPS[i]
    if map.preview then
        M.addPart("preview-" .. map.part, map.id, function() M.installPreview(map) end)
    end
end
