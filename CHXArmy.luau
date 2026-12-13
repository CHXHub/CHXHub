if not game:IsLoaded() then
    game.Loaded:Wait()
end
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local PathfindingService = game:GetService("PathfindingService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local localPlayer = Players.LocalPlayer
while not localPlayer do
    task.wait()
    localPlayer = Players.LocalPlayer
end
local v55 = getgenv and getgenv() or _G
if v55.CHX_RollArmy and v55.CHX_RollArmy.unload then
    pcall(v55.CHX_RollArmy.unload)
end
local v56 = true
local tbl_5 = {}
local function fn_15()
    return v56 and localPlayer.Parent ~= nil
end
local function fn_16(p1, p2)
    local v57 = p1:Connect(p2)
    table.insert(tbl_5, v57)
    return v57
end
local function fn_17(p1)
    local v57 = false
    local v58 = false
    local v59
    task.spawn(function()
        local v60 = setthreadidentity or setidentity
        if v60 then
            pcall(v60, 2)
        end
        v58, v59 = pcall(require, p1)
        v57 = true
    end)
    local v63 = os.clock()
    while not v57 and os.clock() - v63 < 15 do
        task.wait()
    end
    return v58 and v59 or nil
end
local features = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("features")
local v64 = fn_17(features.Unit.Units)
local v65 = fn_17(features.Unit.UnitUtil)
local v66 = fn_17(features.Rarity.RarityUtil)
local v67 = fn_17(features.Mutation.MutationUtil)
local v68 = fn_17(features.Upgrades.modules.UpgradeTrees)
local v69 = fn_17(features.Index.IndexUtil)
local v70 = fn_17(features.Rebirth.RebirthUtil)
local v71 = fn_17(features.Potion.PotionUtil)
local v72 = fn_17(features.Crate.CrateUtil)
local v73 = fn_17(localPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client").core.platform.Datastore.DatastoreController)
if not (v64 and v66 and v68 and v73) then
    warn("[RollArmy] the game modules could not be loaded on this executor")
    return
end
local function fn_18()
    local _data = v73._data
    return _data and _data._data or {}
end
local v74 = os.clock()
while fn_18().Cash == nil and os.clock() - v74 < 30 do
    task.wait(0.2)
end
local function fn_19()
    return tonumber(fn_18().Cash) or 0
end
local _remotes = ReplicatedStorage.Packages._Index["leifstout_networker@0.3.1"].networker._remotes
local function fn_20(p1, ...)
    _remotes[p1].RemoteEvent:FireServer(...)
end
local function fn_21(p1, ...)
    local v75 = table.pack(...)
    local v76 = false
    local v77 = false
    local v78
    task.spawn(function()
        v77, v78 = pcall(function()
            return _remotes[p1].RemoteFunction:InvokeServer(table.unpack(v75, 1, v75.n))
        end)
        v76 = true
    end)
    local v81 = os.clock()
    while not v76 and os.clock() - v81 < 8 do
        task.wait(0.05)
    end
    return v77, v78
end
local tbl_6 = {"", "K", "M", "B", "T", "Qa", "Qi"}
local function fn_22(p1)
    local v75 = tonumber(p1) or 0
    local v76 = 1
    while math.abs(v75) >= 1000 and v76 < #tbl_6 do
        v75 = v75 / 1000
        v76 = v76 + 1
    end
    return v76 == 1 and ("%d"):format(v75) or ("%.2f%s"):format(v75, tbl_6[v76])
end
local tbl_7 = {}
local tbl_8 = {}
local tbl_9 = {}
local tbl_10 = {}
local tbl_11 = {}
for k, v_2 in pairs(v64) do
    local v82, v83 = pcall(v66.Rollable, v_2)
    if v82 and v83 then
        local v84 = v66.GetRarityInfo(v_2)
        local rarity = v84.Rarity
        if not tbl_10[rarity] then
            tbl_10[rarity] = {}
            tbl_11[rarity] = tonumber(v84.MaxOdds) or 0
            table.insert(tbl_7, rarity)
        end
        local v85 = v_2.DisplayName or k
        tbl_8[v85] = k
        local v86 = v_2.Images or {}
        table.insert(tbl_10[rarity], {Name = v85, Icon = v86.Default or v86.Normal, price = tonumber(v_2.Price) or 0})
    end
end
table.sort(tbl_7, function(p1, p2)
    return tbl_11[p1] < tbl_11[p2]
end)
local tbl_12 = {}
for i_6, v_3 in ipairs(tbl_7) do
    table.sort(tbl_10[v_3], function(p1, p2)
        return p1.price < p2.price
    end)
    for i_7, v_4 in ipairs(tbl_10[v_3]) do
        table.insert(tbl_12, v_4)
    end
    table.insert(tbl_9, {Label = v_3, Items = tbl_10[v_3]})
end
table.insert(tbl_9, 1, {Label = "All units", Items = tbl_12})
local tbl_13 = {"Normal"}
local tbl_14 = {}
for k_2 in pairs(v67.Mutations.Types) do
    table.insert(tbl_14, k_2)
end
table.sort(tbl_14)
for i_8, v_5 in ipairs(tbl_14) do
    table.insert(tbl_13, v_5)
end
local tbl_15 = {
    roll = false,
    buy = false,
    waitCash = false,
    equip = false,
    units = {},
    rarities = {},
    mutations = {},
    deploy = false,
    deployTarget = "Next unowned base",
    onEvent = false,
    events = {},
    upgrade = false,
    branches = {},
    keep = 0,
    rebirth = false,
    index = false,
    drink = false,
    potions = {},
    drinkWait = false,
    crate = false,
    crates = {},
    rollInfo = "Off",
    deployInfo = "Off",
    upgradeInfo = "Off",
    itemInfo = "Off",
    bought = 0,
    rolls = 0,
}
local tbl_16 = {}
local function fn_23(p1, p2, p3, p4)
    tbl_16[p1] = (tbl_16[p1] or 0) + 1
    local v87 = tbl_16[p1]
    if not p2 then
        return
    end
    task.spawn(function()
        while fn_15() and v87 == tbl_16[p1] do
            local v88, v89 = pcall(p4, function()
                return fn_15() and v87 == tbl_16[p1]
            end)
            if not v88 then
                warn("[RollArmy] " .. p1 .. ": " .. tostring(v89))
                task.wait(3)
            end
            task.wait(p3)
        end
    end)
end
local function fn_24()
    for i, v in ipairs(CollectionService:GetTagged("Plot")) do
        if v:GetAttribute("Owner") == localPlayer.UserId and v:IsDescendantOf(workspace) then
            return v
        end
    end
end
local function fn_25()
    local character = localPlayer.Character
    local v87 = character and character:FindFirstChild("HumanoidRootPart")
    local v88 = character and character:FindFirstChildOfClass("Humanoid")
    if v87 and v88 and v88.Health > 0 then
        return v87, v88
    end
end
local v90
local function fn_26(p1, p2)
    return Vector3.new(p1.X - p2.X, 0, p1.Z - p2.Z).Magnitude
end
local function fn_27(p1, p2, p3, p4)
    local v91 = os.clock()
    while v90 and v90 ~= p1 do
        if os.clock() - v91 > 30 or not p4() then
            return false
        end
        task.wait(0.3)
    end
    v90 = p1
    local function fn()
        local v92 = fn_25()
        return v92 and fn_26(v92.Position, p2) <= p3
    end
    local function fn_2(p1_2, p2_2, p3_2)
        local v92, v93 = fn_25()
        if not v92 then
            return
        end
        if p2_2 then
            v93.Jump = true
        end
        v93:MoveTo(p1_2)
        local v94 = os.clock()
        local v95 = os.clock()
        local position = v92.Position
        while p4() and os.clock() - v94 < p3_2 do
            task.wait(0.1)
            local v98, v99 = fn_25()
            if not v98 or fn() or fn_26(v98.Position, p1_2) < 1.5 then
                return
            end
            if os.clock() - v95 > 0.8 then
                if (v98.Position - position).Magnitude < 1 then
                    v99.Jump = true
                end
                v95 = os.clock()
                position = v98.Position
                v99:MoveTo(p1_2)
            end
        end
    end
    local v100 = pcall(function()
        for i = 1, 3 do
            if fn() or not p4() then
                break
            end
            local v92 = fn_25()
            if not v92 then
                break
            end
            local v93 = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true})
            if pcall(function()
                v93:ComputeAsync(v92.Position, p2)
            end) and v93.Status == Enum.PathStatus.Success then
                for i_2, v in ipairs(v93:GetWaypoints()) do
                    if fn() or not p4() then
                        break
                    end
                    fn_2(v.Position, v.Action == Enum.PathWaypointAction.Jump, 6)
                end
            end
            if not fn() and p4() then
                fn_2(p2, false, 15)
            end
        end
    end) and fn() or false
    local v101, v102 = fn_25()
    local v103 = fn_25()
    if v102 and v103 then
        v102:MoveTo(v103.Position)
    end
    v90 = nil
    return v100
end
local v108 = (function()
    local v91 = 18
    local v92 = true
    local v93 = 0
    local tbl = {}
    fn_16(_remotes.Roll.RemoteEvent.OnClientEvent, function(p1, p2, p3)
        if p3 ~= fn_24() then
            return
        end
        if p2 == "Available" then
            v92 = true
        elseif p2 == "Roll" then
            v92 = false
            v93 = os.clock() + 8
        end
    end)
    local function fn()
        local roll = fn_18().Roll
        local tbl_2 = {}
        for k_3, v in pairs(roll and roll.Offers or {}) do
            if tonumber(k_3) and type(v) == "table" and v.Id then
                table.insert(tbl_2, {index = tonumber(k_3), key = k_3, offer = v})
            end
        end
        return tbl_2
    end
    local function fn_2()
        local tbl_2 = {}
        for i, v in ipairs(fn()) do
            table.insert(tbl_2, v.offer.Id)
        end
        table.sort(tbl_2)
        return table.concat(tbl_2)
    end
    local function fn_3(p1)
        for i, v in ipairs(fn()) do
            if v.offer.Id == p1 then
                return true
            end
        end
        return false
    end
    local function fn_4(p1)
        local v94 = v64[p1.Unit]
        if not v94 then
            return false
        end
        local v95 = next(tbl_15.mutations) ~= nil
        local v96 = p1.Mutation or "Normal"
        if not (next(tbl_15.units) ~= nil or next(tbl_15.rarities) ~= nil) then
            return v95 and tbl_15.mutations[v96] == true
        end
        if v95 and not tbl_15.mutations[v96] then
            return false
        end
        local v97 = v66.GetRarityInfo(v94)
        return tbl_15.units[v94.DisplayName or p1.Unit] == true or v97 and tbl_15.rarities[v97.Rarity] == true
    end
    local function fn_5(p1)
        local v94 = v64[p1.Unit]
        return (p1.Mutation and p1.Mutation .. " " or "") .. (v94 and v94.DisplayName or p1.Unit)
    end
    local function fn_6(p1)
        local v94 = fn_24()
        local v95 = v94 and v94:FindFirstChild("POI")
        for i, v in ipairs({"RNG_SYS", "Spawners", "RollPodium" .. p1, "SpawnPart", "SpawnPart"}) do
            v95 = v95 and v95:FindFirstChild(v)
        end
        return v95, v94
    end
    local function fn_7(p1, p2)
        local v94, v95 = fn_6(p1.index)
        if not v94 then
            return false
        end
        local v96 = fn_25()
        if not v96 then
            return false
        end
        if fn_26(v96.Position, v94.Position) > v91 then
            tbl_15.rollInfo = "Walking to buy " .. fn_5(p1.offer)
            if not fn_27("buy", v94.Position, v91 - 4, p2) then
                return false
            end
        end
        if not fn_3(p1.offer.Id) then
            return false
        end
        fn_20("Roll", "RollUnit", "Buy", v95, p1.index, p1.offer.Id)
        local v97 = os.clock()
        while os.clock() - v97 < 2 do
            if not fn_3(p1.offer.Id) then
                local v98 = tbl_15
                v98.bought = v98.bought + 1
                tbl_15.rollInfo = "Bought " .. fn_5(p1.offer) .. " ($" .. fn_22(p1.offer.Price) .. ")"
                return true
            end
            task.wait(0.1)
        end
        return false
    end
    local function fn_8(p1)
        local v94 = fn_24()
        if not v94 then
            tbl_15.rollInfo = "Waiting for your plot"
            task.wait(2)
            return
        end
        if tbl_15.buy then
            local v95 = fn()
            table.sort(v95, function(p1_2, p2)
                return p1_2.offer.Price > p2.offer.Price
            end)
            for i, v in ipairs(v95) do
                if not p1() then
                    return
                end
                local id = v.offer.Id
                if fn_4(v.offer) and (tbl[id] or 0) < 3 and fn_3(id) then
                    if fn_19() >= v.offer.Price then
                        if not fn_7(v, p1) and p1() then
                            tbl[id] = (tbl[id] or 0) + 1
                            return
                        end
                        tbl_15.equipDirty = true
                    elseif tbl_15.waitCash then
                        tbl_15.rollInfo = ("Holding %s: $%s / $%s"):format(fn_5(v.offer), fn_22(fn_19()), fn_22(v.offer.Price))
                        return
                    end
                end
            end
        end
        if not tbl_15.roll then
            if tbl_15.buy and not tbl_15.rollInfo:find("Bought") then
                tbl_15.rollInfo = "Watching the current offers"
            end
            return
        end
        if not (v92 or os.clock() > v93) then
            return
        end
        local v96 = fn_2()
        local v97 = os.clock() + 5
        v92 = false
        v93 = v97
        fn_20("Roll", "RollUnit", "Roll", v94)
        local v98 = os.clock()
        while p1() and os.clock() - v98 < 3 do
            if fn_2() ~= v96 then
                local v99 = tbl_15
                v99.rolls = v99.rolls + 1
                local tbl_2 = {}
                for i_2, v_6 in ipairs(fn()) do
                    table.insert(tbl_2, fn_5(v_6.offer))
                end
                tbl_15.rollInfo = ("Rolled: %s"):format(table.concat(tbl_2, ", "))
                return
            end
            task.wait(0.1)
        end
        v93 = os.clock() + 1
    end
    return {
        Refresh = function()
            if not (tbl_15.roll or tbl_15.buy) then
                tbl_15.rollInfo = "Off"
            end
            fn_23("roll", tbl_15.roll or tbl_15.buy, 0.25, fn_8)
        end,
        Describe = function()
            return ("%s | %d rolls, %d bought"):format(tbl_15.rollInfo, tbl_15.rolls, tbl_15.bought)
        end,
    }
end)()
local v109 = (function()
    local v94
    local v95 = 0
    local v96
    local function fn()
        local Main = localPlayer.PlayerGui:FindFirstChild("Main")
        local v91 = Main and Main:FindFirstChild("Top") and Main.Top:FindFirstChild("DeployButton")
        if not v91 then
            return false, 0, 0
        end
        local count = v91.Frame.Count
        if not count.Visible then
            return false, 0, 0
        end
        local v92, v93 = count.DeployAmount.Text:match("(%d+)%s*/%s*(%d+)")
        return true, tonumber(v92) or 0, tonumber(v93) or 0
    end
    local function fn_2(p1)
        return p1:GetAttribute("Owner") == localPlayer.UserId
    end
    local function fn_3(p1)
        local POI = p1:FindFirstChild("POI")
        local v91 = POI and (POI:FindFirstChild("Flag") or POI:FindFirstChild("Floor"))
        return v91 and v91:GetPivot().Position or p1:GetPivot().Position
    end
    local function fn_4(p1, p2)
        local v97
        local huge = math.huge
        for i, v in ipairs(p1) do
            local magnitude = (fn_3(v) - p2).Magnitude
            if magnitude < huge then
                v97 = v
                huge = magnitude
            end
        end
        return v97
    end
    local function fn_5(p1)
        local tbl = {}
        for i, v in ipairs(workspace.Map.ExtraBases:GetChildren()) do
            if v.Name == p1 then
                table.insert(tbl, v)
            end
        end
        return tbl
    end
    local function fn_6(p1)
        local v97 = fn_24()
        local v98 = v97 and v97:FindFirstChild("CapturePoints")
        return v98 and v98:FindFirstChild("Base" .. p1)
    end
    local function fn_7()
        local v97 = fn_24()
        if not v97 then
            return nil
        end
        local deployTarget = tbl_15.deployTarget
        local position = v97.POI.Spawn.Position
        if deployTarget == "My base 1" then
            return fn_6(1)
        end
        if deployTarget == "My base 2" then
            return fn_6(2)
        end
        if deployTarget == "Middle base" then
            return fn_5("BaseMiddle")[1]
        end
        if deployTarget == "Nearest side base" then
            return fn_4(fn_5("SideBase1"), position)
        end
        for i = 1, 2 do
            local v98 = fn_6(i)
            if v98 and not fn_2(v98) then
                return v98
            end
        end
        local tbl = {}
        for i_2, v in ipairs(fn_5("SideBase1")) do
            if not fn_2(v) then
                table.insert(tbl, v)
            end
        end
        local v99 = 0
        for i_3, v_6 in ipairs(CollectionService:GetTagged("CapturePoint")) do
            if v_6:IsDescendantOf(workspace) and fn_2(v_6) then
                v99 = v99 + 1
            end
        end
        if v99 >= 5 then
            return v94 or fn_6(1)
        end
        if #tbl > 0 then
            if v94 and table.find(tbl, v94) then
                return v94
            end
            return fn_4(tbl, position)
        end
        local v100 = fn_5("BaseMiddle")[1]
        return v100 and not fn_2(v100) and v100 or fn_6(1)
    end
    local function fn_8(p1)
        return ReplicatedStorage:GetAttribute(p1) == "Active"
    end
    local function fn_9()
        if not fn_8("WeeklyEventPhase") then
            v96 = nil
            return nil
        end
        local tbl = {}
        for i, v in ipairs(CollectionService:GetTagged("WeeklyEventBase")) do
            if v:IsDescendantOf(workspace) then
                if fn_2(v) then
                    return v
                end
                table.insert(tbl, v)
            end
        end
        if v96 and table.find(tbl, v96) then
            return v96
        end
        local v97 = fn_25()
        v96 = v97 and fn_4(tbl, v97.Position) or tbl[1]
        return v96
    end
    local function fn_10()
        if not tbl_15.onEvent then
            return nil
        end
        if tbl_15.events["Alien Invasion"] then
            local v97 = fn_9()
            if v97 then
                return v97, "Alien Invasion"
            end
        end
        if tbl_15.events["Yeti Boss"] and fn_8("BossEventPhase") then
            return fn_5("BaseMiddle")[1], "Yeti Boss"
        end
    end
    local function fn_11(p1)
        local v97 = p1:FindFirstChild("POI") and p1.POI:FindFirstChild("Floor")
        local v98 = v97 and v97:FindFirstChild("ATTACK_ATT")
        return v98 and v98:FindFirstChild("ATTACK_PROX"), v98
    end
    local function fn_12(p1, p2)
        local v97 = fn_11(p1)
        fn_20("Army", "DeployUnits", p1)
        if not v97 then
            return true
        end
        local v98 = os.clock()
        while p2() and os.clock() - v98 < 3 do
            if not v97.Enabled then
                return true
            end
            task.wait(0.2)
        end
        return false
    end
    local function fn_13(p1, p2)
        local v97, v98 = fn_11(p1)
        if not v97 then
            return false
        end
        if not v97.Enabled then
            return true
        end
        local worldPosition = v98.WorldPosition
        tbl_15.deployInfo = "Walking to the event flag"
        if not fn_27("deploy", worldPosition, math.max(2.5, v97.MaxActivationDistance - 1.5), p2) then
            return false
        end
        if not v97.Enabled then
            return true
        end
        v97:InputHoldBegin()
        task.wait(v97.HoldDuration + 0.2)
        v97:InputHoldEnd()
        task.wait(1)
        return not v97.Enabled
    end
    local function fn_14(p1)
        local v97, v98 = fn_10()
        if not v97 and tbl_15.deploy then
            v97 = fn_7()
        end
        if not v97 then
            tbl_15.deployInfo = tbl_15.onEvent and "Waiting for a selected event" or "No target"
            v94 = nil
            return
        end
        local v99, v100, v101 = fn()
        local v102 = not v99 and os.clock() - v95 > 6
        local v103 = v99 and v100 < v101 and os.clock() - v95 > 45
        if v97 ~= v94 or v102 or v103 then
            if v98 == "Alien Invasion" and not fn_2(v97) then
                if not (fn_12(v97, p1) or fn_13(v97, p1)) then
                    tbl_15.deployInfo = "Could not use the event prompt, retrying"
                    task.wait(3)
                    return
                end
            else
                fn_20("Army", "DeployUnits", v97)
            end
            local v104 = os.clock()
            v94 = v97
            v95 = v104
            task.wait(1)
            local v105, v106, v107 = fn()
            v100 = v106
            v101 = v107
        end
        tbl_15.deployInfo = ("%s%s | army %d/%d%s"):format(v98 and v98 .. ": " or "", tostring(v97:GetAttribute("BaseName") or v97.Name), v100, v101, fn_2(v97) and " | held" or "")
    end
    return {
        TARGETS = {"Next unowned base", "My base 1", "My base 2", "Nearest side base", "Middle base"},
        EVENTS = {"Alien Invasion", "Yeti Boss"},
        Refresh = function()
            v94 = nil
            local v97 = tbl_15.deploy or tbl_15.onEvent
            if not v97 then
                tbl_15.deployInfo = "Off"
            end
            fn_23("deploy", v97, 2, fn_14)
        end,
        Retarget = function()
            v94 = nil
        end,
    }
end)()
local v110 = (function()
    local v91 = 0
    local function fn()
        if os.clock() - v91 >= 20 or tbl_15.equipDirty and os.clock() - v91 >= 6 then
            v91 = os.clock()
            tbl_15.equipDirty = false
            fn_20("Backpack", "InventoryState", "EquipBest")
        end
    end
    return {
        Refresh = function()
            v91 = 0
            fn_23("equip", tbl_15.equip, 1, fn)
        end,
    }
end)()
local v111 = (function()
    local tbl = {
        GoldMutation = "Mutations",
        DiamondMutation = "Mutations",
        InvertedMutation = "Mutations",
        Drops = "Potion Drops",
    }
    local tbl_2 = {
        Luck = "Luck",
        Slot = "Slots",
        GoldRoll = "Gold Roll",
        DiamondRoll = "Diamond Roll",
        FriendsLuck = "Friends Luck",
        PotionDrops = "Potion Drops",
        PotionRange = "Potion Magnet",
    }
    local tbl_3 = {}
    local function fn(p1, p2)
        local upgrades = fn_18().Upgrades
        local v91 = upgrades and upgrades[p1] and upgrades[p1][p2]
        local v92 = v68.getUpgrade(p1, p2)
        if v91 == true or v92 and v92.startUnlocked then
            return "owned"
        end
        if type(v91) == "number" then
            return v91 <= workspace:GetServerTimeNow() and "owned" or "pending"
        end
        return "locked"
    end
    local function fn_2(p1, p2)
        local v91 = v68.getUpgrade(p1, p2)
        if not v91 or fn(p1, p2) ~= "locked" then
            return nil
        end
        if p1 == "Drops" and fn("Main", "Drops") ~= "owned" then
            return fn_2("Main", "Drops")
        end
        if v91.requires and fn(p1, v91.requires) ~= "owned" then
            return fn_2(p1, v91.requires)
        end
        if not v91.price then
            return nil
        end
        return p1, p2, v91
    end
    local function fn_3()
        local v91
        for k_3, v in pairs(v68.Trees) do
            for k_4 in pairs(v.upgrades) do
                local v92 = tbl[k_4] or tbl_2[k_4:gsub("%d+$", "")]
                if v92 and tbl_15.branches[v92] then
                    local v93, v94, v95 = fn_2(k_3, k_4)
                    if v93 and os.clock() > (tbl_3[v94] or 0) and v95.price.currency == "Cash" then
                        if not v91 or v95.price.amount < v91.price then
                            v91 = {tree = v93, id = v94, price = v95.price.amount, name = v95.name}
                        end
                    end
                end
            end
        end
        return v91
    end
    local function fn_4()
        if next(tbl_15.branches) == nil then
            tbl_15.upgradeInfo = "Pick at least one branch"
            return
        end
        local v91 = fn_3()
        if not v91 then
            tbl_15.upgradeInfo = "Nothing available right now (maxed or on timer)"
            return
        end
        if fn_19() - tbl_15.keep < v91.price then
            tbl_15.upgradeInfo = ("Next: %s $%s"):format(v91.name, fn_22(v91.price))
            return
        end
        local v92, v93 = fn_21("Upgrades", "Purchase", v91.tree, v91.id)
        if v92 and v93 == true then
            tbl_15.upgradeInfo = "Bought " .. v91.name
        else
            tbl_3[v91.id] = os.clock() + 30
            tbl_15.upgradeInfo = "Server refused " .. v91.name
        end
    end
    local function fn_5()
        local backpack = fn_18().Backpack
        if not (backpack and v65) then
            return 0
        end
        local v91, v92 = pcall(v65.PowerCalculations.CalculateArmyPower, backpack.Equipped or {})
        return v91 and math.round(v92) or 0
    end
    local function fn_6()
        local v91 = fn_18().Rebirth and fn_18().Rebirth.Rebirths or 0
        return v91, fn_5(), v70 and v70.RequiredPower(v91) or math.huge
    end
    local function fn_7()
        local v91, v92, v93 = fn_6()
        if v92 >= v93 then
            fn_20("Rebirth", "RebirthRequest")
            task.wait(8)
        end
    end
    local function fn_8(p1)
        if not (fn_18().Index and v69) then
            return
        end
        local indexRewardProgress = v69.IndexRewardProgress
        for k_3 in pairs(v69.IndexRewards) do
            if not p1() then
                return
            end
            local index = fn_18().Index
            local v91, v92 = indexRewardProgress.Next(index[indexRewardProgress.Path(k_3)] or {}, k_3)
            if v91 and indexRewardProgress.Count(index.Index or {}, index.MutationIndex or {}, k_3) >= v92.Required then
                fn_20("Index", "ClaimIndexReward", v91, k_3)
                task.wait(1.5)
            end
        end
    end
    return {
        BRANCHES = {
            "Luck",
            "Slots",
            "Gold Roll",
            "Diamond Roll",
            "Mutations",
            "Friends Luck",
            "Potion Drops",
            "Potion Magnet",
        },
        RefreshUpgrade = function()
            if not tbl_15.upgrade then
                tbl_15.upgradeInfo = "Off"
            end
            fn_23("upgrade", tbl_15.upgrade, 2, fn_4)
        end,
        RefreshRebirth = function()
            fn_23("rebirth", tbl_15.rebirth, 3, fn_7)
        end,
        RefreshIndex = function()
            fn_23("index", tbl_15.index, 10, fn_8)
        end,
        DescribeRebirth = function()
            local v91, v92, v93 = fn_6()
            return ("Rebirth %d | army power %s / %s"):format(v91, fn_22(v92), fn_22(v93))
        end,
    }
end)()
local v112 = (function()
    local tbl = {}
    local tbl_2 = {}
    local tbl_3 = {}
    local tbl_4 = {}
    local tbl_17 = {}
    for k_3, v in pairs(v71.Potions.Types) do
        table.insert(tbl_17, {id = k_3, name = v.Name, order = v.Order or 0})
    end
    table.sort(tbl_17, function(p1, p2)
        if p1.order == p2.order then
            return p1.name < p2.name
        end
        return p1.order < p2.order
    end)
    for i, v_6 in ipairs(tbl_17) do
        table.insert(tbl, v_6.name)
        tbl_2[v_6.name] = v_6.id
    end
    local tbl_18 = {}
    for k_4, v_7 in pairs(v72.Crates) do
        table.insert(tbl_18, {id = k_4, name = v_7.Name or k_4})
    end
    table.sort(tbl_18, function(p1, p2)
        return p1.name < p2.name
    end)
    for i_2, v_8 in ipairs(tbl_18) do
        table.insert(tbl_3, v_8.name)
        tbl_4[v_8.name] = v_8.id
    end
    local function fn(p1, p2)
        if p1 == "potion" then
            local potion = fn_18().Potion
            return potion and potion.Inventory and potion.Inventory[p2] or 0
        end
        local crate = fn_18().Crate
        return crate and crate.Owned and tonumber(crate.Owned[p2]) or 0
    end
    local function fn_2(p1)
        for k_5 in pairs(tbl_15.potions) do
            local v91 = tbl_2[k_5]
            if p1() and v91 and fn("potion", v91) > 0 then
                local v92 = ((fn_18().Potion.Active or {})[v91] or 0) > (v71.Potions.Types[v91].Rolls and 0 or workspace:GetServerTimeNow())
                if not (tbl_15.drinkWait and v92) then
                    fn_20("Potion", "ConsumePotion", v91)
                    tbl_15.itemInfo = "Drank " .. k_5
                    task.wait(1)
                end
            end
        end
    end
    local function fn_3(p1)
        for k_5 in pairs(tbl_15.crates) do
            local v91 = tbl_4[k_5]
            if p1() and v91 and fn("crate", v91) > 0 then
                local v92, v93 = fn_21("Crate", "Open", v91)
                if v92 and type(v93) == "number" then
                    local v94 = v72.get(v91)
                    local v95 = v94 and v94.Rewards and v94.Rewards[v93]
                    local v96 = v95 and v95.ItemName
                    if v96 == "Income" then
                        v96 = "cash"
                    end
                    tbl_15.itemInfo = "Opened " .. k_5 .. (v96 and ": " .. (v95.Mutation and v95.Mutation .. " " or "") .. v96 or "")
                    tbl_15.equipDirty = true
                end
                task.wait(2)
            end
        end
    end
    return {
        POTIONS = tbl,
        CRATES = tbl_3,
        RefreshDrink = function()
            fn_23("drink", tbl_15.drink, 3, fn_2)
        end,
        RefreshCrate = function()
            fn_23("crate", tbl_15.crate, 3, fn_3)
        end,
        Describe = function()
            local tbl_19 = {}
            for i_3, v_9 in ipairs(tbl) do
                local v91 = fn("potion", tbl_2[v_9])
                if v91 > 0 then
                    table.insert(tbl_19, v_9 .. " x" .. v91)
                end
            end
            for i_4, v_10 in ipairs(tbl_3) do
                local v92 = fn("crate", tbl_4[v_10])
                if v92 > 0 then
                    table.insert(tbl_19, v_10 .. " x" .. v92)
                end
            end
            return #tbl_19 > 0 and table.concat(tbl_19, ", ") or "No potion or crate in your inventory"
        end,
    }
end)()
local v113
if type(v55.CHX_UI_FILE) == "string" and isfile and isfile(v55.CHX_UI_FILE) then
    v113 = readfile(v55.CHX_UI_FILE)
else
    v113 = game:HttpGet("https://raw.githubusercontent.com/Danzi3103/CHXHub/refs/heads/main/CHXHub2.txt")
end
local v114 = loadstring(v113)()
v114:MainCredit({Discord = "https://www.youtube.com/watch?v=xvFZjo5PgG0"})
v114:SetScriptName("Roll Army to Fight")
local v115 = v114:CreateWindow({
    Name = "Roll Army to Fight",
    Subtitle = "Danzi Hub",
    Icon = "swords",
    ToggleUIKeybind = "RightControl",
    KeepOnScreen = true,
    GamesTab = false,
    ConfigurationSaving = {Enabled = true, FolderName = "DanziHub", FileName = "Roll-Army-to-Fight", AutoLoad = true},
    KeySystem = v53,
    KeyInfo = v54,
})
local v116 = v115:CreateTab({Name = "Roll", Desc = "Roll, buy, equip", Icon = "dices", Columns = 1})
local v117 = v115:CreateTab({Name = "Deploy", Desc = "Army and events", Icon = "swords", Columns = 1})
local v118 = v115:CreateTab({Name = "Upgrades", Desc = "Upgrade tree, rebirth, index", Icon = "trending-up", Columns = 1})
local v119 = v115:CreateTab({Name = "Potions & Crates", Desc = "Drink and open", Icon = "flask-conical", Columns = 1})
local v120 = v115:CreateTab({Name = "Settings", Desc = "Anti-AFK, stop, menu key, configs", Icon = "settings", Columns = 1})
local function fn_28(p1)
    local tbl = {}
    if type(p1) ~= "table" then
        p1 = {p1}
    end
    for k_3, v in pairs(p1) do
        if type(k_3) == "number" then
            tbl[v] = true
        elseif v then
            tbl[k_3] = true
        end
    end
    return tbl
end
local function fn_29(p1)
    return type(p1) == "table" and p1[1] or p1
end
local tbl_20 = {}
local function fn_30(p1, p2, p3, p4, p5, p6)
    tbl_20[p4] = {key = p5, refresh = p6}
    p1:CreateToggle({
        Name = p2,
        Desc = p3,
        Default = false,
        Flag = p4,
        Callback = function(p1_2)
            tbl_15[p5] = p1_2
            if p6 then
                p6()
            end
        end,
    })
end
local function fn_31(p1, p2, p3, p4, p5, p6, p7)
    p1:CreateDropdown({
        Name = p2,
        Desc = p3,
        Options = table.clone(p6),
        Default = {},
        Multi = true,
        Flag = p4,
        Callback = function(p1_2)
            tbl_15[p5] = fn_28(p1_2)
            if p7 then
                p7()
            end
        end,
    })
end
v116:CreateLabel({Name = "Roll", Update = v108.Describe, UpdateRate = 0.5})
fn_30(v116, "Auto Roll", "Rolls as soon as the server allows it, from anywhere", "RafRoll", "roll", v108.Refresh)
fn_30(v116, "Auto Buy", "Buys the picked offers. Walks to your podiums when too far", "RafBuy", "buy", v108.Refresh)
fn_30(v116, "Wait for cash", "Stops rolling while a wanted unit is too expensive", "RafWait", "waitCash")
fn_30(v116, "Auto Equip Best", "Equips your strongest units", "RafEquip", "equip", v110.Refresh)
fn_31(v116, "Rarity to buy", "Every unit of these rarities", "RafRarities", "rarities", tbl_7)
fn_31(v116, "Mutation to buy", "Filters the picks above. Alone: any unit with this mutation", "RafMutations", "mutations", tbl_13)
v116:CreateFilteredCardGrid({
    Name = "Units to buy",
    Desc = "Bought on top of the rarities above",
    FilterName = "Show rarity",
    Groups = tbl_9,
    Columns = 4,
    Flag = "RafUnits",
    Callback = function(p1)
        tbl_15.units = fn_28(p1)
    end,
})
v117:CreateLabel({
    Name = "Army",
    Update = function()
        return tbl_15.deployInfo
    end,
    UpdateRate = 1,
})
fn_30(v117, "Auto Deploy", "Sends your army to the target and sends it again when it falls", "RafDeploy", "deploy", v109.Refresh)
v117:CreateDropdown({
    Name = "Deploy target",
    Desc = "Next unowned: your bases, then side bases, then the middle",
    Options = table.clone(v109.TARGETS),
    Default = "Next unowned base",
    Flag = "RafTarget",
    Callback = function(p1)
        tbl_15.deployTarget = fn_29(p1)
        v109.Retarget()
    end,
})
fn_30(v117, "Deploy on events", "Takes priority over the target above while an event runs", "RafOnEvent", "onEvent", v109.Refresh)
fn_31(v117, "Events", "Aliens: the closest base. Walks to its flag only if the order is refused", "RafEvents", "events", v109.EVENTS, v109.Retarget)
v117:CreateLabel({
    Name = "Next events",
    Update = function()
        local function fn(p1, p2)
            local v121 = math.max(0, math.floor((ReplicatedStorage:GetAttribute(p2 .. "EndsAt") or 0) - workspace:GetServerTimeNow()))
            return ("%s %s %d:%02d"):format(p1, ReplicatedStorage:GetAttribute(p2 .. "Phase") == "Active" and "ends in" or "in", v121 // 60, v121 % 60)
        end
        return fn("Aliens", "WeeklyEvent") .. " | " .. fn("Boss", "BossEvent")
    end,
    UpdateRate = 1,
})
v118:CreateLabel({
    Name = "Upgrades",
    Update = function()
        return tbl_15.upgradeInfo
    end,
    UpdateRate = 1,
})
fn_30(v118, "Auto Upgrades", "Buys the cheapest next node of the picked branches", "RafUpgrade", "upgrade", v111.RefreshUpgrade)
fn_31(v118, "Branches to upgrade", "Nodes required to reach a branch are bought too", "RafBranches", "branches", v111.BRANCHES)
local tbl_21 = {
    Off = 0,
    ["$10K"] = 10000.0,
    ["$100K"] = 100000.0,
    ["$500K"] = 500000.0,
    ["$1M"] = 1000000.0,
    ["$10M"] = 10000000.0,
    ["$100M"] = 100000000.0,
}
v118:CreateDropdown({
    Name = "Always keep",
    Desc = "Upgrades never take your cash below this",
    Options = {"Off", "$10K", "$100K", "$500K", "$1M", "$10M", "$100M"},
    Default = "Off",
    Flag = "RafKeep",
    Callback = function(p1)
        tbl_15.keep = tbl_21[fn_29(p1)] or 0
    end,
})
local tbl_22 = {rebirth = "...", items = "..."}
task.spawn(function()
    while fn_15() do
        pcall(function()
            tbl_22.rebirth = v111.DescribeRebirth()
        end)
        pcall(function()
            tbl_22.items = v112.Describe()
        end)
        task.wait(2)
    end
end)
v118:CreateLabel({
    Name = "Rebirth",
    Update = function()
        return tbl_22.rebirth
    end,
    UpdateRate = 2,
})
fn_30(v118, "Auto Rebirth", "Rebirths as soon as your equipped army has the required power", "RafRebirth", "rebirth", v111.RefreshRebirth)
fn_30(v118, "Auto Index Reward", "Claims every finished index reward, all mutations", "RafIndex", "index", v111.RefreshIndex)
v119:CreateLabel({
    Name = "Inventory",
    Update = function()
        return tbl_22.items
    end,
    UpdateRate = 2,
})
v119:CreateLabel({
    Name = "Last action",
    Update = function()
        return tbl_15.itemInfo
    end,
    UpdateRate = 1,
})
fn_30(v119, "Auto Drink potions", "Drinks the picked potions as soon as you own one", "RafDrink", "drink", v112.RefreshDrink)
fn_31(v119, "Potions to drink", nil, "RafPotions", "potions", v112.POTIONS)
fn_30(v119, "One at a time", "Waits for the active potion to end before drinking the same one", "RafDrinkWait", "drinkWait")
fn_30(v119, "Auto Open crates", "Opens the picked crates", "RafCrate", "crate", v112.RefreshCrate)
fn_31(v119, "Crates to open", nil, "RafCrates", "crates", v112.CRATES)
local v122 = false
local v123 = 0
local function fn_32()
    pcall(function()
        VirtualInputManager:SendMouseMoveEvent(math.random(10, 300), math.random(10, 300), game)
    end)
    pcall(function()
        local VirtualUser = game:GetService("VirtualUser")
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end
v120:CreateToggle({
    Name = "Anti-AFK",
    Desc = "Small mouse moves so you are never kicked for idling",
    Default = true,
    Flag = "RafAntiAfk",
    Callback = function(p1)
        v122 = p1
        v123 = v123 + 1
        local v124 = v123
        if not p1 then
            return
        end
        task.spawn(function()
            while v122 and v124 == v123 and fn_15() do
                fn_32()
                task.wait(50)
            end
        end)
    end,
})
fn_16(localPlayer.Idled, function()
    if v122 then
        fn_32()
    end
end)
local function fn_33()
    for k_3, v in pairs(tbl_20) do
        tbl_15[v.key] = false
        local v124 = v114.Flags and v114.Flags[k_3]
        if v124 then
            pcall(function()
                v124:Set(false, true)
            end)
        end
        if v.refresh then
            v.refresh()
        end
    end
end
v120:CreateButton({
    Name = "Stop everything",
    Desc = "Turns every automation off",
    Icon = "octagon-x",
    Callback = fn_33,
})
v120:CreateKeybind({
    Name = "Menu key",
    Desc = "Shows or hides this window",
    Default = "RightControl",
    Flag = "RafMenuKey",
    OnChanged = function(p1)
        pcall(function()
            v115:SetKeybind(p1)
        end)
    end,
})
v120:CreateConfigManager({Name = "Configs"})
v55.CHX_RollArmy = {
    state = tbl_15,
    flags = v114.Flags,
    stopAll = fn_33,
    unload = function()
        if not v56 then
            return
        end
        v56 = false
        for k_3 in pairs(tbl_16) do
            local v124 = tbl_16
            local v125 = k_3
            v124[v125] = v124[v125] + 1
        end
        for i, v in ipairs(tbl_5) do
            pcall(function()
                v:Disconnect()
            end)
        end
        pcall(function()
            v115:Destroy()
        end)
    end,
}
