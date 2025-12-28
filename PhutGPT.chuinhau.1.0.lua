-- PHUTGPT 1.0 - FULL VERSION
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- // DỮ LIỆU CÂU CHỬI (60 CÂU) // --
local DATA = {
	Level1 = {
		Name = "Cấp độ 1 (Nhẹ)",
		Insults = {"Ai hỏi?", "Ai mượn trả lời?", "Quê xệ!", "Gà vãi", "Về học lại đi", "Nói chuyện chán", "Ảo tưởng à?", "Thôi im đi", "Lêu lêu đồ ngốc", "Kệ mày chứ", "Nhạt nhẽo", "Đừng gáy", "Trình còi", "Non quá", "Mới tập chơi hả?", "Nhìn mặt là thấy gà", "Câm nín đi", "Đừng làm tao cười", "Gà công nghiệp", "Xàm xí"},
		WinCount = 10, KickMsg = "Chưa đủ đâu con đỉ, chỉ mới là màn nhẹ thôi."
	},
	Level2 = {
		Name = "Cấp độ 2 (Nặng)",
		Insults = {"Sao mày lì thế?", "Không biết nhục à?", "Biến đi!", "Đồ vô dụng", "Lag não hả?", "Trình còi đòi lên tiếng", "Im mồm ngay", "Xóa game đi", "Thấy ghét", "Trò cười thiên hạ", "Càng nói càng dốt", "Bẩn khung chat", "Không đủ tư cách", "Khóc to lên!", "Cay cú à?", "Thảm họa tạo hóa", "Chán bản mặt mày", "Đồ ăn hại", "Mày nghĩ mày là ai?", "Đừng để tao nóng"},
		WinCount = 100, KickMsg = "tao đủ lắm rồi, đợi cấp 3 đi con đỉnh âm bi..."
	},
	Level3 = {
		Name = "Cấp độ 3 (Nghiêm trọng)",
		Insults = {"Nỗi ô nhục", "Sống chật đất", "Loại cặn bã", "Ô nhiễm không khí", "Câm mồm thối lại", "Khinh hơn rác", "Không có não à?", "Mày là sai lầm", "Phế phẩm lỗi", "Về máng lợn đi", "Độn thổ đi", "Coi chừng tao đó", "Chó nó còn chê", "Tốn oxy", "Cút xéo ngay", "Thứ rác không tái chế", "Thần kinh rung rinh", "Hết thuốc chữa", "Thảm hại", "Đầu bã đậu", "Thất bại của bố mẹ"},
		WinCount = 10000, WinChance = 0.005, KickMsg = "tao thua rồi, mày lầy quá mực lầy rồi con đỉ.."
	}
}

-- // BIẾN HỆ THỐNG // --
local currentLevelKey = nil
local counters = {Level1 = 0, Level2 = 0, Level3 = 0}
local history = {Level1 = {}, Level2 = {}, Level3 = {}}

-- // KHỞI TẠO GUI // --
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PhutGPT_1.0"
ScreenGui.Parent = PlayerGui

-- Main Frame (Đen xám, bo tròn)
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 450, 0, 350)
MainFrame.Position = UDim2.new(0.5, -225, 0.5, -175)
MainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui
local UICorner = Instance.new("UICorner", MainFrame)
UICorner.CornerRadius = UDim.new(0, 20)

-- Menu bên trái (3 mục chửi riêng biệt)
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 120, 1, -40)
Sidebar.Position = UDim2.new(0, 10, 0, 10)
Sidebar.BackgroundTransparency = 1
Sidebar.Parent = MainFrame

local function createTab(levelKey, yPos)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 40)
	btn.Position = UDim2.new(0, 0, 0, yPos)
	btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	btn.Text = DATA[levelKey].Name
	btn.TextColor3 = Color3.new(1,1,1)
	btn.Font = Enum.Font.SourceSansBold
	btn.TextSize = 12
	btn.Parent = Sidebar
	Instance.new("UICorner", btn)
	
	btn.MouseButton1Click:Connect(function()
		currentLevelKey = levelKey
		-- Cập nhật hiển thị chat cũ của riêng mục đó
		for _, child in pairs(MainFrame.ChatScroll:GetChildren()) do
			if child:IsA("TextLabel") then child.Visible = (child.Name == levelKey) end
		end
		MainFrame.Title.Text = "PhutGPT - " .. DATA[levelKey].Name
	end)
end

createTab("Level1", 0)
createTab("Level2(Nặng)", 50) -- Tên nút theo yêu cầu
createTab("Level3", 100)

-- Khung Chat
local ChatScroll = Instance.new("ScrollingFrame")
ChatScroll.Name = "ChatScroll"
ChatScroll.Size = UDim2.new(1, -150, 0.7, 0)
ChatScroll.Position = UDim2.new(0, 140, 0, 40)
ChatScroll.BackgroundTransparency = 1
ChatScroll.CanvasSize = UDim2.new(0,0,10,0)
ChatScroll.Parent = MainFrame
local UIList = Instance.new("UIListLayout", ChatScroll)
UIList.SortOrder = Enum.SortOrder.LayoutOrder

-- Thanh Chat (Dài, 2 cạnh tròn)
local InputFrame = Instance.new("Frame")
InputFrame.Size = UDim2.new(1, -20, 0, 40)
InputFrame.Position = UDim2.new(0, 10, 1, -50)
InputFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
InputFrame.Parent = MainFrame
local IC = Instance.new("UICorner", InputFrame)
IC.CornerRadius = UDim.new(1, 0)

local TextBox = Instance.new("TextBox")
TextBox.Size = UDim2.new(0.85, 0, 1, 0)
TextBox.Position = UDim2.new(0, 15, 0, 0)
TextBox.BackgroundTransparency = 1
TextBox.TextColor3 = Color3.new(1,1,1)
TextBox.Text = ""
TextBox.PlaceholderText = "Nhập tin nhắn..."
TextBox.TextXAlignment = "Left"
TextBox.Parent = InputFrame

local SendBtn = Instance.new("TextButton")
SendBtn.Size = UDim2.new(0, 34, 0, 34)
SendBtn.Position = UDim2.new(1, -37, 0, 3)
SendBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
SendBtn.Text = ">"
SendBtn.TextColor3 = Color3.new(1,1,1)
SendBtn.Parent = InputFrame
Instance.new("UICorner", SendBtn).CornerRadius = UDim.new(1, 0)

-- Nút Thu nhỏ (-) và Thoát (X)
local MinBtn = Instance.new("TextButton")
MinBtn.Text = "-"
MinBtn.Size = UDim2.new(0, 25, 0, 25)
MinBtn.Position = UDim2.new(1, -60, 0, 5)
MinBtn.Parent = MainFrame

local CloseBtn = Instance.new("TextButton")
CloseBtn.Text = "x"
CloseBtn.Size = UDim2.new(0, 25, 0, 25)
CloseBtn.Position = UDim2.new(1, -30, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(150,0,0)
CloseBtn.Parent = MainFrame

-- Icon thu nhỏ (Có thể kéo đi)
local FloatingIcon = Instance.new("TextButton")
FloatingIcon.Size = UDim2.new(0, 50, 0, 50)
FloatingIcon.Position = UDim2.new(0, 20, 0, 20)
FloatingIcon.BackgroundColor3 = Color3.fromRGB(40,40,40)
FloatingIcon.Text = "P"
FloatingIcon.Visible = false
FloatingIcon.Parent = ScreenGui
Instance.new("UICorner", FloatingIcon).CornerRadius = UDim.new(1,0)

-- // LOGIC XỬ LÝ // --

local function addChat(sender, msg, lvKey)
	local label = Instance.new("TextLabel")
	label.Name = lvKey
	label.Text = sender .. ": " .. msg
	label.Size = UDim2.new(1, 0, 0, 25)
	label.TextColor3 = sender == "Me" and Color3.new(0,1,0) or Color3.new(1,0,0)
	label.BackgroundTransparency = 1
	label.Parent = ChatScroll
end

SendBtn.MouseButton1Click:Connect(function()
	if not currentLevelKey then return end
	local msg = TextBox.Text
	if msg == "" then return end
	
	addChat("Me", msg, currentLevelKey)
	TextBox.Text = ""
	counters[currentLevelKey] = counters[currentLevelKey] + 1
	
	task.wait(0.5)
	local insults = DATA[currentLevelKey].Insults
	addChat("PhutGPT", insults[math.random(1, #insults)], currentLevelKey)
	
	-- Điều kiện thắng
	local won = false
	if currentLevelKey == "Level3" then
		if counters.Level3 >= 10000 or math.random() <= 0.005 then won = true end
	else
		if counters[currentLevelKey] >= DATA[currentLevelKey].WinCount then won = true end
	end
	
	if won then
		Player:Kick(DATA[currentLevelKey].KickMsg)
	end
end)

-- Nút xác nhận thoát
local Confirm = Instance.new("Frame")
Confirm.Size = UDim2.new(0, 200, 0, 100)
Confirm.Position = UDim2.new(0.5, -100, 0.5, -50)
Confirm.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
Confirm.Visible = false
Confirm.Parent = ScreenGui

local ConfText = Instance.new("TextLabel")
ConfText.Text = "Hủy menu?"
ConfText.Size = UDim2.new(1,0,0.5,0)
ConfText.Parent = Confirm

local Yes = Instance.new("TextButton")
Yes.Text = "Có"
Yes.Size = UDim2.new(0.5,0,0.5,0)
Yes.Position = UDim2.new(0,0,0.5,0)
Yes.Parent = Confirm
Yes.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

local No = Instance.new("TextButton")
No.Text = "Không"
No.Size = UDim2.new(0.5,0,0.5,0)
No.Position = UDim2.new(0.5,0,0.5,0)
No.Parent = Confirm
No.MouseButton1Click:Connect(function() Confirm.Visible = false end)

CloseBtn.MouseButton1Click:Connect(function() Confirm.Visible = true end)

-- Kéo thả Icon (Drag Logic)
local dragging, dragStart, startPos
FloatingIcon.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true; dragStart = input.Position; startPos = FloatingIcon.Position
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - dragStart
		FloatingIcon.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)
FloatingIcon.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)

MinBtn.MouseButton1Click:Connect(function() MainFrame.Visible = false; FloatingIcon.Visible = true end)
FloatingIcon.MouseButton1Click:Connect(function() if not dragging then MainFrame.Visible = true; FloatingIcon.Visible = false end end)
