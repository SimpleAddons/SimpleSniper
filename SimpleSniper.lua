BINDING_HEADER_SIMPLESNIPER = "SimpleSniper"
BINDING_NAME_SIMPLESNIPER_STEP = "Buy Now / Confirm"

local AH = C_AuctionHouse
local SEARCH_INTERVAL = 3
local db, slot, p, key, open, phase, offer, deadline
local automaticQuote,quoteNeedsClick=false,false
local function itemUnavailable(code)
    if issecretvalue and issecretvalue(code) then return false end
    if type(code)~="number" then return false end
    local errors=Enum and Enum.AuctionHouseError
    return errors and (code==errors.ItemNotFound or code==errors.ItemNotAvailable
        or code==errors.NotEnoughItems or code==errors.Unavailable)
end
-- One gate for automatic and uncached-name searches, across all slots.
local allowedAt=0
local function claimSearch()
    local now=GetTime()
    if now<allowedAt then return false end
    if not AH.IsThrottledMessageSystemReady() then
        allowedAt=now+1
        return false
    end
    allowedAt=now+SEARCH_INTERVAL
    return true
end
local media="Interface\\AddOns\\SimpleSniper\\Media\\"
local paper=media.."Parchment"
local leather=media.."LeatherButton"
local green=media.."GreenButton"
local serif=media.."PT_Serif-Web-Bold.ttf"
local ink={.08,.05,.025}
local cream={1,.94,.78}
local locale=GetLocale and GetLocale()
if locale=="koKR" or locale=="zhCN" or locale=="zhTW" or locale=="jaJP" then serif=STANDARD_TEXT_FONT end
local panel = CreateFrame("Frame", "SimpleSniperPanel", UIParent, "BackdropTemplate")
panel:SetSize(352, 460)
panel:SetPoint("RIGHT", UIParent, "RIGHT", -20, 0)
panel:SetFrameStrata("DIALOG")
panel:SetClampedToScreen(true)
panel:SetMovable(true)
panel:EnableMouse(true)
panel:RegisterForDrag("LeftButton")
panel:SetScript("OnDragStart", panel.StartMoving)
panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
local cover=panel:CreateTexture(nil,"BACKGROUND")
cover:SetTexture(media.."Journal")
cover:SetAllPoints()
panel:Hide()

local function font(control,size,color)
    if control:SetFont(serif,size,"")==false then control:SetFont(STANDARD_TEXT_FONT,size,"") end
    control:SetTextColor(unpack(color or ink))
end
local function inset(parent,x,y,w,h)
    local box=CreateFrame("Frame",nil,parent,"BackdropTemplate")
    box:SetPoint("TOPLEFT",x,-y); box:SetSize(w,h)
    box:SetBackdrop({bgFile=paper,edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
    box:SetBackdropColor(.90,.86,.79,1); box:SetBackdropBorderColor(.50,.30,.13,1)
    return box
end
local function label(x,y,w,h,style,parent)
    local t = (parent or panel):CreateFontString(nil,"OVERLAY")
    t:SetPoint("TOPLEFT",x,-y)
    t:SetSize(w,h)
    t:SetJustifyH("LEFT")
    font(t,style=="GameFontNormalLarge" and 20 or style=="GameFontNormalSmall" and 11 or style=="GameFontHighlightSmall" and 11 or 13)
    return t
end
local function paintButton(b)
    local shade=b:IsEnabled() and (b.pressed and .76 or b.hovered and 1 or .96) or .58
    local art=b.selected or b.primary and b:IsEnabled() or false
    for _,texture in ipairs(b.skin) do texture:SetTexture(art and green or leather); texture:SetVertexColor(shade,shade,shade,1) end
    b.caption:SetTextColor(unpack((b:IsEnabled() or b.selected) and cream or {.78,.69,.51}))
end
local function button(x,y,w,h,text,id,parent)
    local b = CreateFrame("Button",id,parent or panel)
    b:SetPoint("TOPLEFT",x,-y)
    b:SetSize(w,h)
    local cap=math.min(h*.32,w/2)
    local left=b:CreateTexture(nil,"BACKGROUND"); left:SetPoint("TOPLEFT"); left:SetPoint("BOTTOMLEFT"); left:SetWidth(cap); left:SetTexCoord(0,.045,0,1)
    local right=b:CreateTexture(nil,"BACKGROUND"); right:SetPoint("TOPRIGHT"); right:SetPoint("BOTTOMRIGHT"); right:SetWidth(cap); right:SetTexCoord(.955,1,0,1)
    local middle=b:CreateTexture(nil,"BACKGROUND"); middle:SetPoint("TOPLEFT",left,"TOPRIGHT"); middle:SetPoint("BOTTOMRIGHT",right,"BOTTOMLEFT"); middle:SetTexCoord(.045,.955,0,1)
    b.skin={left,middle,right}
    b.caption=b:CreateFontString(nil,"OVERLAY")
    b.caption:SetDrawLayer("OVERLAY",7)
    font(b.caption,h>=40 and 15 or 12,cream)
    b.caption:SetPoint("CENTER"); b.caption:SetSize(w-8,h-4); b.caption:SetJustifyH("CENTER"); b.caption:SetJustifyV("MIDDLE")
    b.caption:SetWordWrap(h>=40)
    function b:SetText(value) self.caption:SetText(value); self.caption:Show() end
    function b:GetText() return self.caption:GetText() end
    b:SetText(text)
    b:SetScript("OnEnter",function(self) self.hovered=true; paintButton(self) end)
    b:SetScript("OnLeave",function(self) self.hovered=false; self.pressed=false; paintButton(self) end)
    b:SetScript("OnMouseDown",function(self) self.pressed=true; paintButton(self) end)
    b:SetScript("OnMouseUp",function(self) self.pressed=false; paintButton(self) end)
    b:SetScript("OnEnable",paintButton); b:SetScript("OnDisable",paintButton)
    paintButton(b)
    return b
end
local function field(x,y,w,title,len,numeric,parent)
    label(x,y,w,18,"GameFontNormalSmall",parent):SetText(title)
    local e = CreateFrame("EditBox",nil,parent or panel,"BackdropTemplate")
    e:SetPoint("TOPLEFT",x,-y-20)
    e:SetSize(w,26)
    e:SetBackdrop({bgFile=paper,edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
    e:SetBackdropColor(1.0,.96,.87,1); e:SetBackdropBorderColor(.47,.27,.12,1)
    font(e,14); e:SetTextInsets(6,6,0,0)
    e:SetAutoFocus(false)
    e:SetMaxLetters(len)
    if numeric then e:SetNumeric(true) end
    e:SetScript("OnEscapePressed",e.ClearFocus)
    e:SetScript("OnEnterPressed",e.ClearFocus)
    return e
end
local heading=label(18,13,242,29,"GameFontNormalLarge")
heading:SetText("SimpleSniper")
local close=button(304,17,25,25,"")
for _,angle in ipairs({math.pi/4,-math.pi/4}) do
    local stroke=close:CreateTexture(nil,"OVERLAY",nil,7)
    stroke:SetColorTexture(cream[1],cream[2],cream[3],1)
    stroke:SetSize(2,14); stroke:SetPoint("CENTER"); stroke:SetRotation(angle)
end
local slots = {}
for i=1,5 do
    slots[i]=button(17+(i-1)*64,48,62,25,tostring(i))
    font(slots[i].caption,15,cream)
end
local item = field(18,77,218,"Exact name or item ID",80)
local qty = field(246,77,90,"Target qty",5,true)
local gold = field(18,130,104,"Max each (g)",7,true)
local silver = field(128,130,48,"Silver",2,true)
local copper = field(182,130,48,"Copper",2,true)
local budget = field(236,130,100,"Budget (g)",7,true)
local fields = {item,qty,gold,silver,copper,budget}
local arm = button(17,186,195,27,"Start")
arm.primary=true; paintButton(arm)
local reset = button(217,186,118,27,"Reset totals")
local summary=inset(panel,17,221,318,48)
local itemIcon=summary:CreateTexture(nil,"ARTWORK")
itemIcon:SetPoint("TOPLEFT",6,-6); itemIcon:SetSize(36,36); itemIcon:SetTexCoord(.07,.93,.07,.93)
local name = label(45,3,265,20,"GameFontNormal",summary)
local progress = label(45,23,265,18,"GameFontHighlightSmall",summary)
local quoteBox=inset(panel,17,275,318,42)
local info = label(6,2,306,38,"GameFontHighlightSmall",quoteBox)
info:SetJustifyV("MIDDLE"); info:SetJustifyH("CENTER")
local action = button(17,356,318,43,"BUY NOW","SimpleSniperAction")
action.primary=true; paintButton(action)
action:RegisterForClicks("LeftButtonUp")
local foot = label(23,404,306,36,"GameFontHighlightSmall")
foot:SetJustifyH("CENTER")
local gear=button(274,17,25,25,"")
local gearIcon=gear:CreateTexture(nil,"ARTWORK")
gearIcon:SetTexture("Interface\\AddOns\\SimpleSniper\\Gear"); gearIcon:SetSize(17,17); gearIcon:SetPoint("CENTER")
gear:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
    GameTooltip:SetText("Settings")
    GameTooltip:Show()
end)
gear:SetScript("OnLeave",function() GameTooltip:Hide() end)
local settings=CreateFrame("Frame",nil,panel,"BackdropTemplate")
settings:SetPoint("TOPLEFT",13,-43)
settings:SetSize(326,403)
settings:SetFrameLevel(panel:GetFrameLevel()+10)
settings:SetBackdrop({bgFile=paper,edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
settings:SetBackdropColor(1,1,1,1); settings:SetBackdropBorderColor(.57,.34,.14,1)
settings:EnableMouse(true)
settings:Hide()
local function option(x,y,w,text)
    return button(x,y,w,30,text,nil,settings)
end
label(10,6,306,26,"GameFontNormalLarge",settings):SetText("Settings")
label(10,38,306,22,"GameFontNormal",settings):SetText("Buy Now")
local bind=option(10,65,205,"Choose key")
local clear=option(220,65,96,"Clear")
local hint=label(10,99,306,49,"GameFontHighlightSmall",settings)
local back=option(10,363,306,"Done")
back.primary=true; paintButton(back)
label(10,151,201,18,"GameFontNormalSmall",settings):SetText("Commodity purchase mode")
local mode=option(10,170,200,"")
local batch=field(220,151,96,"Fixed batch limit",5,true,settings)
local policy=option(10,206,306,"")
local explanation=label(10,239,306,51,"GameFontHighlightSmall",settings)
local alert=option(10,292,306,"")
local modes={"Smart Bulk","Fixed Batch","Single"}
local details={
    "Smart Bulk takes the cheapest units up to your target and budget.",
    "Fixed Batch buys up to the batch limit per order, or fewer if needed.",
    "Single buys one unit per order, even when your target is higher."
}
local function explain()
    local cap=db.average and db.mode~=3
        and "Batch average caps the average. Some units may cost more."
        or "Strict each protects every unit. It may limit a batch to one."
    explanation:SetText(details[db.mode].."\n"..cap)
end
local function saveBatch()
    db.batch=math.max(1,math.min(99999,batch:GetNumber()))
    batch:SetText(tostring(db.batch))
end
batch:SetScript("OnEditFocusLost",saveBatch)
local status=label(23,320,306,30,"GameFontNormal")
status:SetJustifyH("CENTER")
local coins=option(10,327,306,"")
local lastDeal
local function play(file)
    PlaySoundFile("Interface\\AddOns\\SimpleSniper\\"..file..".ogg","Master")
end
local temporary,catching,nextScan,scans
local function refreshKey()
    if not db then return end
    local k=GetBindingKey("SIMPLESNIPER_STEP")
    local active=temporary or k or "unbound"
    foot:SetText("Buy: "..active.."    |    Searches: "..(scans or 0).."    |    "..("Auto "..SEARCH_INTERVAL.."s").."\n"..modes[db.mode]..(db.mode==2 and (" x"..db.batch) or "").."  |  "..(db.average and db.mode~=3 and "Batch average" or "Strict each"))
    if not catching then bind:SetText(db.shortcut or "Choose key") end
    clear:SetEnabled(db.shortcut~=nil)
    alert:SetText(db.sound and "Match found sound: On" or "Match found sound: Off")
    coins:SetText(db.coins and "Purchase sound: On" or "Purchase sound: Off")
    mode:SetText(modes[db.mode])
    policy:SetEnabled(db.mode~=3)
    local avg=db.average and db.mode~=3
    policy:SetText(avg and "Price cap: Batch average" or "Price cap: Strict each")
    explain()
end
local function release()
    if temporary and not InCombatLockdown() then
        temporary=nil
        ClearOverrideBindings(panel)
    end
end
local function applyKey()
    if InCombatLockdown() then return end
    release()
    local k=db.shortcut
    if k and panel:IsShown() then
        local used=GetBindingAction(k,true)
        if not used or used=="" then
            SetOverrideBindingClick(panel,false,k,"SimpleSniperAction","LeftButton")
            if GetBindingAction(k,true)=="CLICK SimpleSniperAction:LeftButton" then
                temporary=k
            else
                ClearOverrideBindings(panel)
            end
        end
    end
    refreshKey()
end
local function capture(on,msg)
    catching=on
    settings:EnableKeyboard(on)
    if on then
        settings:SetPropagateKeyboardInput(false)
        bind:SetText("Press a key...")
    end
    hint:SetText(msg or "Pick an unused key such as F8. This shortcut works only while the panel is open.")
    refreshKey()
end
bind:SetScript("OnClick",function()
    if not InCombatLockdown() then capture(true,"Press a free key. Escape cancels.") end
end)
settings:SetScript("OnKeyDown",function(_,k)
    if not catching or InCombatLockdown() then return end
    if k=="ESCAPE" then return capture(false) end
    if k:match("SHIFT$") or k:match("CTRL$") or k:match("ALT$") or k=="UNKNOWN" then return end
    local used=GetBindingAction(k,true)
    if used and used~="" and k~=temporary then
        return capture(false,k.." already has a binding. Choose another key.")
    end
    db.shortcut=k
    applyKey()
    capture(false,temporary and ("Saved "..k.." for this character.") or "Key unavailable. Choose another key.")
end)
clear:SetScript("OnClick",function()
    db.shortcut=nil
    applyKey()
    capture(false,"Panel shortcut cleared. WoW keybindings are unchanged.")
end)
alert:SetScript("OnClick",function()
    db.sound=not db.sound
    capture(false,db.sound and "Match sound preview. Plays when a deal meets your preset limits." or "New deals will appear silently.")
    if db.sound then play("Deal") end
end)
coins:SetScript("OnClick",function()
    db.coins=not db.coins
    capture(false,db.coins and "Coin preview. Plays when the server confirms a purchase." or "Successful purchases will be silent.")
    if db.coins then play("Coins") end
end)
mode:SetScript("OnClick",function()
    batch:ClearFocus()
    db.mode=db.mode%3+1
    capture(false,({"Example: 80 left on your target and 50 affordable? Buy up to 50.",
        "Set the batch limit to the right. A limit of 20 splits a target of 60 into at least 3 orders.",
        "A target of 10 takes 10 separate purchases. Single always uses Strict each."})[db.mode])
end)
policy:SetScript("OnClick",function()
    db.average=not db.average
    capture(false,db.average and "At a 2s average cap, a 1s unit and a 3s unit could share a 4s quote if prices shift."
        or "At a 2s cap, no unit can cost more than 2s. Uncertain batches are reduced.")
end)
local function money(v)
    return ("%dg %02ds %02dc"):format(math.floor(v/10000),math.floor(v/100)%100,v%100)
end
local function eachPrice(order)
    return money(math.ceil(order.total/order.n))..(order.n>1 and " avg each" or " each")
end
local lastLabel
local function updateSearch()
    local wait=math.ceil(math.max(allowedAt,nextScan or 0)-GetTime())
    local text=""
    if phase=="waiting" or phase=="lookup" then text="Checking listings..."
    elseif phase=="search" then text=wait>0 and ("Next check in "..wait.."s") or "Checking listings..."
    elseif phase=="buy" then text="Deal found  |  "..p.name
    elseif phase=="confirm" then text="Price verified. Ready to buy."
    elseif phase=="done" then text="Target or budget reached" end
    if text~=lastLabel then status:SetText(text) lastLabel=text end
end
local function draw(msg)
    local active = phase ~= "off"
    local busy = phase=="pending" or phase=="quote"
    local saved = db[slot]
    for i,b in ipairs(slots) do
        b.selected=i==slot
        b:SetText(i..(db[i] and " *" or ""))
        b:SetEnabled(not active)
        paintButton(b)
    end
    for _,e in ipairs(fields) do e:SetEnabled(not active) end
    local review=not active and saved and type(saved.pending)=="table"
    arm:SetText(review and "Count purchase" or active and "Stop" or "Start")
    arm.primary=not active; paintButton(arm)
    reset:SetText(review and "No purchase" or "Reset totals")
    gear:SetEnabled(not busy)
    arm:SetEnabled(not busy and not (saved and saved.pending==true and not active))
    reset:SetEnabled(not active and saved~=nil)
    name:SetText(saved and (saved.name or tostring(saved.id)) or "New preset")
    local texture
    if saved and C_Item and C_Item.GetItemIconByID then
        local ok,value=pcall(C_Item.GetItemIconByID,saved.id)
        if ok and not (issecretvalue and issecretvalue(value)) then texture=value end
    end
    itemIcon:SetTexture(texture or "Interface\\Icons\\INV_Misc_QuestionMark")
    progress:SetText(saved and ("Bought %d / %d    Spent %s"):format(saved.count,saved.qty,money(saved.spent)) or "Enter limits to begin.")
    if msg then info:SetText(msg) end
    local titles={lookup="Finding item...",off="Stopped",search="BUY NOW",waiting="BUY NOW",quote="Checking price...",buy="BUY NOW",confirm="BUY NOW",pending="Purchasing...",done="Finished"}
    updateSearch()
    action:SetEnabled(phase=="buy" or phase=="confirm")
    local actionTitle=phase=="buy" and offer.commodity and quoteNeedsClick and "CHECK PRICE" or titles[phase]
    action:SetText(actionTitle..((phase=="buy" or phase=="confirm") and ("\n"..offer.n.." @ "..eachPrice(offer)) or ""))
    refreshKey()
end
local function state(nextPhase,msg,seconds)
    nextScan=nextPhase=="search" and GetTime()+SEARCH_INTERVAL or nil
    phase=nextPhase
    deadline=seconds and GetTime()+seconds
    draw(msg)
end
local confirmUntil,decision=0,nil
local function load(i,msg)
    lastDeal=nil
    confirmUntil=0
    slot=i
    db.slot=i
    p=db[i]
    key,offer=nil,nil
    local price=p and p.price or 0
    local values={p and (p.name or tostring(p.id)) or "",p and p.qty or 1,math.floor(price/10000),math.floor(price/100)%100,price%100,p and math.floor(p.limit/10000) or 1}
    for j,e in ipairs(fields) do e:ClearFocus() e:SetText(tostring(values[j])) end
    if p and type(p.pending)=="table" then
        msg=("Check mail and gold: %d for %s. Did this purchase go through?"):format(p.pending.n,money(p.pending.total))
    elseif p and p.pending then
        msg="Old purchase unverified. Check mail and gold. Reset totals twice for a fresh allowance."
    end
    state("off",msg or "Set a maximum per unit and a total gold budget. Each preset keeps its own totals.")
end
local function cancel()
    local release=phase=="quote" or phase=="confirm"
    phase="off"
    automaticQuote=false
    if release and AH.CancelCommoditiesPurchase then AH.CancelCommoditiesPurchase() end
end
-- Quotes are shared with the native UI. Abandon our offer on any competing request.
local ownRequest=false
if AH and AH.StartCommoditiesPurchase then
    hooksecurefunc(AH,"StartCommoditiesPurchase",function()
        if not ownRequest and (phase=="quote" or phase=="confirm") then
            load(slot,"Another price request interrupted this preset. Review and restart.")
        end
    end)
end
local function stop()
    cancel()
    load(slot)
end
local function leaveSettings()
    if settings:IsShown() then saveBatch() batch:ClearFocus() end
    capture(false)
    settings:Hide()
end
back:SetScript("OnClick",leaveSettings)
gear:SetScript("OnClick",function()
    if settings:IsShown() then return leaveSettings() end
    if InCombatLockdown() then return end
    if phase~="off" then stop() end
    for _,e in ipairs(fields) do e:ClearFocus() end
    batch:SetText(tostring(db.batch))
    settings:Show()
    capture(false,db.shortcut and not temporary and "Saved key unavailable. Choose a free key." or nil)
end)
for i,b in ipairs(slots) do b:SetScript("OnClick",function() load(i) end) end
local function recordPurchase()
    local tx=p.pending
    p.pending=nil
    p.count=p.count+tx.n
    p.spent=p.spent+tx.total
end
-- Recovery only changes local bookkeeping. Neither button submits an order.
local function resolve(bought)
    if decision~=bought or confirmUntil<=GetTime() then
        decision=bought
        confirmUntil=GetTime()+4
        return draw(bought and "If verified, click Count purchase again within 4 seconds to record it." or
            "If you verified it failed, click No purchase again within 4 seconds.")
    end
    if bought then recordPurchase() else p.pending=nil end
    load(slot,bought and "Purchase recorded. Review totals before starting." or "Order marked failed. Previous totals kept.")
end
reset:SetScript("OnClick",function()
    if type(p.pending)=="table" then return resolve(false) end
    if confirmUntil<=GetTime() then
        confirmUntil=GetTime()+4
        return draw("Click Reset totals again within 4 seconds to allow a fresh full budget.")
    end
    confirmUntil=0
    p.spent,p.count,p.pending=0,0,nil
    load(slot,"Totals cleared. Review limits before starting.")
end)
local function ready(msg)
    ownRequest=false
    automaticQuote=false
    offer=nil
    if p.count>=p.qty or p.spent>=p.limit then
        return state("done","Target or budget reached. Stop to change presets.")
    end
    state("search",msg or ("Maximum "..money(p.price).." each. Checking automatically."))
end
-- Frequently used items can be searched even before the client caches their names.
local knownItems={
    ["linen cloth"]={2589,"Linen Cloth"}, ["wool cloth"]={2592,"Wool Cloth"},
    ["silk cloth"]={4306,"Silk Cloth"}, ["mageweave cloth"]={4338,"Mageweave Cloth"},
    ["runecloth"]={14047,"Runecloth"}, ["felcloth"]={14256,"Felcloth"},
    ["mooncloth"]={14342,"Mooncloth"},
    ["iron ore"]={2772,"Iron Ore"},
}
local function clean(text)
    return (text:match("^%s*(.-)%s*$"):gsub("%s+"," "))
end
local function readable(value)
    return not (issecretvalue and issecretvalue(value))
end
local function safe(fn,...)
    if type(fn)~="function" then return end
    local ok,value=pcall(fn,...)
    if ok and readable(value) then return value end
end
local function normalize(text)
    if readable(text) and type(text)=="string" and text~="" then return clean(text):lower() end
end
local function sameKey(first,second)
    return first and second and first.itemID==second.itemID
        and (first.itemSuffix or 0)==(second.itemSuffix or 0)
        and (first.battlePetSpeciesID or 0)==(second.battlePetSpeciesID or 0)
        and ((second.itemLevel or 0)==0 or (first.itemLevel or 0)==second.itemLevel)
end
local function variantKey(k)
    if (k.itemSuffix or 0)~=0 or (k.battlePetSpeciesID or 0)~=0 then
        return {itemID=k.itemID,itemLevel=k.itemLevel or 0,itemSuffix=k.itemSuffix or 0,battlePetSpeciesID=k.battlePetSpeciesID or 0}
    end
end
local function begin(title,resolved,searchKey)
    local targetKey=searchKey or AH.MakeItemKey(resolved)
    if p and p.count>0 and (p.id~=resolved or not sameKey(p.searchKey or AH.MakeItemKey(p.id),targetKey)
        or not sameKey(targetKey,p.searchKey or AH.MakeItemKey(p.id))) then
        return state("off","Use another slot or reset totals before replacing this item.")
    end
    local price=gold:GetNumber()*10000+silver:GetNumber()*100+copper:GetNumber()
    local limit=budget:GetNumber()*10000
    if price<=0 or limit<=0 or qty:GetNumber()<1 then return state("off","Price, quantity and gold budget must be positive.") end
    p={name=title,id=resolved,searchKey=searchKey,price=price,limit=limit,qty=qty:GetNumber(),spent=p and p.spent or 0,count=p and p.count or 0}
    db[slot]=p
    key=targetKey
    for _,e in ipairs(fields) do e:ClearFocus() end
    item:SetText(title)
    lastDeal=nil
    scans=0
    ready()
    if nextScan then nextScan=GetTime() updateSearch() end
end
local wanted,requested,received,requestedNames,pagePending,nextLookup
local ownBrowse=false
local function itemTitle(id)
    local title=safe(C_Item.GetItemNameByID,id) or safe(C_Item.GetItemInfo,id)
    if normalize(title) then return title end
end
local function browseResult()
    if phase~="lookup" or requested or not received then return end
    local rows=safe(AH.GetBrowseResults)
    if type(rows)~="table" then return end
    local title,id,selected,unloaded
    for _,row in ipairs(rows) do
        local k=row.itemKey
        if k and readable(k.itemID) and type(k.itemID)=="number" and k.itemID>0 then
            local variant=variantKey(k)
            local data=safe(AH.GetItemKeyInfo,k)
            local n=type(data)=="table" and data.itemName
            if not normalize(n) and not variant then n=itemTitle(k.itemID) end
            if normalize(n)==wanted then
                local candidate=variant or AH.MakeItemKey(k.itemID)
                if id and (not sameKey(selected or AH.MakeItemKey(id),candidate)
                    or not sameKey(candidate,selected or AH.MakeItemKey(id))) then
                    return state("off","Multiple items share that name. Enter the numeric item ID.")
                end
                title,id,selected=n,k.itemID,variant
            elseif not normalize(n) then
                unloaded=true
                if not requestedNames[k.itemID] then
                    requestedNames[k.itemID]=true
                    if C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID,k.itemID) end
                end
            end
        end
    end
    local full=not AH.HasFullBrowseResults or safe(AH.HasFullBrowseResults)==true
    if not full then
        if not pagePending and AH.RequestMoreBrowseResults and claimSearch() then
            pagePending=true
            AH.RequestMoreBrowseResults()
        end
        return
    end
    if unloaded then return end
    if id then return begin(title,id,selected) end
    state("off","No exact item name found. Check spelling or enter the numeric item ID.")
end
local function externalBrowse()
    if phase=="lookup" and not requested and not ownBrowse then
        state("off","Another Auction House search interrupted this lookup. Press Start again.")
    end
end
if AH and AH.SendBrowseQuery then
    hooksecurefunc(AH,"SendBrowseQuery",externalBrowse)
    if AH.SearchForItemKeys then hooksecurefunc(AH,"SearchForItemKeys",externalBrowse) end
end
arm:SetScript("OnClick",function()
    if phase=="lookup" then return state("off","Lookup cancelled.") end
    if phase~="off" then return stop() end
    if p and type(p.pending)=="table" then return resolve(true) end
    if InCombatLockdown() then return draw("Wait until combat ends.") end
    confirmUntil=0
    if not AH or not AH.SendSearchQuery or not AH.MakeItemKey then return draw("Forever Auction House API unavailable.") end
    local text=clean(item:GetText())
    local id=tonumber(text:match("^%d+$"))
    if text=="" or (id and (id<1 or id>2147483647)) then return draw("Enter a valid item name or ID.") end
    if p and normalize(p.name)==normalize(text) then return begin(p.name,p.id,p.searchKey) end
    local known=knownItems[text:lower()]
    if known then return begin(known[2],known[1]) end
    if id then
        for _,entry in pairs(knownItems) do
            if id==entry[1] then return begin(entry[2],id) end
        end
    end
    if id then
        local title=itemTitle(id)
        if title then return begin(title,id) end
    else
        local ok,title,link=pcall(C_Item.GetItemInfo,text)
        local resolved=ok and readable(link) and type(link)=="string" and tonumber(link:match("item:(%d+)"))
        if resolved and normalize(title)==normalize(text) and normalize(itemTitle(resolved))==normalize(text) then
            return begin(title,resolved)
        end
    end
    wanted,requested=normalize(text),id
    received,requestedNames,pagePending,nextLookup=false,{},false,0
    if id then
        state("lookup","Loading item data for #"..id.."...",15)
        if C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID,id) end
    elseif claimSearch() then
        state("lookup","Looking up the exact name at the Auction House...",30)
        ownBrowse=true
        AH.SendBrowseQuery({searchString=text,sorts={},filters={},itemClassFilters={}})
        ownBrowse=false
    else
        draw("Auction House busy. Try Start again shortly.")
    end
end)

local function affordable(n,cost)
    return n>0 and cost>0 and n+p.count<=p.qty and cost<=p.price*n and
        cost<=p.limit-p.spent and cost<=GetMoney()
end
-- Total minus one copper for every other unit bounds the most
-- expensive unit even if the quoted composition differs from the scan.
local function safeQuote(n,total)
    return affordable(n,total) and ((db.average and db.mode~=3) or total-(n-1)<=p.price)
end
local function commodities()
    local rows={}
    for i=1,AH.GetNumCommoditySearchResults(p.id) do
        local r=AH.GetCommoditySearchResultInfo(p.id,i)
        if r and r.itemID==p.id and not r.containsOwnerItem and not r.containsAccountItem
            and r.quantity>0 and r.unitPrice>0 then rows[#rows+1]=r end
    end
    if #rows==0 then return nil,"No eligible listings returned." end
    table.sort(rows,function(x,y) return x.unitPrice<y.unitPrice end)
    local low=rows[1].unitPrice
    if low>p.price then return nil,"Lowest: "..money(low).." each. Cap: "..money(p.price).."." end
    local funds=math.min(GetMoney(),p.limit-p.spent)
    if funds<low then return nil,"Lowest: "..money(low)..". Available: "..money(funds).."." end
    local limit=p.qty-p.count
    if db.mode==2 then limit=math.min(limit,db.batch) elseif db.mode==3 then limit=1 end
    local n,total,limited=0,0,false
    for _,r in ipairs(rows) do
        local price=r.unitPrice
        if price>p.price or n>=limit then break end
        local take=math.min(limit-n,r.quantity,math.floor((funds-total)/price))
        if not db.average and price>1 then
            local maxStrict=math.floor((p.price-(total-n))/(price-1))
            if maxStrict<take then take=maxStrict limited=true end
        end
        if take<=0 then break end
        total=total+take*price
        n=n+take
        if take<r.quantity then break end
    end
    if not safeQuote(n,total) then return nil,"No batch fits your limits." end
    return {commodity=true,n=n,total=total,limited=limited}
end
local function unchanged()
    local current=commodities()
    return current and current.n==offer.n and current.total==offer.total
end
local function quoteFallback()
    quoteNeedsClick=true
    automaticQuote=false
    ownRequest=false
    state("buy","The game requires a click to check this price.",8)
end
local function requestQuote(automatic)
    if not unchanged() then return ready("Listing changed. Checking again soon.") end
    phase="quote"
    deadline=GetTime()+6
    nextScan=nil
    automaticQuote=automatic
    ownRequest=true
    local ok=pcall(AH.StartCommoditiesPurchase,p.id,offer.n)
    ownRequest=false
    if phase~="quote" then return end
    if not ok then
        if automatic then return quoteFallback() end
        return load(slot,"The game blocked the price request. Restart SimpleSniper.")
    end
    draw("Checking the current price...")
end
local function best(commodity)
    if commodity then return commodities() end
    local choice,lowest,reason
    local count=AH.GetNumItemSearchResults(key)
    for i=1,count do
        local r=AH.GetItemSearchResultInfo(key,i)
        if r and not r.containsOwnerItem and not r.containsAccountItem and r.quantity>0 then
            local n,cost=r.quantity,r.buyoutAmount
            local matches=sameKey(r.itemKey,key)
            if matches and cost and cost>0 and (not lowest or cost/n<lowest) then
                lowest=cost/n
                if cost>p.price*n then
                    reason="Lowest: "..money(math.ceil(lowest)).." each. Cap: "..money(p.price).."."
                elseif n+p.count>p.qty then
                    reason="Stack of "..n.." exceeds your remaining quantity of "..(p.qty-p.count).."."
                elseif cost>p.limit-p.spent then
                    reason="Cost: "..money(cost)..". Budget left: "..money(p.limit-p.spent).."."
                elseif cost>GetMoney() then
                    reason="Insufficient gold for "..money(cost).."."
                end
            end
            if matches and cost and affordable(n,cost) and (not choice or cost/n<choice.total/choice.n) then
                choice={commodity=commodity,n=n,total=cost,auction=r.auctionID}
            end
        end
    end
    if not choice and not reason then
        reason=count==0 and "No listings returned. Checking again soon." or "No eligible buyouts matching this item and your limits."
    end
    return choice,reason
end
local function scanResult(commodity)
    local reason
    offer,reason=best(commodity)
    if not offer then lastDeal=nil return ready(reason) end
    local ding=not lastDeal or (not commodity and offer.auction~=lastDeal.auction)
    lastDeal=offer
    state("buy",(offer.limited and "Strict cap limits quantity. " or "")..
        eachPrice(offer)..". Cap: "..money(p.price)..".",8)
    if ding and db.sound then play("Deal") end
    if commodity and not quoteNeedsClick then requestQuote(true) end
end
local function expired()
    if deadline and GetTime()>=deadline then
        if phase=="lookup" then
            state("off","Lookup timed out. Try Start again or use an item ID.")
        elseif phase=="pending" then
            stop()
        elseif phase=="quote" and automaticQuote then
            cancel()
            quoteFallback()
        else
            cancel()
            ready("Result expired. Checking again soon.")
        end
        return true
    end
end
-- The refresh timer can issue searches only. Only Buy Now can start a transaction.
local function search()
    if phase~="search" or not open or not panel:IsVisible() or settings:IsShown() or InCombatLockdown() then return end
    if GetTime()<math.max(allowedAt,nextScan or 0) then return end
    if not claimSearch() then
        if nextScan then nextScan=allowedAt end
        return draw("Auction House busy. Waiting for search availability.")
    end
    scans=scans+1
    state("waiting","Waiting for current listings.",10)
    AH.SendSearchQuery(key,{},true)
end
-- Consume the displayed order once, before calling into the game.
local function submit()
    p.pending={n=offer.n,total=offer.total}
    state("pending","Waiting for the server. Further presses ignored.",12)
    if offer.commodity then AH.ConfirmCommoditiesPurchase(p.id,offer.n)
    else AH.PlaceBid(offer.auction,offer.total) end
end
function SimpleSniperStep()
    if not open or not panel:IsVisible() or settings:IsShown() or InCombatLockdown() or phase=="off" or expired() then return end
    if phase=="confirm" then
        if AH.GetQuoteDurationRemaining()<=0 or not safeQuote(offer.n,offer.total) or not unchanged() then
            cancel()
            return ready("Price or availability changed. No purchase sent.")
        end
        return submit()
    end
    if phase~="buy" then return end
    if not affordable(offer.n,offer.total) then return ready("Limits changed. Checking again soon.") end
    if offer.commodity then
        if not unchanged() then return ready("Listing changed. Checking again soon.") end
        requestQuote(false)
    else
        local current=best(false)
        if not current or current.auction~=offer.auction or current.total~=offer.total or current.n~=offer.n then
            return ready("Auction changed. Checking again soon.")
        end
        submit()
    end
end
action:SetScript("OnClick",SimpleSniperStep)
panel:SetScript("OnUpdate",function()
    if expired() then return end
    if phase=="search" then
        updateSearch()
        if nextScan and GetTime()>=math.max(nextScan,allowedAt) then search() end
    elseif phase=="lookup" and GetTime()>=(nextLookup or 0) then
        nextLookup=GetTime()+.3
        if requested then
            local title=itemTitle(requested)
            if title then begin(title,requested) end
        else browseResult() end
    end
end)
panel:SetScript("OnHide",function() release() if db then leaveSettings() stop() end end)
close:SetScript("OnClick",function() panel:Hide() end)
SLASH_SIMPLESNIPER1="/ss"
SLASH_SIMPLESNIPER2="/simplesniper"
SlashCmdList.SIMPLESNIPER=function()
    if not open then return print("SimpleSniper: Open the Auction House first.") end
    if InCombatLockdown() then return end
    panel:SetShown(not panel:IsShown())
    if panel:IsShown() then applyKey() end
end
local events=CreateFrame("Frame")
for _,event in ipairs({"ADDON_LOADED","ADDON_ACTION_BLOCKED","ADDON_ACTION_FORBIDDEN","ITEM_DATA_LOAD_RESULT","ITEM_KEY_ITEM_INFO_RECEIVED","AUCTION_HOUSE_BROWSE_RESULTS_UPDATED","AUCTION_HOUSE_BROWSE_RESULTS_ADDED","AUCTION_HOUSE_BROWSE_FAILURE","AUCTION_HOUSE_SHOW","AUCTION_HOUSE_CLOSED",
    "COMMODITY_SEARCH_RESULTS_UPDATED","ITEM_SEARCH_RESULTS_UPDATED","COMMODITY_PRICE_UPDATED",
    "COMMODITY_PRICE_UNAVAILABLE","COMMODITY_PURCHASE_SUCCEEDED","COMMODITY_PURCHASED","COMMODITY_PURCHASE_FAILED",
    "AUCTION_HOUSE_PURCHASE_COMPLETED","AUCTION_HOUSE_SHOW_ERROR","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","UPDATE_BINDINGS"}) do
    events:RegisterEvent(event)
end
events:SetScript("OnEvent",function(_,event,a,b)
    if event=="ADDON_LOADED" then
        if a=="SimpleSniper" then
            SimpleSniperDB=SimpleSniperDB or {}
            db=SimpleSniperDB
            if db.sound==nil then db.sound=true end
            if db.coins==nil then db.coins=true end
            -- Upgrade the previous implicit default once; keep configured modes.
            if not db.strictDefaultInitialized then
                if db.mode==nil or (db.mode==1 and db.average==nil) then
                    db.mode=3
                end
                db.strictDefaultInitialized=true
            end
            db.mode=db.mode or 3
            if db.average==nil then db.average=false end
            db.batch=db.batch or 20
            load(db.slot or 1)
        end
    elseif event=="ADDON_ACTION_BLOCKED" or event=="ADDON_ACTION_FORBIDDEN" then
        if a=="SimpleSniper" and db then
            local blocked=tostring(b)
            if ownRequest then blocked=blocked.." (while requesting a commodity quote)" end
            print("SimpleSniper: WoW blocked "..blocked.." during "..tostring(phase)..".")
            if phase=="quote" and automaticQuote then
                quoteFallback()
            elseif phase=="quote" or phase=="confirm" or phase=="waiting" then
                load(slot,"WoW blocked an action. See chat for details.")
            elseif phase=="pending" then
                draw("WoW blocked an action. Check mail and gold before retrying.")
            end
        end
    elseif event=="UPDATE_BINDINGS" then refreshKey()
    elseif event=="PLAYER_REGEN_ENABLED" then release()
    elseif event=="AUCTION_HOUSE_SHOW" then
        open=true
        panel:Show()
        applyKey()
    elseif event=="AUCTION_HOUSE_CLOSED" then
        open=false
        panel:Hide()
    elseif event=="PLAYER_REGEN_DISABLED" then panel:Hide()
    elseif not open or phase=="off" or expired() then return
    elseif phase=="lookup" then
        if requested and event=="ITEM_DATA_LOAD_RESULT" and a==requested then
            local title=itemTitle(requested)
            if title then begin(title,requested)
            elseif b==false then
                state("off","Item data unavailable. Check the ID and try again.")
            end
        elseif not requested and (event=="AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" or event=="AUCTION_HOUSE_BROWSE_RESULTS_ADDED") then
            received,pagePending,nextLookup=true,false,0
        elseif not requested and (event=="ITEM_DATA_LOAD_RESULT" or event=="ITEM_KEY_ITEM_INFO_RECEIVED") then
            nextLookup=0
        elseif event=="AUCTION_HOUSE_SHOW_ERROR" or event=="AUCTION_HOUSE_BROWSE_FAILURE" then
            state("off","Auction House lookup failed. Try an item ID.")
        end
    elseif phase=="waiting" and event=="COMMODITY_SEARCH_RESULTS_UPDATED" and a==p.id then scanResult(true)
    elseif phase=="waiting" and event=="ITEM_SEARCH_RESULTS_UPDATED" and sameKey(a,key) then scanResult(false)
    elseif event=="COMMODITY_PRICE_UPDATED" and phase=="confirm" then
        cancel()
        ready("Quote updated. Check a fresh offer.")
    elseif event=="COMMODITY_PRICE_UPDATED" and phase=="quote" then
        -- This response has no item ID. Only accept it for the one live
        -- request, with an unchanged quantity, total and valid quote.
        if not panel:IsVisible() or settings:IsShown() or InCombatLockdown()
            or not a or a<=0 or a>p.price or b~=offer.total or AH.GetQuoteDurationRemaining()<=0
            or not safeQuote(offer.n,b) or not unchanged() then
            cancel()
            return ready("Price changed or expired. No purchase sent.")
        end
        -- The quote is only a price check. The player must still click to buy.
        automaticQuote=false
        state("confirm",eachPrice(offer)..". Cap: "..money(p.price)..".",math.min(5,AH.GetQuoteDurationRemaining()))
    elseif phase=="pending" then
        -- Forever's buy dialog uses SUCCEEDED (no payload). Consume the first
        -- matching signal only, while our own order is still outstanding.
        if (offer.commodity and event=="COMMODITY_PURCHASE_SUCCEEDED") or
           (offer.commodity and event=="COMMODITY_PURCHASED" and a==p.id and b==offer.n) or
           (not offer.commodity and event=="AUCTION_HOUSE_PURCHASE_COMPLETED" and a==offer.auction) then
            recordPurchase()
            lastDeal=nil
            ready("Purchase confirmed.")
            if db.coins then play("Coins") end
        elseif offer.commodity and event=="COMMODITY_PURCHASE_FAILED" then
            p.pending=nil
            ready("Purchase failed.")
        elseif event=="AUCTION_HOUSE_SHOW_ERROR" then
            draw(itemUnavailable(a) and "Item no longer available. Waiting for purchase result."
                or "Auction House error. Waiting for the purchase result.")
        end
    elseif event=="COMMODITY_PRICE_UNAVAILABLE" and (phase=="quote" or phase=="confirm") then
        cancel()
        ready("Quote unavailable. Checking again soon.")
    elseif event=="AUCTION_HOUSE_SHOW_ERROR" then
        cancel()
        load(slot,itemUnavailable(a) and "Item no longer available. Restart SimpleSniper."
            or "Auction House request stopped. Check the game message before restarting.")
    end
end)
