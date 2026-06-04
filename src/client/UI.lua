--[[
	UI.lua
	Client-side UI management for HUD, menus, and leaderboard
]]

local GameConfig = require(game:GetService("ServerScriptService"):WaitForChild("GameConfig"))
local Constants = require(game:GetService("ServerScriptService"):WaitForChild("Constants"))
local Utils = require(game:GetService("ServerScriptService"):WaitForChild("Utils"))

local UI = {}
UI.__index = UI

local Players = game:GetService("Players")
local UserInterface = game:GetService("UserInputService")

local currentPlayer = Players.LocalPlayer
local playerGui = currentPlayer:WaitForChild("PlayerGui")

local screenGui
local healthBar
local leaderboardFrame
local gameStateLabel

--[[
	Initialize UI system
]]
function UI:Init()
	Utils.DebugPrint("UI System initialized")
	
	self:CreateScreenGui()
	self:CreateHUD()
	self:CreateLeaderboard()
	self:CreateGameStateDisplay()
	
	-- Connect to game state changes
	local gameStateEvent = game:GetService("ReplicatedStorage"):FindFirstChild("Events"):FindFirstChild("GameStateChanged")
	if gameStateEvent then
		gameStateEvent.OnClientEvent:Connect(function(newState)
			self:OnGameStateChanged(newState)
		end)
	end
end

--[[
	Create main screen GUI
]]
function UI:CreateScreenGui()
	screenGui = Instance.new("ScreenGui")
	screenGui.Name = "RivalsUI"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui
end

--[[
	Create HUD (health, ammo, etc)
]]
function UI:CreateHUD()
	-- Health Bar Container
	local healthContainer = Instance.new("Frame")
	healthContainer.Name = "HealthContainer"
	healthContainer.Size = UDim2.new(0, 200, 0, 30)
	healthContainer.Position = UDim2.new(0, 20, 0, 20)
	healthContainer.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	healthContainer.BorderSizePixel = 0
	healthContainer.Parent = screenGui
	
	-- Health Bar
	healthBar = Instance.new("Frame")
	healthBar.Name = "HealthBar"
	healthBar.Size = UDim2.new(1, 0, 1, 0)
	healthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
	healthBar.BorderSizePixel = 0
	healthBar.Parent = healthContainer
	
	-- Health Label
	local healthLabel = Instance.new("TextLabel")
	healthLabel.Name = "HealthLabel"
	healthLabel.Size = UDim2.new(1, 0, 1, 0)
	healthLabel.BackgroundTransparency = 1
	healthLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	healthLabel.TextScaled = true
	healthLabel.Text = "Health: 100/100"
	healthLabel.Font = Enum.Font.GothamBold
	healthLabel.Parent = healthContainer
end

--[[
	Create leaderboard display
]]
function UI:CreateLeaderboard()
	leaderboardFrame = Instance.new("Frame")
	leaderboardFrame.Name = "Leaderboard"
	leaderboardFrame.Size = UDim2.new(0, 250, 0, 300)
	leaderboardFrame.Position = UDim2.new(1, -270, 0, 20)
	leaderboardFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	leaderboardFrame.BorderSizePixel = 0
	leaderboardFrame.BackgroundTransparency = 0.3
	leaderboardFrame.Parent = screenGui
	
	-- Title
	local leaderboardTitle = Instance.new("TextLabel")
	leaderboardTitle.Name = "Title"
	leaderboardTitle.Size = UDim2.new(1, 0, 0, 30)
	leaderboardTitle.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
	leaderboardTitle.BorderSizePixel = 0
	leaderboardTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	leaderboardTitle.TextScaled = true
	leaderboardTitle.Text = "LEADERBOARD"
	leaderboardTitle.Font = Enum.Font.GothamBold
	leaderboardTitle.Parent = leaderboardFrame
	
	-- Scroll list
	local scrollingFrame = Instance.new("ScrollingFrame")
	scrollingFrame.Name = "ScrollingFrame"
	scrollingFrame.Size = UDim2.new(1, 0, 1, -30)
	scrollingFrame.Position = UDim2.new(0, 0, 0, 30)
	scrollingFrame.BackgroundTransparency = 1
	scrollingFrame.BorderSizePixel = 0
	scrollingFrame.ScrollBarThickness = 5
	scrollingFrame.Parent = leaderboardFrame
	
	local listLayout = Instance.new("UIListLayout")
	listLayout.Parent = scrollingFrame
	listLayout.Padding = UDim.new(0, 5)
end

--[[
	Create game state display
]]
function UI:CreateGameStateDisplay()
	gameStateLabel = Instance.new("TextLabel")
	gameStateLabel.Name = "GameStateLabel"
	gameStateLabel.Size = UDim2.new(0, 300, 0, 50)
	gameStateLabel.Position = UDim2.new(0.5, -150, 0, 50)
	gameStateLabel.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
	gameStateLabel.BorderSizePixel = 0
	gameStateLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	gameStateLabel.TextScaled = true
	gameStateLabel.Font = Enum.Font.GothamBold
	gameStateLabel.Text = "WAITING FOR PLAYERS..."
	gameStateLabel.Parent = screenGui
end

--[[
	Update health bar
]]
function UI:UpdateHealth(health, maxHealth)
	if not healthBar then return end
	
	local healthPercent = health / maxHealth
	healthBar.Size = UDim2.new(healthPercent, 0, 1, 0)
	
	-- Change color based on health
	if healthPercent > 0.5 then
		healthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
	elseif healthPercent > 0.25 then
		healthBar.BackgroundColor3 = Color3.fromRGB(255, 255, 0)
	else
		healthBar.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
	end
end

--[[
	Update leaderboard
]]
function UI:UpdateLeaderboard(players)
	if not leaderboardFrame then return end
	
	-- Clear existing entries
	local scrollingFrame = leaderboardFrame:FindFirstChild("ScrollingFrame")
	if scrollingFrame then
		scrollingFrame:ClearAllChildren()
		
		-- Add player entries
		for _, player in ipairs(players) do
			local playerEntry = Instance.new("TextLabel")
			playerEntry.Size = UDim2.new(1, 0, 0, 25)
			playerEntry.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
			playerEntry.BorderSizePixel = 0
			playerEntry.TextColor3 = Color3.fromRGB(255, 255, 255)
			playerEntry.TextScaled = true
			playerEntry.Font = Enum.Font.Gotham
			playerEntry.Text = player.Name .. " - K:" .. (player.Kills or 0) .. " D:" .. (player.Deaths or 0)
			playerEntry.Parent = scrollingFrame
		end
	end
end

--[[
	Handle game state change
]]
function UI:OnGameStateChanged(newState)
	if gameStateLabel then
		if newState == GameConfig.GAME_STATES.LOBBY then
			gameStateLabel.Text = "WAITING FOR PLAYERS..."
			gameStateLabel.BackgroundColor3 = Color3.fromRGB(100, 100, 0)
		elseif newState == GameConfig.GAME_STATES.ACTIVE then
			gameStateLabel.Text = "GAME IN PROGRESS"
			gameStateLabel.BackgroundColor3 = Color3.fromRGB(0, 100, 0)
		elseif newState == GameConfig.GAME_STATES.RESULTS then
			gameStateLabel.Text = "ROUND ENDED"
			gameStateLabel.BackgroundColor3 = Color3.fromRGB(100, 0, 0)
		end
	end
end

-- Initialize on load
UI:Init()

return UI
