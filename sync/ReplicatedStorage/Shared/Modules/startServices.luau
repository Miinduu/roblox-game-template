--!strict
-- Runs every service in a folder. Used by ServerStartup and ClientStartup.
-- Init: each service sets up its own state. It can't wait for things (WaitForChild, task.wait), and the order
-- isn't defined, so don't use other services here.
-- Start: runs after every Init, so services can use each other here.

type Step = "require" | "Init" | "Start"

-- Called when a service errors. The other services keep going after this returns.
local function onServiceFailed(name: string, step: Step, err: string)
	-- TODO(human): decide what should happen when a service breaks
	warn(`{name} failed to {step}: {err}`)
end

return function(folder: Instance)
	local services: { [string]: any } = {}

	local function run(name: string, step: Step, callback: () -> ()): boolean
		local success, err = xpcall(callback, debug.traceback)
		if not success then
			onServiceFailed(name, step, tostring(err))
		end
		return success
	end

	for _, module in folder:GetChildren() do
		if module:IsA("ModuleScript") then
			run(module.Name, "require", function()
				services[module.Name] = (require :: any)(module)
			end)
		end
	end

	for name, service in services do
		if type(service.Init) == "function" then
			local success = false
			-- In its own thread, so an Init that waits can't hold up the others.
			local thread = task.spawn(function()
				success = run(name, "Init", function()
					service:Init()
				end)
			end)
			if coroutine.status(thread) ~= "dead" then
				onServiceFailed(name, "Init", "Init can't wait for things. Move that part to Start.")
			end
			if not success then
				services[name] = nil -- don't Start something that isn't set up
			end
		end
	end

	for name, service in services do
		if type(service.Start) == "function" then
			task.spawn(run, name, "Start", function()
				service:Start()
			end)
		end
	end
end
