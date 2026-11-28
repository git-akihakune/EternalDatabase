--Slifer the Sky Dragon: Eternal Morpher Form
--@str0 Pendulum Summon (also Divine-Beasts from the GY)
--@str1 Tribute 3 monsters from either side of the field
--@str2 Banish this card
--@str3 Decrease ATK/DEF by 2000
--@str4 Place this card in your Pendulum Zone
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	Pendulum.AddProcedure(c)
	EMU.AddGodPendulum(c,id,0)
	EMU.AddGodSummon(c,id,1)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(function(e,c) return Duel.GetFieldGroupCount(c:GetControler(),LOCATION_HAND,0)*1000 end)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,3))
	e3:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE+CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(function(e,tp,eg) return eg:IsExists(Card.IsControler,1,nil,1-tp) end)
	e3:SetOperation(s.atkop)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e4)
	local e5=e3:Clone()
	e5:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
	c:RegisterEffect(e5)
	EMU.AddPZoneTrigger(c,id,4,EMU.PZ_DESTROYED)
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local dg=Group.CreateGroup()
	for tc in eg:Filter(function(tc) return tc:IsControler(1-tp) and tc:IsFaceup() and tc:IsLocation(LOCATION_MZONE) end,nil):Iter() do
		local pa,pd=tc:GetAttack(),tc:GetDefense()
		tc:UpdateAttack(-2000,RESET_EVENT|RESETS_STANDARD,c)
		if not tc:IsType(TYPE_LINK) then tc:UpdateDefense(-2000,RESET_EVENT|RESETS_STANDARD,c) end
		if (pa>0 and tc:GetAttack()==0) or (not tc:IsType(TYPE_LINK) and pd>0 and tc:GetDefense()==0) then dg:AddCard(tc) end
	end
	if #dg>0 then Duel.Destroy(dg,REASON_EFFECT) end
end
