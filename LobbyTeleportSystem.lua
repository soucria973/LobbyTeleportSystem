-- Variáveis de serviço
local TeleportService = game:GetService("TeleportService")
local Players = game:GetService("Players")

-- Configurações
local PLACEID = 81517308321684 -- Bote o ID do local que você deseja ir aqui

-- Configurações da festa
local Tabela = {
	["Lobby1"] = {Minimo = 1, Max = 1, Time = 10},
	["Lobby2"] = {Minimo = 1, Max = 2, Time = 10},
	["Lobby3"] = {Minimo = 1, Max = 3, Time = 10},
	["Lobby4"] = {Minimo = 1, Max = 4, Time = 10},
	["Lobby5"] = {Minimo = 1, Max = 5, Time = 10}
}

-- Sistema de filas
local Filas = {}

-- Inicializa as filas para cada lobby
for lobbyName, _ in Tabela do
	Filas[lobbyName] = {}
end

-- Função para teleportar os jogadores
local function TP(Portal)
	local Fila = Filas[Portal]
	if #Fila > 0 then
		for k, player in Fila do
			if player and player.Parent then
				TeleportService:Teleport(PLACEID, player)
			end
		end
		Filas[Portal] = {}
	end
end

local function EnterFila(player, Portal)
	local LobbyConfigurations = Tabela[Portal]
	if not LobbyConfigurations then return end
	local Fila = Filas[Portal]
	for k, plr in Fila do
		if plr == player then return end
	end

	table.insert(Fila, player)
	print(player.Name .. " Entrou na fila do portal " .. Portal .. " (" .. #Fila .. ")")

	-- Procurar o LobbyGui correto dentro do modelo do lobby
	local lobbyModel = workspace.Lobbys:FindFirstChild(Portal)
	if lobbyModel then
		for k, obj in lobbyModel:GetChildren() do
			if obj:IsA("Part") and obj:FindFirstChild("LobbyGui") then
				local LobbyGui = obj:FindFirstChild("LobbyGui")
				local Texto = LobbyGui:FindFirstChild("Texto")
				local Maxplayers = LobbyConfigurations.Max
				if Texto then
					Texto.Text = #Fila .. "/" .. Maxplayers
				end
			end
		end
	end

	if #Fila >= LobbyConfigurations.Max then
		TP(Portal)
	end
end

-- Conectar o evento Touched para cada lobby
local lobbysFolder = workspace:FindFirstChild("Lobbys")
if lobbysFolder then
	for k, Portal in lobbysFolder:GetChildren() do
		if Portal:IsA("Model") then
			for k, part in Portal:GetChildren() do
				if part:IsA("Part") then
					part.Touched:Connect(function(hit)
						local player = Players:GetPlayerFromCharacter(hit.Parent)
						if player then
							EnterFila(player, Portal.Name)
						end
					end)
				end
			end
		end
	end
end

