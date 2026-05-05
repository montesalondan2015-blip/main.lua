if_G.MockTradeScriptLoaded then
    return
end
_G.MockTradeScriptLoaded = true
local Services = {
    Players = game:GetService('Players'),
    ReplicatedStorage = game:GetService('ReplicatedStorage'),
    RunService = game:GetService('RunService'),
    UserInputService = game:GetService('UserInputService'),
    TweenService = game:GetService('TweenService'),
    HttpService = game:GetService('HttpService'),
    Chat = game:GetService('Chat')
}
pcall(function()
    setthreadidentity(2)
end)
local fakePlayerIds = {}
_G.fakePlayerIds = fakePlayerIds
task.spawn(function()
    task.wait(0.1)
    local SettingsHelper = require(Services.ReplicatedStorage:WaitForChild('Fsys')).load('SettingsHelper')
    local original_get_setting_server = SettingsHelper.get_setting_server
    SettingsHelper.get_setting_server = function(player, settingName, ...)
        if player and player.UserId then
            if fakePlayerIds[player.UserId] then return false end
            if not Services.Players:GetPlayerByUserId(player.UserId) then return false end
        end
        local args = { ... }
        local success, result = pcall(function()
            return original_get_setting_server(player, settingName, table.unpack(args))
        end)
        if success then return result else return false end
    end
end)
task.spawn(function()
    task.wait(0.1)
    local FamilyHelper = require(Services.ReplicatedStorage:WaitForChild('Fsys')).load('FamilyHelper')
    local original_are_friends_family = FamilyHelper.are_friends_family
    local original_is_my_friend_or_family = FamilyHelper.is_my_friend_or_family
    local original_are_family_because_friends = FamilyHelper.are_family_because_friends
    local original_is_my_family_because_friend = FamilyHelper.is_my_family_because_friend
    FamilyHelper.are_friends_family = function(player1, player2)
        if player1 and player2 and (fakePlayerIds[player1.UserId] or fakePlayerIds[player2.UserId]) then return false end
        return original_are_friends_family(player1, player2)
    end
    FamilyHelper.is_my_friend_or_family = function(player)
        if player and fakePlayerIds[player.UserId] then return false end
        return original_is_my_friend_or_family(player)
    end
    FamilyHelper.are_family_because_friends = function(player1, player2)
        if player1 and player2 and (fakePlayerIds[player1.UserId] or fakePlayerIds[player2.UserId]) then return false end
        return original_are_family_because_friends(player1, player2)
    end
    FamilyHelper.is_my_family_because_friend = function(player)
        if player and fakePlayerIds[player.UserId] then return false end
        return original_is_my_family_because_friend(player)
    end
end)
local Fsys = require(Services.ReplicatedStorage:WaitForChild('Fsys'))
local Modules = {
    UIManager = Fsys.load('UIManager'),
    ClientData = Fsys.load('ClientData'),
    TableUtil = Fsys.load('TableUtil'),
    RouterClient = Fsys.load('RouterClient'),
    InventoryDB = Fsys.load('InventoryDB'),
    animationManager = Fsys.load('AnimationManager'),
    ColorThemeManager = Fsys.load('ColorThemeManager')
}
if Modules.UIManager.wait_for_initialization then
    Modules.UIManager:wait_for_initialization()
else
    task.wait(2)
end
local Apps = {
    TradeApp = Modules.UIManager.apps.TradeApp,
    BackpackApp = Modules.UIManager.apps.BackpackApp,
    DialogApp = Modules.UIManager.apps.DialogApp,
    HintApp = Modules.UIManager.apps.HintApp,
    SettingsApp = Modules.UIManager.apps.SettingsApp,
    PlayerProfileApp = Modules.UIManager.apps.PlayerProfileApp,
    TradeHistoryApp = Modules.UIManager.apps.TradeHistoryApp,
    TradePreviewApp = Modules.UIManager.apps.TradePreviewApp
}
local NegotiationFrame = Services.Players.LocalPlayer.PlayerGui.TradeApp.Frame.NegotiationFrame
local ConfirmationFrame = Services.Players.LocalPlayer.PlayerGui.TradeApp.Frame.ConfirmationFrame
do
    local originalDialog = Apps.DialogApp.dialog
    Apps.DialogApp.dialog = function(self, data, ...)
        if data and data.text then
            data.text = data.text:gsub("suggestion", "boost"):gsub("Suggestion", "Boost"):gsub("suggest", "boost"):gsub("Suggest", "Boost")
        end
        if data and data.right then
            data.right = data.right:gsub("Suggest", "Boost")
        end
        if data and data.left then
            data.left = data.left:gsub("Suggest", "Boost")
        end
        return originalDialog(self, data, ...)
    end
end
local function FriendHighlight(FriendValue) NegotiationFrame.FriendHighlight.Visible = FriendValue NegotiationFrame.FriendBorder.Visible = FriendValue NegotiationFrame.Header.PartnerFrame.NameLabel.FriendLabel.Visible= FriendValue
    local ColorThemeManagerColor = Modules.ColorThemeManager.lookup(FriendValue and 'background' or 'saturated') NegotiationFrame.Header.PartnerFrame.ProfileIcon.ImageColor3 = ColorThemeManagerColor NegotiationFrame.Header.PartnerFrame.NameLabel.TextColor3 = ColorThemeManager
