--Archontes' Rite of Convergence
--@str0 Fusion Summon an "Archontes" Fusion Monster
--@str1 Place an "Archontes" Pendulum Monster in your Pendulum Zone
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	local e1=Fusion.CreateSummonEff({handler=c,fusfilter=aux.FilterBoolFunction(Card.IsSetCard,SET_ARCHONTES),extrafil=s.fextra,extraop=s.extraop,desc=aux.Stringid(id,0)})
	e1:SetCountLimit(1,{id,0})
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCondition(aux.exccon)
	e2:SetCost(Cost.SelfBanish)
	e2:SetTarget(s.pctg)
	e2:SetOperation(s.pcop)
	c:RegisterEffect(e2)
end
s.listed_series={SET_ARCHONTES}
function s.exfilter(c) return c:IsSetCard(SET_ARCHONTES) and c:IsMonster() and c:IsAbleToRemove() and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsCanBeFusionMaterial() end
function s.fextra(e,tp,mg)
	if Duel.IsExistingMatchingCard(function(tc) return tc:IsFaceup() and tc:IsSetCard(SET_ARCHONTES) and tc:IsType(TYPE_PENDULUM) end,tp,LOCATION_ONFIELD,0,1,nil) then
		return Duel.GetMatchingGroup(aux.NecroValleyFilter(s.exfilter),tp,LOCATION_GRAVE|LOCATION_EXTRA,0,nil),s.fcheck
	end
	return nil
end
function s.fcheck(tp,sg,fc) return sg:FilterCount(Card.IsLocation,nil,LOCATION_GRAVE|LOCATION_EXTRA)<=1 end
function s.extraop(e,tc,tp,sg)
	local rg=sg:Filter(Card.IsLocation,nil,LOCATION_GRAVE|LOCATION_EXTRA)
	if #rg>0 then
		Duel.Remove(rg,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
		sg:Sub(rg)
	end
end
function s.pcfilter(c) return c:IsSetCard(SET_ARCHONTES) and c:IsType(TYPE_PENDULUM) and not c:IsForbidden() end
function s.pctg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.CheckPendulumZones(tp) and Duel.IsExistingMatchingCard(s.pcfilter,tp,LOCATION_DECK,0,1,nil) end
end
function s.pcop(e,tp,eg,ep,ev,re,r,rp)
	if not Duel.CheckPendulumZones(tp) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local tc=Duel.SelectMatchingCard(tp,s.pcfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	if tc then Duel.MoveToField(tc,tp,tp,LOCATION_PZONE,POS_FACEUP,true) end
end
