local Chams = {
    Enabled = false,
    FillTrans = 0.5,
    OutlineTrans = 0,
}

--Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

--Remove existing highlight
local function removeHighlight(char)
    local h = char:FindFirstChild("TeamESP")
    if h then
        h:Destroy()
    end
end

--Create highlight
local function createHighlight(char, outlineColor)
    removeHighlight(char)

    local h = Instance.new("Highlight")
    h.Name = "TeamESP"
    h.Adornee = char

    -- Fill stays neutral
    h.FillColor = Color3.fromRGB(0, 0, 0)

    -- Outline uses team color
    h.OutlineColor = outlineColor

    h.FillTransparency = Chams.FillTrans
    h.OutlineTransparency = Chams.OutlineTrans
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Enabled = true
    h.Parent = char
end

--// Update loop
RunService.RenderStepped:Connect(function()
    for _, player in ipairs(Players:GetPlayers()) do
        local char = player.Character
        if not char then continue end

        -- No chams on local player
        if player == LocalPlayer then
            removeHighlight(char)
            continue
        end

        local highlight = char:FindFirstChild("TeamESP")

        if not Chams.Enabled then
            if highlight then
                highlight.Enabled = false
            end
            continue
        end

        -- Get team color dynamically
        if not player.Team or not player.Team.TeamColor then
            if highlight then
                highlight.Enabled = false
            end
            continue
        end

        local teamColor = player.Team.TeamColor.Color

        if not highlight then
            createHighlight(char, teamColor)
        else
            -- Update outline color & transparency
            highlight.OutlineColor = teamColor
            highlight.FillColor = Color3.fromRGB(0, 0, 0)
            highlight.FillTransparency = Chams.FillTrans
            highlight.OutlineTransparency = Chams.OutlineTrans
            highlight.Enabled = true
        end
    end
end)

--// Handle respawns
local function setupPlayer(player)
    player.CharacterAdded:Connect(function(char)
        task.wait(0.5)

        if player == LocalPlayer then
            removeHighlight(char)
            return
        end

        if Chams.Enabled and player.Team and player.Team.TeamColor then
            createHighlight(char, player.Team.TeamColor.Color)
        end
    end)
end

--// Init
for _, p in ipairs(Players:GetPlayers()) do
    setupPlayer(p)
end

Players.PlayerAdded:Connect(setupPlayer)
