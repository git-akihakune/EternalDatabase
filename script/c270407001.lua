--Chronocrash Rift Emperor
--@str15 Void Summon
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	--Void Summon: 1 card from each of the last 4 turns, still on the field since that turn
	EMU.AddVoidProcedure(c,id,s.matfilter,LOCATION_ONFIELD,LOCATION_ONFIELD,4,4,s.goal)
	--"once per turn" effects become "once per Duel" while this card is in the Void (Monster) Zone
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(1,1)
	e1:SetValue(function(e,re,tp) return s.used[re]==true end)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetOperation(function(e,tp,eg,ep,ev,re) local _,max=re:GetCountLimit() if max and max>0 then s.used[re]=true end end)
	c:RegisterEffect(e2)
end
s.used=setmetatable({},{__mode="k"})
function s.matfilter(c,tp)
	return c:GetTurnID()>=Duel.GetTurnCount()-3 and c:GetTurnID()>0
end
function s.goal(sg,tp)
	local seen={}
	for tc in sg:Iter() do
		local t=tc:GetTurnID()
		if seen[t] then return false end
		seen[t]=true
	end
	return true
end
