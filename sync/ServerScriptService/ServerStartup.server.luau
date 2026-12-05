local ReplicatedStorage = game:GetService("ReplicatedStorage")
local startServices = require(ReplicatedStorage.Shared.Modules.startServices)

startServices(script.Parent.Repositories) -- first, so services can use player data
startServices(script.Parent.Services)
