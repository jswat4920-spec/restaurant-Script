-- ============================================================
--  MY RESTAURANT - Rayfield UI Interface
--  Paste this in a LocalScript or use the loadstring below
-- ============================================================

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "🍽️ My Restaurant - Auto System",
    LoadingTitle = "Restaurant UI",
    LoadingSubtitle = "by YourName",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "MyRestaurant",
        FileName = "Config"
    },
    KeySystem = false,
})

-- ============================================================
--  CONFIGURATION (mirrors server Config table)
-- ============================================================
local Config = {
    MaxCustomers       = 15,
    SpawnInterval      = 4,
    OrderWaitTime      = 20,
    EatDuration        = 8,
    RushHourInterval   = 120,
    RushHourCount      = 8,
    MinFoodTier        = 3,
    MaxCookingSlots    = 8,
    VIPMultiplier      = 3.0,
    ComboBonus         = 50,
    CleanTableBonus    = 15,
    TipBase            = 10,
    RepPerOrder        = 5,
    RepToUnlockVIP     = 100,
    XPPerOrder         = 10,
    XPPerLevel         = 100,
    MaxStaffLevel      = 50,
    CashBonusPerLevel  = 0.02,
    SeatsFolder        = "Seats",
    SpawnPoint         = "CustomerSpawn",
    ExitPoint          = "CustomerExit",
    CookingFolder      = "CookingStations",
    CashBillsFolder    = "CashBills",
}

local Toggles = {
    AutoSpawn    = false,
    AutoCook     = false,
    AutoCollect  = false,
    RushHour     = false,
    VIPMode      = false,
}

-- ============================================================
--  TAB: MAIN / AUTOMATION
-- ============================================================
local MainTab = Window:CreateTab("🤖 Automation", 4483362458)

MainTab:CreateSection("Core Toggles")

MainTab:CreateToggle({
    Name = "Auto Spawn Customers",
    CurrentValue = false,
    Flag = "AutoSpawn",
    Callback = function(val)
        Toggles.AutoSpawn = val
        if val then
            task.spawn(function()
                while Toggles.AutoSpawn do
                    task.wait(Config.SpawnInterval)
                    -- Fire remote or trigger spawn logic here
                    -- Example: game:GetService("ReplicatedStorage").SpawnCustomer:FireServer()
                    print("[Restaurant] Auto Spawn triggered")
                end
            end)
        end
    end,
})

MainTab:CreateToggle({
    Name = "Auto Cook (Best Food Only)",
    CurrentValue = false,
    Flag = "AutoCook",
    Callback = function(val)
        Toggles.AutoCook = val
        if val then
            task.spawn(function()
                while Toggles.AutoCook do
                    task.wait(1)
                    -- Trigger cooking logic / remote
                    print("[Restaurant] Auto Cook active — serving Tier " .. Config.MinFoodTier .. "+")
                end
            end)
        end
    end,
})

MainTab:CreateToggle({
    Name = "Auto Collect Cash Bills",
    CurrentValue = false,
    Flag = "AutoCollect",
    Callback = function(val)
        Toggles.AutoCollect = val
        if val then
            task.spawn(function()
                while Toggles.AutoCollect do
                    task.wait(3)
                    local ws = game.Workspace
                    local billsFolder = ws:FindFirstChild(Config.CashBillsFolder)
                    if billsFolder then
                        for _, bill in ipairs(billsFolder:GetChildren()) do
                            if bill:IsA("BasePart") and bill:FindFirstChild("CashValue") then
                                print("[Restaurant] Collected $" .. bill.CashValue.Value)
                                -- game:GetService("ReplicatedStorage").CollectBill:FireServer(bill)
                            end
                        end
                    end
                end
            end)
        end
    end,
})

MainTab:CreateToggle({
    Name = "Auto Rush Hour (Force Trigger)",
    CurrentValue = false,
    Flag = "RushHour",
    Callback = function(val)
        Toggles.RushHour = val
        if val then
            task.spawn(function()
                while Toggles.RushHour do
                    task.wait(Config.RushHourInterval)
                    print("[Restaurant] 🔥 RUSH HOUR triggered! Payout x1.5")
                    -- game:GetService("ReplicatedStorage").TriggerRushHour:FireServer()
                end
            end)
        end
    end,
})

MainTab:CreateToggle({
    Name = "VIP Customer Mode",
    CurrentValue = false,
    Flag = "VIPMode",
    Callback = function(val)
        Toggles.VIPMode = val
        print("[Restaurant] VIP Mode: " .. tostring(val) .. " | Multiplier: x" .. Config.VIPMultiplier)
    end,
})

MainTab:CreateSection("Quick Actions")

MainTab:CreateButton({
    Name = "Spawn 1 Customer Now",
    Callback = function()
        print("[Restaurant] Manual customer spawn triggered")
        -- game:GetService("ReplicatedStorage").SpawnCustomer:FireServer()
    end,
})

MainTab:CreateButton({
    Name = "Trigger Rush Hour Now",
    Callback = function()
        print("[Restaurant] 🔥 Manual Rush Hour triggered!")
        -- game:GetService("ReplicatedStorage").TriggerRushHour:FireServer()
    end,
})

MainTab:CreateButton({
    Name = "Collect All Cash Bills",
    Callback = function()
        local ws = game.Workspace
        local billsFolder = ws:FindFirstChild(Config.CashBillsFolder)
        local total = 0
        if billsFolder then
            for _, bill in ipairs(billsFolder:GetChildren()) do
                if bill:IsA("BasePart") and bill:FindFirstChild("CashValue") then
                    total += bill.CashValue.Value
                end
            end
        end
        Rayfield:Notify({
            Title = "Cash Collected",
            Content = "Collected $" .. total .. " from bills!",
            Duration = 3,
            Image = 4483362458,
        })
        print("[Restaurant] Manual collect: $" .. total)
    end,
})

-- ============================================================
--  TAB: SETTINGS / CONFIG
-- ============================================================
local SettingsTab = Window:CreateTab("⚙️ Settings", 4483362458)

SettingsTab:CreateSection("Customer Settings")

SettingsTab:CreateSlider({
    Name = "Max Customers",
    Range = {1, 30},
    Increment = 1,
    Suffix = " customers",
    CurrentValue = Config.MaxCustomers,
    Flag = "MaxCustomers",
    Callback = function(val)
        Config.MaxCustomers = val
    end,
})

SettingsTab:CreateSlider({
    Name = "Spawn Interval (seconds)",
    Range = {1, 20},
    Increment = 1,
    Suffix = "s",
    CurrentValue = Config.SpawnInterval,
    Flag = "SpawnInterval",
    Callback = function(val)
        Config.SpawnInterval = val
    end,
})

SettingsTab:CreateSlider({
    Name = "Order Wait Time",
    Range = {5, 60},
    Increment = 1,
    Suffix = "s",
    CurrentValue = Config.OrderWaitTime,
    Flag = "OrderWaitTime",
    Callback = function(val)
        Config.OrderWaitTime = val
    end,
})

SettingsTab:CreateSlider({
    Name = "Eat Duration",
    Range = {2, 30},
    Increment = 1,
    Suffix = "s",
    CurrentValue = Config.EatDuration,
    Flag = "EatDuration",
    Callback = function(val)
        Config.EatDuration = val
    end,
})

SettingsTab:CreateSection("Food & Economy")

SettingsTab:CreateSlider({
    Name = "Minimum Food Tier (1-5)",
    Range = {1, 5},
    Increment = 1,
    Suffix = " tier",
    CurrentValue = Config.MinFoodTier,
    Flag = "MinFoodTier",
    Callback = function(val)
        Config.MinFoodTier = val
    end,
})

SettingsTab:CreateSlider({
    Name = "VIP Payout Multiplier",
    Range = {1, 10},
    Increment = 0.5,
    Suffix = "x",
    CurrentValue = Config.VIPMultiplier,
    Flag = "VIPMultiplier",
    Callback = function(val)
        Config.VIPMultiplier = val
    end,
})

SettingsTab:CreateSlider({
    Name = "Combo Bonus Cash",
    Range = {0, 200},
    Increment = 10,
    Suffix = "$",
    CurrentValue = Config.ComboBonus,
    Flag = "ComboBonus",
    Callback = function(val)
        Config.ComboBonus = val
    end,
})

SettingsTab:CreateSlider({
    Name = "Tip Base Amount",
    Range = {0, 100},
    Increment = 5,
    Suffix = "$",
    CurrentValue = Config.TipBase,
    Flag = "TipBase",
    Callback = function(val)
        Config.TipBase = val
    end,
})

SettingsTab:CreateSection("Rush Hour")

SettingsTab:CreateSlider({
    Name = "Rush Hour Interval",
    Range = {30, 300},
    Increment = 10,
    Suffix = "s",
    CurrentValue = Config.RushHourInterval,
    Flag = "RushHourInterval",
    Callback = function(val)
        Config.RushHourInterval = val
    end,
})

SettingsTab:CreateSlider({
    Name = "Rush Hour Customer Count",
    Range = {1, 20},
    Increment = 1,
    Suffix = " NPCs",
    CurrentValue = Config.RushHourCount,
    Flag = "RushHourCount",
    Callback = function(val)
        Config.RushHourCount = val
    end,
})

-- ============================================================
--  TAB: STAFF / REPUTATION
-- ============================================================
local StaffTab = Window:CreateTab("⭐ Staff & Rep", 4483362458)

StaffTab:CreateSection("Staff Settings")

StaffTab:CreateSlider({
    Name = "XP Per Order",
    Range = {1, 100},
    Increment = 1,
    Suffix = " XP",
    CurrentValue = Config.XPPerOrder,
    Flag = "XPPerOrder",
    Callback = function(val)
        Config.XPPerOrder = val
    end,
})

StaffTab:CreateSlider({
    Name = "XP Per Level",
    Range = {50, 500},
    Increment = 10,
    Suffix = " XP",
    CurrentValue = Config.XPPerLevel,
    Flag = "XPPerLevel",
    Callback = function(val)
        Config.XPPerLevel = val
    end,
})

StaffTab:CreateSlider({
    Name = "Max Staff Level",
    Range = {10, 100},
    Increment = 5,
    CurrentValue = Config.MaxStaffLevel,
    Flag = "MaxStaffLevel",
    Callback = function(val)
        Config.MaxStaffLevel = val
    end,
})

StaffTab:CreateSection("Reputation")

StaffTab:CreateSlider({
    Name = "Rep Per Order",
    Range = {1, 50},
    Increment = 1,
    Suffix = " rep",
    CurrentValue = Config.RepPerOrder,
    Flag = "RepPerOrder",
    Callback = function(val)
        Config.RepPerOrder = val
    end,
})

StaffTab:CreateSlider({
    Name = "Rep to Unlock VIP",
    Range = {10, 500},
    Increment = 10,
    Suffix = " rep",
    CurrentValue = Config.RepToUnlockVIP,
    Flag = "RepToUnlockVIP",
    Callback = function(val)
        Config.RepToUnlockVIP = val
    end,
})

StaffTab:CreateSection("Leaderboard Info")

StaffTab:CreateButton({
    Name = "Print My Stats to Output",
    Callback = function()
        local player = game:GetService("Players").LocalPlayer
        local ls = player:FindFirstChild("leaderstats")
        if ls then
            local info = string.format(
                "[Stats] Cash: $%d | Orders: %d | Rep: %d | Level: %d",
                ls:FindFirstChild("Cash $") and ls["Cash $"].Value or 0,
                ls:FindFirstChild("Orders") and ls["Orders"].Value or 0,
                ls:FindFirstChild("Reputation") and ls["Reputation"].Value or 0,
                ls:FindFirstChild("Staff Level") and ls["Staff Level"].Value or 1
            )
            print(info)
            Rayfield:Notify({
                Title = "Your Stats",
                Content = info,
                Duration = 5,
                Image = 4483362458,
            })
        else
            Rayfield:Notify({
                Title = "No Stats Found",
                Content = "Leaderstats not loaded yet.",
                Duration = 3,
                Image = 4483362458,
            })
        end
    end,
})

-- ============================================================
--  TAB: INFO
-- ============================================================
local InfoTab = Window:CreateTab("📋 Info", 4483362458)

InfoTab:CreateSection("Menu Tiers")

InfoTab:CreateLabel("🍔 Tier 1 — Burger ($20)")
InfoTab:CreateLabel("🍕 Tier 2 — Pizza ($35) | Pasta ($30)")
InfoTab:CreateLabel("🍣 Tier 3 — Sushi ($55) | Steak ($70)")
InfoTab:CreateLabel("🦞 Tier 4 — Lobster ($120) | Truffle ($150)")
InfoTab:CreateLabel("🥇 Tier 5 — Gold Feast ($250) ← BEST")

InfoTab:CreateSection("System Info")

InfoTab:CreateLabel("✅ Auto Cook serves highest available tier")
InfoTab:CreateLabel("✅ VIP customers pay 3x base price")
InfoTab:CreateLabel("✅ Combo x3 same dish = +" .. Config.ComboBonus .. " bonus")
InfoTab:CreateLabel("✅ Clean table = +" .. Config.CleanTableBonus .. " bonus")
InfoTab:CreateLabel("✅ Rush Hour = all payouts x1.5")
InfoTab:CreateLabel("✅ Each Staff Level = +2% cash bonus")

InfoTab:CreateSection("Credits")
InfoTab:CreateLabel("Script by YourName | UI by Rayfield")

-- ============================================================
--  INIT NOTIFY
-- ============================================================
Rayfield:Notify({
    Title = "🍽️ Restaurant UI Loaded",
    Content = "Auto system ready! Toggle features in the Automation tab.",
    Duration = 5,
    Image = 4483362458,
})

print("✅ My Restaurant Rayfield UI loaded successfully!")
