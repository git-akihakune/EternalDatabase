--The Draconians' Final Wish
--@str0 Add or Special Summon a Tuner, Dark Tuner or Synchro Monster
--@str1 Add "Eternal Morpher Formless Core" or a "Draconian" monster
--@str14 Synchro Summon (1 Tuner + 1+ non-Tuners)
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
local CARD_FORMLESS_CORE=270401002
function s.initial_effect(c)
	c:EnableReviveLimit()
	--Link-3: 2+ Effect Monsters, including a "Draconian" monster / Level 8 Synchro: 1 Tuner + 1+ non-Tuners
	Link.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsType,TYPE_EFFECT),2,3,s.lcheck)
	EMU.AddFixedSynchroProcedure(c,id,8,nil,nil,1,99,14)
	--Special Summons must use the zones this card points to
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e0:SetCode(EFFECT_FORCE_MZONE)
	e0:SetRange(LOCATION_MZONE)
	e0:SetTargetRange(1,1)
	e0:SetValue(s.zoneval)
	c:RegisterEffect(e0)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(function(e,tp,eg) local lg=e:GetHandler():GetLinkedGroup() return eg:IsExists(function(tc) return lg:IsContains(tc) end,1,nil) end)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetTarget(s.th2tg)
	e2:SetOperation(s.th2op)
	c:RegisterEffect(e2)
end
s.listed_series={SET_DRACONIAN}
s.listed_names={CARD_FORMLESS_CORE}
function s.lcheck(g,lc,sumtype,tp) return g:IsExists(Card.IsSetCard,1,nil,SET_DRACONIAN,lc,sumtype,tp) end
function s.zoneval(e,fp,rp,r)
	if r~=LOCATION_REASON_TOFIELD then return 0xff end
	local z=e:GetHandler():GetLinkedZone(fp)&ZONES_MMZ
	local free=0
	for i=0,4 do
		if z&(1<<i)~=0 and not Duel.GetFieldCard(fp,LOCATION_MZONE,i) then free=free|(1<<i) end
	end
	if free==0 then return 0xff end
	return free|ZONES_EMZ
end
function s.tgfilter(c,e,tp)
	return (c:IsType(TYPE_TUNER) or c:IsType(TYPE_SYNCHRO)) and c:IsCanBeEffectTarget(e)
		and (c:IsAbleToHand() or (Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)))
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and s.tgfilter(chkc,e,tp) end
	if chk==0 then return Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil,e,tp)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	aux.ToHandOrElse(tc,tp,function(c) return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end,
		function(c)
			if Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP) then c:NegateEffects(e:GetHandler()) end
			Duel.SpecialSummonComplete()
		end,aux.Stringid(id,0))
end
function s.th2filter(c)
	return (c:IsCode(CARD_FORMLESS_CORE) or (c:IsSetCard(SET_DRACONIAN) and c:IsMonster())) and (not c:IsLocation(LOCATION_EXTRA) or c:IsFaceup()) and c:IsAbleToHand()
end
function s.th2tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.th2filter,tp,LOCATION_DECK|LOCATION_EXTRA|LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_EXTRA|LOCATION_GRAVE)
end
function s.th2op(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.th2filter),tp,LOCATION_DECK|LOCATION_EXTRA|LOCATION_GRAVE,0,1,1,nil)
	if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
end
