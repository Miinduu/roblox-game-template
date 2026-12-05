--!strict
-- Loads and saves player data with ProfileStore. Game rules go in Services, not here.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ProfileStore = require(ReplicatedStorage.Packages.ProfileStore)

local STORE_NAME = "PlayerData"
-- What a new player starts with. Everything in here is saved.
local TEMPLATE = {
	coins = 0,
}

export type Data = typeof(TEMPLATE)
type Profile = ProfileStore.Profile<Data>

local PlayerRepository = {}

type PlayerRepository = typeof(PlayerRepository) & {
	store: any, -- a ProfileStore; its own types don't pass strict mode here
	profiles: { [Player]: Profile }, -- no entry = still loading, or the player has left
}

function PlayerRepository.Init(self: PlayerRepository)
	local store = ProfileStore.New(STORE_NAME, TEMPLATE)
	-- Playtests use temporary data, so testing never changes anyone's real data.
	self.store = if RunService:IsStudio() then store.Mock else store
	self.profiles = {}

	-- Anyone who joined before this ran. Must come before PlayerAdded, so nobody is loaded twice.
	for _, player in Players:GetPlayers() do
		task.spawn(self._loadProfile, self, player)
	end
	Players.PlayerAdded:Connect(function(player: Player)
		self:_loadProfile(player)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		local profile = self.profiles[player]
		if profile then
			profile:EndSession() -- saves, and lets the next server load the data
		end
	end)
end

-- Changes to the returned table are saved. Get it again after anything that waits.
--- @return nil if their data isn't loaded
function PlayerRepository.getData(self: PlayerRepository, player: Player): Data?
	local profile = self.profiles[player]
	return if profile and profile:IsActive() then profile.Data else nil
end

function PlayerRepository._loadProfile(self: PlayerRepository, player: Player)
	local profile: Profile? = self.store:StartSessionAsync(`{player.UserId}`, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})
	if not profile then
		-- Playing on would mean losing whatever they earn.
		player:Kick("Your data couldn't be loaded. Please rejoin.")
		return
	end

	profile:AddUserId(player.UserId) -- so Roblox data deletion requests can find it
	profile:Reconcile()
	profile.OnSessionEnd:Connect(function()
		self.profiles[player] = nil
		player:Kick("Your data was opened on another server. Please rejoin.")
	end)

	if player.Parent == Players then
		self.profiles[player] = profile
	else
		profile:EndSession() -- left while it was loading
	end
end

return PlayerRepository :: PlayerRepository
