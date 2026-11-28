--Hollow Rift Empress
--@str0 Discard or destroy down to 3 cards
--@str15 Void Summon
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	--Void Summon: 1 card from your side of the field + 3 cards from either player's Spell & Trap Zones
	EMU.AddVoidProcedure(c,id,function(mc,tp) return mc:IsOnField() and (mc:IsControler(tp) or mc:IsLocation(LOCATION_STZONE)) end,LOCATION_ONFIELD,LOCATION_STZONE,4,4,s.goal)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_HANDES+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(function(e) return EMU.IsVoidSummoned(e:GetHandler()) end)
	e1:SetOperation(s.trimop)
	c:RegisterEffect(e1)
	--no more than 1 card added to the hand each turn
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_TO_HAND)
	e2:SetRange(LOCATION_MZONE)
	e2:SetOperation(function(e,tp,eg)
		for tc in eg:Iter() do
			if not tc:IsPreviousLocation(LOCATION_HAND) then Duel.RegisterFlagEffect(tc:GetControler(),id,RESET_PHASE|PHASE_END,0,1) end
		end
	end)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CANNOT_TO_HAND)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(0xff,0xff)
	e3:SetTarget(function(e,tc) return not tc:IsLocation(LOCATION_HAND) and Duel.GetFlagEffect(tc:GetOwner(),id)>0 end)
	c:RegisterEffect(e3)
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetCode(EFFECT_CANNOT_DRAW)
	e4:SetRange(LOCATION_MZONE)
	e4:SetTargetRange(1,0)
	e4:SetCondition(function(e) return Duel.GetFlagEffect(e:GetHandlerPlayer(),id)>0 end)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetTargetRange(0,1)
	e5:SetCondition(function(e) return Duel.GetFlagEffect(1-e:GetHandlerPlayer(),id)>0 end)
	c:RegisterEffect(e5)
	--Set Spells/Traps cannot be activated
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_FIELD)
	e6:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e6:SetCode(EFFECT_CANNOT_ACTIVATE)
	e6:SetRange(LOCATION_MZONE)
	e6:SetTargetRange(1,1)
	e6:SetValue(function(e,re) local rc=re:GetHandler() return re:IsHasType(EFFECT_TYPE_ACTIVATE) and rc:IsLocation(LOCATION_SZONE) and rc:IsFacedown() end)
	c:RegisterEffect(e6)
end
function s.goal(sg,tp)
	if #sg~=4 then return false end
	for tc in sg:Iter() do
		if tc:IsControler(tp) then
			local rest=sg:Clone() rest:RemoveCard(tc)
			if rest:FilterCount(Card.IsLocation,nil,LOCATION_STZONE)==3 then return true end
		end
	end
	return false
end
function s.trimop(e,tp,eg,ep,ev,re,r,rp)
	for _,p in ipairs({tp,1-tp}) do
		local g=Duel.GetMatchingGroup(function(tc) return tc:IsLocation(LOCATION_HAND) or tc:IsLocation(LOCATION_STZONE) end,p,LOCATION_HAND|LOCATION_SZONE,0,nil)
		if #g>=6 then
			local ct=#g-3
			Duel.Hint(HINT_SELECTMSG,p,HINTMSG_TOGRAVE)
			local sg=g:Select(p,ct,ct,nil)
			local hg=sg:Filter(Card.IsLocation,nil,LOCATION_HAND)
			local fg=sg:Filter(Card.IsOnField,nil)
			if #hg>0 then Duel.SendtoGrave(hg,REASON_EFFECT|REASON_DISCARD) end
			if #fg>0 then Duel.Destroy(fg,REASON_EFFECT) end
		end
	end
end
