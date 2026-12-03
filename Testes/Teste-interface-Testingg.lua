local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")

local before = nil

local function snapshot()
    local data = {}

    for _, obj in ipairs(gui:GetDescendants()) do
        if obj:IsA("GuiObject") then
            data[obj] = {
                path = obj:GetFullName(),
                state = tostring(obj.Visible),
                position = tostring(obj.Position)
            }
        elseif obj:IsA("ScreenGui") then
            data[obj] = {
                path = obj:GetFullName(),
                state = tostring(obj.Enabled)
            }
        end
    end

    return data
end

UIS.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.F6 then
        before = snapshot()
        print("[INSPECTOR] Estado inicial registrado.")

    elseif input.KeyCode == Enum.KeyCode.F7 then
        if not before then
            warn("Pressione F6 primeiro.")
            return
        end

        local after = snapshot()

        print("===== ALTERAÇÕES DA GUI =====")

        for obj, current in pairs(after) do
            local old = before[obj]

            if not old then
                print("[NOVO]", current.path)

            elseif old.state ~= current.state then
                print(
                    "[VISIBILIDADE]",
                    current.path,
                    old.state,
                    "->",
                    current.state
                )

            elseif old.position ~= current.position then
                print("[POSIÇÃO]", current.path)
            end
        end

        print("===== FIM =====")
    end
end)

print("[GUI INSPECTOR] Ativo")
print("F6 - Registrar interface")
print("F7 - Comparar alterações")
