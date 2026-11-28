--Perishing Gloom Rift Dragon
--@str15 Void Summon
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	--Void Summon: 2+ Effect Monsters with different Levels
	EMU.AddVoidProcedure(c,id,function(mc) return mc:IsFaceup() and mc:IsType(TYPE_EFFECT) and mc:HasLevel() end,LOCATION_MZONE,0,2,5,s.goal)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_DISABLE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_ONFIELD,LOCATION_ONFIELD)
	e1:SetTarget(s.distg)
	c:RegisterEffect(e1)
end
function s.goal(sg,tp)
	local seen={}
	for tc in sg:Iter() do
		local lv=tc:GetLevel()
		if seen[lv] then return false end
		seen[lv]=true
	end
	return true
end
--column (0..4) of a card, seen from player tp
function s.col(c,tp)
	if not c:IsOnField() then return nil end
	local seq=c:GetSequence()
	local col
	if c:IsLocation(LOCATION_MZONE) then
		if seq==5 then col=1 elseif seq==6 then col=3 else col=seq end
	else
		if seq>4 then return nil end
		col=seq
	end
	if c:GetControler()~=tp then col=4-col end
	return col
end
function s.distg(e,tc)
	local h=e:GetHandler()
	if tc==h then return false end
	local tp=h:GetControler()
	local col=s.col(tc,tp)
	if col==nil then return false end
	if h:IsInExtraMZone() then return col==1 or col==3 end
	return col==s.col(h,tp)
end
