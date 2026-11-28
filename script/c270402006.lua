--Eternal Morpher, the Draconian's Unity
--@str0 Both players Special Summon a banished monster
--@str1 Destroy your opponent's cards
--@str2 Both players Special Summon from the GY
--@str3 Special Summon a banished monster?
--@str4 Special Summon a monster from your GY?
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	Fusion.AddProcMixRep(c,true,true,aux.FilterBoolFunctionEx(Card.IsRace,RACE_DRAGON),1,99,s.matfilter)
	Pendulum.AddProcedure(c,false)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(function(e,tp) return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0 end)
	e1:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_REMOVED,LOCATION_REMOVED,1,nil,e) end end)
	e1:SetOperation(s.rmop)
	c:RegisterEffect(e1)
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_MATERIAL_CHECK)
	e0:SetValue(function(e,c) e:SetLabel(c:GetMaterial():FilterCount(Card.IsRace,nil,RACE_DRAGON)) end)
	c:RegisterEffect(e0)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetLabelObject(e0)
	e2:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION) and e:GetLabelObject():GetLabel()>0 end)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCost(s.gcost)
	e3:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.CheckPendulumZones(tp) end end)
	e3:SetOperation(s.gop)
	c:RegisterEffect(e3)
end
s.listed_series={SET_ETERNAL_MORPHER,SET_DRACONIAN,SET_RIFT}
function s.matfilter(c,fc,sumtype,tp)
	return c:IsSetCard(SET_ETERNAL_MORPHER,fc,sumtype,tp) or c:IsSetCard(SET_DRACONIAN,fc,sumtype,tp) or c:IsSetCard(SET_RIFT,fc,sumtype,tp)
end
function s.rmfilter(c,e)
	local p=c:GetControler()
	return c:IsFaceup() and c:IsMonster() and c:IsLevelBelow(7) and c:IsCanBeSpecialSummoned(e,0,p,false,false) and Duel.GetLocationCount(p,LOCATION_MZONE)>0
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	for _,p in ipairs({tp,1-tp}) do
		local g=Duel.GetMatchingGroup(function(tc) return tc:IsControler(p) and s.rmfilter(tc,e) end,p,LOCATION_REMOVED,0,nil)
		if #g>0 and Duel.SelectYesNo(p,aux.Stringid(id,3)) then
			Duel.Hint(HINT_SELECTMSG,p,HINTMSG_SPSUMMON)
			Duel.SpecialSummonStep(g:Select(p,1,1,nil):GetFirst(),0,p,p,false,false,POS_FACEUP)
		end
	end
	Duel.SpecialSummonComplete()
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(nil,tp,0,LOCATION_ONFIELD,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local ct=e:GetLabelObject():GetLabel()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectMatchingCard(tp,nil,tp,0,LOCATION_ONFIELD,1,ct,nil)
	if #g>0 then Duel.HintSelection(g) Duel.Destroy(g,REASON_EFFECT) end
end
function s.cfilter(c) return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsAbleToGraveAsCost() end
function s.gcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_EXTRA,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_EXTRA,0,1,1,nil),REASON_COST)
end
function s.gfilter(c,e,p)
	if not (c:IsMonster() and c:IsCanBeSpecialSummoned(e,0,p,false,false)) then return false end
	if c:IsType(TYPE_LINK) then return c:IsLinkBelow(3) end
	if c:IsType(TYPE_XYZ) then return c:IsRankBelow(6) end
	return c:IsLevelBelow(8)
end
function s.gop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local mine=false
	for _,p in ipairs({tp,1-tp}) do
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.gfilter),p,LOCATION_GRAVE,0,nil,e,p)
		if #g>0 and Duel.GetLocationCount(p,LOCATION_MZONE)>0 and Duel.SelectYesNo(p,aux.Stringid(id,4)) then
			Duel.Hint(HINT_SELECTMSG,p,HINTMSG_SPSUMMON)
			if Duel.SpecialSummonStep(g:Select(p,1,1,nil):GetFirst(),0,p,p,false,false,POS_FACEUP) and p==tp then mine=true end
		end
	end
	Duel.SpecialSummonComplete()
	if mine and c:IsRelateToEffect(e) then EMU.PlaceInPZone(c,tp,false) end
end
