-- 🐄 AutoHop + GUI (BeejaysFarm Stable Version)
task.spawn(function()
	repeat task.wait() until game:IsLoaded()

	local HttpService = game:GetService("HttpService")
	local TeleportService = game:GetService("TeleportService")
	local CoreGui = game:GetService("CoreGui")

	local WAIT_TIME, MIN_PLAYERS, MAX_PLAYERS = 60, 3, 4
	local resetTimer = false

	-- Create GUI
	local g = Instance.new("ScreenGui")
	g.Name = "AutoHopGUI"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = true
	g.Parent = CoreGui

	local f = Instance.new("Frame")
	f.Size = UDim2.new(0, 200, 0, 90)
	f.Position = UDim2.new(0.5, -100, 0, 80)
	f.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	f.BackgroundTransparency = 0.2
	f.Active, f.Draggable = true, true
	f.Parent = g

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -10, 0, 40)
	t.Position = UDim2.new(0, 5, 0, 5)
	t.BackgroundTransparency = 1
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Text = "⚙️ Initializing..."
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.Parent = f

	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -10, 0, 25)
	b.Position = UDim2.new(0, 5, 0, 55)
	b.BackgroundColor3 = Color3.fromRGB(50, 150, 250)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Text = "🔁 Reset Timer"
	b.Font = Enum.Font.GothamBold
	b.TextScaled = true
	b.Parent = f

	b.MouseButton1Click:Connect(function()
		resetTimer = true
		t.Text = "✅ Timer Reset"
		task.wait(0.8)
	end)

	while true do
		local timeLeft = WAIT_TIME
		while timeLeft > 0 do
			if resetTimer then
				resetTimer = false
				timeLeft = WAIT_TIME
			end
			t.Text = ("⏳ Hopping in %ds..."):format(timeLeft)
			task.wait(1)
			timeLeft -= 1
		end

		t.Text = "🔍 Finding server..."
		local foundServer, cursor = nil, ""
		repeat
			local ok, data = pcall(function()
				return HttpService:JSONDecode(game:HttpGet(
					("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100&cursor=%s")
					:format(game.PlaceId, cursor)
				))
			end)

			if ok and data and data.data then
				for _, v in ipairs(data.data) do
					if v.playing >= MIN_PLAYERS and v.playing <= MAX_PLAYERS and v.id ~= game.JobId then
						foundServer = v.id
						break
					end
				end
				cursor = data.nextPageCursor
			end
			task.wait(0.3)
		until foundServer or not cursor

		if foundServer then
			t.Text = "🚀 Joining new server..."
			task.wait(1)
			TeleportService:TeleportToPlaceInstance(game.PlaceId, foundServer)
		else
			t.Text = "⚠️ Retrying..."
			task.wait(2)
		end
	end
end)
