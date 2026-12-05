local ReplicatedStorage = game:GetService("ReplicatedStorage")

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local startServices = require(ReplicatedStorage.Shared.Modules.startServices)

startServices(ReplicatedStorage.Client.Controllers)
