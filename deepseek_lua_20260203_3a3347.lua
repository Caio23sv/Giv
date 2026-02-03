--// SERVICES
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

--// THEME
local Theme = {
	Background = Color3.fromRGB(15, 15, 15),
	Accent = Color3.fromRGB(0, 220, 255), -- Azul Neon
	Text = Color3.fromRGB(255, 255, 255),
}

local Library = {}
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")

--// VARIÁVEIS GLOBAIS PARA AS FUNÇÕES
local ESPEnabled = false
local ESPDistanceEnabled = false
local ESPHealthEnabled = false
local InvisibleEnabled = false
local SpeedEnabled = false
local InfiniteJumpEnabled = false
local FlyEnabled = false
local FlyCarEnabled = false
local NoclipEnabled = false
local FlingEnabled = false
local AntiFlingEnabled = false
local IntensityValue = 1000

--// VARIÁVEIS DO ESP
local ESPPlayers = {}
local ESPConnections = {}
local ESPHighlights = {}

--// FUNÇÃO PARA CRIAR ESP (PERSONAGEM BRANCO COM BORDAS PRETAS)
local function CreateESP(player)
	if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
		return
	end
	
	local character = player.Character
	
	-- Remover ESP anterior se existir
	if ESPHighlights[player] then
		ESPHighlights[player]:Destroy()
		ESPHighlights[player] = nil
	end
	
	-- Criar novo Highlight (Efeito de destaque)
	local highlight = Instance.new("Highlight")
	highlight.Adornee = character
	highlight.Parent = character
	highlight.FillColor = Color3.fromRGB(255, 255, 255) -- Branco
	highlight.FillTransparency = 0.3 -- Levemente transparente
	highlight.OutlineColor = Color3.fromRGB(0, 0, 0) -- Preto
	highlight.OutlineTransparency = 0 -- Borda sólida preta
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	
	-- Ajustar o brilho e intensidade
	highlight.FillColor = Color3.fromRGB(255, 255, 255) -- Branco puro
	highlight.OutlineColor = Color3.fromRGB(0, 0, 0) -- Preto puro
	
	-- Armazenar referência
	ESPHighlights[player] = highlight
	
	-- Conectar para quando o personagem mudar
	local connection
	connection = player.CharacterAdded:Connect(function(newChar)
		task.wait(0.5) -- Esperar personagem carregar
		if ESPEnabled then
			CreateESP(player)
		end
	end)
	
	table.insert(ESPConnections, connection)
end

--// FUNÇÃO PARA ATIVAR/DESATIVAR ESP
local function ESPFunction(enabled)
	ESPEnabled = enabled
	
	if enabled then
		print("ESP ativado! Todos os jogadores ficarão brancos com bordas pretas.")
		
		-- Criar ESP para todos os jogadores existentes
		for _, player in pairs(Players:GetPlayers()) do
			if player ~= LocalPlayer then -- Não aplicar em si mesmo
				CreateESP(player)
			end
		end
		
		-- Conectar para novos jogadores
		local newPlayerConnection
		newPlayerConnection = Players.PlayerAdded:Connect(function(player)
			if ESPEnabled then
				player.CharacterAdded:Connect(function()
					task.wait(0.5)
					CreateESP(player)
				end)
			end
		end)
		
		table.insert(ESPConnections, newPlayerConnection)
		
	else
		print("ESP desativado!")
		
		-- Remover todos os Highlights
		for player, highlight in pairs(ESPHighlights) do
			if highlight then
				highlight:Destroy()
			end
		end
		
		-- Limpar tabelas
		ESPHighlights = {}
		
		-- Desconectar todas as conexões do ESP
		for _, connection in pairs(ESPConnections) do
			if connection then
				connection:Disconnect()
			end
		end
		
		ESPConnections = {}
	end
end

--// SALVAR POSIÇÃO NO GuiService (persistente durante a sessão)
local function SaveGuiPosition(position)
	pcall(function()
		GuiService:SetAttribute("NeonGuiPosition", position)
	end)
end

local function LoadGuiPosition()
	return pcall(function()
		return GuiService:GetAttribute("NeonGuiPosition")
	end)
end

--// SISTEMA DE CLIQUE E ARRASTE ROBUSTO - CORRIGIDO
local function AddDragAndClick(frame, dragButton)
	local dragging = false
	local dragStart, frameStart
	
	dragButton.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = input.Position
			frameStart = frame.Position
			
			-- Conectar para atualização global
			local connection
			connection = UIS.InputChanged:Connect(function(moveInput)
				if dragging and moveInput.UserInputType == Enum.UserInputType.MouseMovement then
					local delta = moveInput.Position - dragStart
					frame.Position = UDim2.new(
						frameStart.X.Scale, frameStart.X.Offset + delta.X,
						frameStart.Y.Scale, frameStart.Y.Offset + delta.Y
					)
					SaveGuiPosition(frame.Position)
				end
			end)
			
			-- Desconectar quando soltar
			UIS.InputEnded:Connect(function(endInput)
				if endInput.UserInputType == Enum.UserInputType.MouseButton1 then
					dragging = false
					if connection then
						connection:Disconnect()
					end
				end
			end)
		end
	end)
end

function Library:CreateWindow(titleText)
	local ScreenGui = Instance.new("ScreenGui", Players.LocalPlayer:WaitForChild("PlayerGui"))
	ScreenGui.Name = "NeonCompactGui"
	ScreenGui.ResetOnSpawn = false
	ScreenGui.IgnoreGuiInset = true
	ScreenGui.DisplayOrder = 10000

	--// CARREGAR POSIÇÃO SALVA OU USAR A POSIÇÃO PADRÃO
	local savedPosition
	local success, loadedPosition = LoadGuiPosition()
	if success and loadedPosition then
		savedPosition = loadedPosition
	end

	--// 1. ÍCONE DE ABRIR/FECHAR (NO TOPO - SEMPRE FIXO)
	local OpenBtn = Instance.new("TextButton", ScreenGui)
	OpenBtn.Name = "TopButton"
	OpenBtn.Size = UDim2.new(0, 35, 0, 35)
	OpenBtn.Position = UDim2.new(0.5, -17, 0, 5) -- SEMPRE NO TOPO, CENTRALIZADO
	OpenBtn.BackgroundTransparency = 1 
	OpenBtn.Text = "⚒️"
	OpenBtn.TextSize = 25
	OpenBtn.Visible = true -- SEMPRE VISÍVEL
	OpenBtn.Active = true
	
	-- Adicionar um glow ao botão do topo para ficar mais visível
	local OpenBtnGlow = Instance.new("UIStroke", OpenBtn)
	OpenBtnGlow.Color = Theme.Accent
	OpenBtnGlow.Thickness = 1.5
	OpenBtnGlow.Transparency = 0.3

	--// 2. JANELA PRINCIPAL (ALTURA AUMENTADA PARA CABER TODOS OS TOGGLES)
	local Main = Instance.new("Frame", ScreenGui)
	Main.Name = "MainFrame"
	Main.Size = UDim2.new(0, 240, 0, 320) -- Aumentada para 320px de altura
	Main.Position = savedPosition or UDim2.new(0.5, -120, 0.5, -160) -- Ajustado para -160 (metade de 320)
	Main.BackgroundColor3 = Theme.Background
	Main.BorderSizePixel = 0
	Main.ClipsDescendants = false 
	Main.Visible = false -- Começa invisível
	
	Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)
	local MainStroke = Instance.new("UIStroke", Main)
	MainStroke.Color = Theme.Accent
	MainStroke.Thickness = 1.6

	--// CONTEÚDO
	local ContentGroup = Instance.new("CanvasGroup", Main)
	ContentGroup.Size = UDim2.new(1, 0, 1, 0)
	ContentGroup.BackgroundTransparency = 1
	
	-- Título (usado para arrastar a janela)
	local Title = Instance.new("TextLabel", ContentGroup)
	Title.Text = titleText
	Title.Size = UDim2.new(1, -20, 0, 25)
	Title.Position = UDim2.new(0, 10, 0, 2)
	Title.BackgroundTransparency = 1
	Title.TextColor3 = Theme.Text
	Title.Font = Enum.Font.GothamBold
	Title.TextSize = 14
	Title.TextXAlignment = Enum.TextXAlignment.Left

	-- Divisória
	local Div = Instance.new("Frame", ContentGroup)
	Div.Size = UDim2.new(1, -20, 0, 1)
	Div.Position = UDim2.new(0, 10, 0, 28)
	Div.BackgroundColor3 = Color3.fromRGB(50, 50, 50)

	-- Container principal (lista vertical de toggles/sliders)
	local MainContainer = Instance.new("ScrollingFrame", ContentGroup)
	MainContainer.Size = UDim2.new(1, -20, 1, -40) -- Ajustado para altura
	MainContainer.Position = UDim2.new(0, 10, 0, 35)
	MainContainer.BackgroundTransparency = 1
	MainContainer.ScrollBarThickness = 3
	MainContainer.ScrollBarImageColor3 = Theme.Accent
	MainContainer.CanvasSize = UDim2.new(0, 0, 0, 0) -- Será ajustado automaticamente
	
	local ElementsLayout = Instance.new("UIListLayout", MainContainer)
	ElementsLayout.Padding = UDim.new(0, 5)
	
	-- Ajustar o tamanho do canvas automaticamente
	ElementsLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		MainContainer.CanvasSize = UDim2.new(0, 0, 0, ElementsLayout.AbsoluteContentSize.Y)
	end)

	--// LÓGICA DE ABRIR E FECHAR
	local isAnimating = false

	local function ToggleInterface()
		if isAnimating then return end
		isAnimating = true

		if Main.Visible then
			-- FECHAR
			TweenService:Create(ContentGroup, TweenInfo.new(0.2), {GroupTransparency = 1}):Play()
			
			task.wait(0.15)

			-- Salva a posição atual antes de fechar
			SaveGuiPosition(Main.Position)
			
			-- Encolher para o botão do topo (sempre fixo)
			local closeTween = TweenService:Create(Main, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Size = UDim2.new(0, 0, 0, 0),
				Position = OpenBtn.Position, -- Vai para o botão do topo (sempre fixo)
				BackgroundTransparency = 1
			})
			TweenService:Create(MainStroke, TweenInfo.new(0.3), {Transparency = 1}):Play()
			
			closeTween:Play()
			closeTween.Completed:Connect(function()
				Main.Visible = false
				isAnimating = false
			end)
		else
			-- ABRIR
			Main.Visible = true
			
			-- Carrega a posição salva para abrir no mesmo lugar
			local savedPos = savedPosition or UDim2.new(0.5, -120, 0.5, -160)
			
			-- Resetar estados
			Main.Size = UDim2.new(0, 0, 0, 0)
			Main.Position = savedPos
			Main.BackgroundTransparency = 1
			ContentGroup.GroupTransparency = 1
			
			-- 1. Expandir na posição salva
			local openTween = TweenService:Create(Main, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = UDim2.new(0, 240, 0, 320),
				Position = savedPos,
				BackgroundTransparency = 0
			})
			TweenService:Create(MainStroke, TweenInfo.new(0.4), {Transparency = 0}):Play()
			openTween:Play()
			
			-- 2. Mostrar conteúdo
			task.wait(0.2)
			TweenService:Create(ContentGroup, TweenInfo.new(0.3), {GroupTransparency = 0}):Play()
			isAnimating = false
		end
	end

	--// CONECTAR AS FUNÇÕES AOS BOTÕES
	
	-- 1. Botão do Topo (Abre/Fecha) - SEMPRE VISÍVEL
	OpenBtn.MouseButton1Click:Connect(ToggleInterface)
	
	-- 2. Corpo Principal (Arrastar pelo título)
	AddDragAndClick(Main, Title)

	--// FUNÇÕES PARA CRIAR ELEMENTOS
	local Elements = {}
	
	-- Função para criar Sliders (CORRIGIDA)
	function Elements:CreateSlider(text, min, max, default, callback)
		local SliderFrame = Instance.new("Frame", MainContainer)
		SliderFrame.Size = UDim2.new(1, 0, 0, 35)
		SliderFrame.BackgroundTransparency = 1
		
		local SliderLabel = Instance.new("TextLabel", SliderFrame)
		SliderLabel.Text = text
		SliderLabel.Size = UDim2.new(0.7, 0, 0, 15) -- Reduzido para dar espaço ao valor
		SliderLabel.Position = UDim2.new(0, 0, 0, 0)
		SliderLabel.BackgroundTransparency = 1
		SliderLabel.TextColor3 = Theme.Text
		SliderLabel.Font = Enum.Font.Gotham
		SliderLabel.TextSize = 11
		SliderLabel.TextXAlignment = Enum.TextXAlignment.Left
		
		local SliderBack = Instance.new("Frame", SliderFrame)
		SliderBack.Size = UDim2.new(1, 0, 0, 6)
		SliderBack.Position = UDim2.new(0, 0, 0, 20)
		SliderBack.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
		SliderBack.BorderSizePixel = 0
		Instance.new("UICorner", SliderBack).CornerRadius = UDim.new(1, 0)
		
		local SliderFill = Instance.new("Frame", SliderBack)
		SliderFill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
		SliderFill.BackgroundColor3 = Theme.Accent
		SliderFill.BorderSizePixel = 0
		Instance.new("UICorner", SliderFill).CornerRadius = UDim.new(1, 0)
		
		local SliderButton = Instance.new("TextButton", SliderBack)
		SliderButton.Size = UDim2.new(0, 12, 0, 12)
		SliderButton.Position = UDim2.new((default - min) / (max - min), -6, 0, -3)
		SliderButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		SliderButton.Text = ""
		SliderButton.AutoButtonColor = false
		SliderButton.ZIndex = 2
		Instance.new("UICorner", SliderButton).CornerRadius = UDim.new(1, 0)
		
		local ValueLabel = Instance.new("TextLabel", SliderFrame)
		ValueLabel.Text = tostring(default)
		ValueLabel.Size = UDim2.new(0.25, 0, 0, 15) -- Agora ocupa 25% da largura
		ValueLabel.Position = UDim2.new(0.75, -5, 0, 0) -- Posicionado à direita
		ValueLabel.BackgroundTransparency = 1
		ValueLabel.TextColor3 = Theme.Text
		ValueLabel.Font = Enum.Font.Gotham
		ValueLabel.TextSize = 11
		ValueLabel.TextXAlignment = Enum.TextXAlignment.Right
		
		local dragging = false
		local connection
		
		local function updateSlider(input)
			local sliderAbsolutePos = SliderBack.AbsolutePosition
			local sliderAbsoluteSize = SliderBack.AbsoluteSize
			
			local mouseX = input.Position.X
			local relativeX = (mouseX - sliderAbsolutePos.X) / sliderAbsoluteSize.X
			relativeX = math.clamp(relativeX, 0, 1)
			
			local value = math.floor(min + (max - min) * relativeX)
			
			SliderFill.Size = UDim2.new(relativeX, 0, 1, 0)
			SliderButton.Position = UDim2.new(relativeX, -6, 0, -3)
			ValueLabel.Text = tostring(value)
			
			if callback then
				callback(value)
			end
		end
		
		local function startDragging(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = true
				updateSlider(input)
				
				-- Conectar eventos globais para arrastar
				connection = UIS.InputChanged:Connect(function(input)
					if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
						updateSlider(input)
					end
				end)
			end
		end
		
		local function stopDragging()
			if dragging then
				dragging = false
				if connection then
					connection:Disconnect()
					connection = nil
				end
			end
		end
		
		-- Conectar eventos ao botão do slider
		SliderButton.InputBegan:Connect(startDragging)
		SliderButton.InputEnded:Connect(stopDragging)
		
		-- Permitir clicar na barra para definir valor
		SliderBack.InputBegan:Connect(startDragging)
		SliderBack.InputEnded:Connect(stopDragging)
		
		-- Parar de arrastar quando soltar em qualquer lugar
		UIS.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				stopDragging()
			end
		end)
	end
	
	-- Função para criar Toggles
	function Elements:CreateToggle(text, callback)
		local Tgl = Instance.new("TextButton", MainContainer)
		Tgl.Size = UDim2.new(1, 0, 0, 26)
		Tgl.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
		Tgl.Text = " " .. text
		Tgl.TextColor3 = Theme.Text
		Tgl.Font = Enum.Font.Gotham
		Tgl.TextSize = 11
		Tgl.TextXAlignment = Enum.TextXAlignment.Left
		Tgl.TextWrapped = true
		Instance.new("UICorner", Tgl).CornerRadius = UDim.new(0, 6)

		local Ind = Instance.new("Frame", Tgl)
		Ind.Size = UDim2.new(0, 18, 0, 8)
		Ind.Position = UDim2.new(1, -23, 0.5, -4)
		Ind.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
		Instance.new("UICorner", Ind).CornerRadius = UDim.new(1, 0)

		local Ball = Instance.new("Frame", Ind)
		Ball.Size = UDim2.new(0, 6, 0, 6)
		Ball.Position = UDim2.new(0, 1, 0.5, -3)
		Ball.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
		Instance.new("UICorner", Ball).CornerRadius = UDim.new(1, 0)

		local on = false
		Tgl.MouseButton1Click:Connect(function()
			on = not on
			local targetColor = on and Theme.Accent or Color3.fromRGB(50, 50, 50)
			local targetPos = on and UDim2.new(1, -8, 0.5, -3) or UDim2.new(0, 1, 0.5, -3)
			
			TweenService:Create(Ind, TweenInfo.new(0.2), {BackgroundColor3 = targetColor}):Play()
			TweenService:Create(Ball, TweenInfo.new(0.2, Enum.EasingStyle.Back), {Position = targetPos}):Play()
			callback(on)
		end)
	end
	
	return Elements
end

--// FUNÇÕES DOS BOTÕES RESTANTES

-- Função ESP Distância
local function ESPDistanceFunction(enabled)
	if enabled then
		print("ESP distância ativado!")
		-- Mostrar distâncias dos jogadores
	else
		print("ESP distância desativado!")
	end
end

-- Função ESP Vida
local function ESPHealthFunction(enabled)
	if enabled then
		print("ESP vida ativado!")
		-- Mostrar barras de vida
	else
		print("ESP vida desativado!")
	end
end

-- Função Invisível
local function InvisibleFunction(enabled)
	if enabled then
		print("Invisibilidade ativada!")
		-- Tornar personagem invisível
		if Character then
			for _, part in pairs(Character:GetChildren()) do
				if part:IsA("BasePart") then
					part.Transparency = 1
				end
			end
		end
	else
		print("Invisibilidade desativada!")
		-- Restaurar visibilidade
		if Character then
			for _, part in pairs(Character:GetChildren()) do
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end
		end
	end
end

-- Função Velocidade
local function SpeedFunction(enabled)
	if enabled then
		print("Velocidade ativada!")
		-- Aumentar velocidade do personagem
		if Humanoid then
			Humanoid.WalkSpeed = IntensityValue / 10 -- Exemplo: 1000/10 = 100
		end
	else
		print("Velocidade desativada!")
		-- Restaurar velocidade normal
		if Humanoid then
			Humanoid.WalkSpeed = 16
		end
	end
end

-- Função Infinito Pulo
local function InfiniteJumpFunction(enabled)
	if enabled then
		print("Infinito pulo ativado!")
		-- Permitir pulo infinito
		InfiniteJumpEnabled = true
	else
		print("Infinito pulo desativado!")
		InfiniteJumpEnabled = false
	end
end

-- Função Fly
local function FlyFunction(enabled)
	if enabled then
		print("Fly ativado!")
		-- Sistema de voo básico
		FlyEnabled = true
	else
		print("Fly desativado!")
		FlyEnabled = false
	end
end

-- Função Fly Car
local function FlyCarFunction(enabled)
	if enabled then
		print("Fly car ativado!")
		-- Voar com veículos
	else
		print("Fly car desativado!")
	end
end

-- Função No Clip
local function NoclipFunction(enabled)
	if enabled then
		print("No clip ativado!")
		-- Ativar no clip (atravessar paredes)
		NoclipEnabled = true
	else
		print("No clip desativado!")
		NoclipEnabled = false
	end
end

-- Função Fling
local function FlingFunction(enabled)
	if enabled then
		print("Fling ativado!")
		-- Sistema de fling (arremessar jogadores)
	else
		print("Fling desativado!")
	end
end

-- Função Anti Fling
local function AntiFlingFunction(enabled)
	if enabled then
		print("Anti fling ativado!")
		-- Proteção contra fling
		AntiFlingEnabled = true
	else
		print("Anti fling desativado!")
		AntiFlingEnabled = false
	end
end

-- Função para atualizar intensidade
local function UpdateIntensity(value)
	IntensityValue = value
	print("Intensidade ajustada para:", value)
	
	-- Atualizar velocidade se estiver ativada
	if SpeedEnabled then
		if Humanoid then
			Humanoid.WalkSpeed = IntensityValue / 10
		end
	end
end

-- Conexões para funcionalidades contínuas
local InfiniteJumpConnection
local NoclipConnection
local FlyConnection

-- Sistema de Infinito Pulo
UIS.InputBegan:Connect(function(input)
	if InfiniteJumpEnabled and input.KeyCode == Enum.KeyCode.Space then
		if Character and Humanoid then
			Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

-- Sistema de No Clip
NoclipConnection = RunService.Stepped:Connect(function()
	if NoclipEnabled and Character then
		for _, part in pairs(Character:GetChildren()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end
end)

-- Sistema de Fly (exemplo básico)
FlyConnection = RunService.Heartbeat:Connect(function()
	if FlyEnabled and Character and Humanoid then
		local root = Character:FindFirstChild("HumanoidRootPart")
		if root then
			-- Exemplo básico de voo (você pode expandir isso)
			root.Velocity = Vector3.new(0, 0, 0)
			root.CFrame = root.CFrame + Vector3.new(0, 0.1, 0)
		end
	end
end)

---// INICIALIZAÇÃO
local Window = Library:CreateWindow("NEON HUB")

-- Slider principal (1 a 2000, valor padrão 1000)
Window:CreateSlider("Intensidade", 1, 2000, 1000, UpdateIntensity)

-- Todos os toggles em lista vertical com funções conectadas
Window:CreateToggle("ESP", function(v) 
	ESPFunction(v)
end)

Window:CreateToggle("ESP distância", function(v) 
	ESPDistanceEnabled = v
	ESPDistanceFunction(v)
end)

Window:CreateToggle("ESP vida", function(v) 
	ESPHealthEnabled = v
	ESPHealthFunction(v)
end)

Window:CreateToggle("Invisível", function(v) 
	InvisibleEnabled = v
	InvisibleFunction(v)
end)

Window:CreateToggle("Velocidade", function(v) 
	SpeedEnabled = v
	SpeedFunction(v)
end)

Window:CreateToggle("Infinito pulo", function(v) 
	InfiniteJumpEnabled = v
	InfiniteJumpFunction(v)
end)

Window:CreateToggle("Fly", function(v) 
	FlyEnabled = v
	FlyFunction(v)
end)

Window:CreateToggle("Fly car", function(v) 
	FlyCarEnabled = v
	FlyCarFunction(v)
end)

Window:CreateToggle("No clip", function(v) 
	NoclipEnabled = v
	NoclipFunction(v)
end)

Window:CreateToggle("Fling", function(v) 
	FlingEnabled = v
	FlingFunction(v)
end)

Window:CreateToggle("Anti fling", function(v) 
	AntiFlingEnabled = v
	AntiFlingFunction(v)
end)

-- Conectar evento de character spawn para atualizar referências
LocalPlayer.CharacterAdded:Connect(function(newChar)
	Character = newChar
	Humanoid = newChar:WaitForChild("Humanoid")
	
	-- Reaplicar configurações se necessário
	if InvisibleEnabled then
		InvisibleFunction(true)
	end
	if SpeedEnabled then
		SpeedFunction(true)
	end
	if ESPEnabled then
		-- Reativar ESP para todos os jogadores
		ESPFunction(true)
	end
end)

print("Neon HUB carregado com sucesso!")
print("Clique no ícone ⚒️ no topo para abrir/fechar o menu")