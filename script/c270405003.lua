--The Winged Dragon of Ra: Eternal Morpher Form
--@str0 Pendulum Summon (also Divine-Beasts from the GY)
--@str1 Tribute 3 monsters from either side of the field
--@str2 Banish this card
--@str3 Tribute all other monsters you control to gain ATK/DEF
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	Pendulum.AddProcedure(c)
	EMU.AddGodPendulum(c,id,0)
	EMU.AddGodSummon(c,id,1)
	--ATK/DEF = Tributed monsters' total
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_MATERIAL_CHECK)
	e0:SetValue(s.valcheck)
	c:RegisterEffect(e0)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,3))
	e1:SetCategory(CATEGORY_RELEASE+CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(s.cost)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
end
function s.valcheck(e,c)
	if not c:IsSummonType(SUMMON_TYPE_TRIBUTE) then return end
	local g=c:GetMaterial()
	local atk=g:GetSum(function(tc) return math.max(tc:GetPreviousAttackOnField(),0) end)
	local def=g:GetSum(function(tc) return math.max(tc:GetPreviousDefenseOnField(),0) end)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetCode(EFFECT_SET_BASE_ATTACK)
	e1:SetValue(atk)
	e1:SetReset(RESET_EVENT|(RESETS_STANDARD&~RESET_TOFIELD))
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_SET_BASE_DEFENSE)
	e2:SetValue(def)
	c:RegisterEffect(e2)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local g=Duel.GetReleaseGroup(tp):Filter(aux.TRUE,c)
	if chk==0 then return #g>0 end
	local atk=g:GetSum(function(tc) return math.max(tc:GetAttack(),0) end)
	local def=g:GetSum(function(tc) return tc:IsType(TYPE_LINK) and 0 or math.max(tc:GetDefense(),0) end)
	e:SetLabel(atk,def)
	Duel.Release(g,REASON_COST)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		local atk,def=e:GetLabel()
		c:UpdateAttack(atk,RESET_EVENT|RESETS_STANDARD_DISABLE)
		c:UpdateDefense(def,RESET_EVENT|RESETS_STANDARD_DISABLE)
	end
end
