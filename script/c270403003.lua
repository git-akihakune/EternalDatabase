--Eternal Morpher, the Soulkeeper of Vanished Realm
--@str0 Destroy this card and add a Pendulum Monster from your Extra Deck
--@str1 Send a Pendulum Monster to the GY and destroy a card
--@str2 Banish it and gain its ATK, DEF and effects
--@str3 Special Summon "Eternal Morpher Origin" or "Eternal Morpher Formless Core" from your GY?
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
local CARD_ORIGIN=270401001
local CARD_FORMLESS_CORE=270401002
function s.initial_effect(c)
	Pendulum.AddProcedure(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOGRAVE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_REMOVE)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(2,id)
	e4:SetCondition(function(e,tp,eg) return eg:IsExists(s.cpfilter,1,nil) end)
	e4:SetTarget(s.cptg)
	e4:SetOperation(s.cpop)
	c:RegisterEffect(e4)
end
s.listed_series={SET_ETERNAL_MORPHER}
s.listed_names={CARD_ORIGIN,CARD_FORMLESS_CORE}
function s.thfilter(c) return c:IsFaceup() and c:IsSetCard(SET_ETERNAL_MORPHER) and c:IsType(TYPE_PENDULUM) and c:IsAbleToHand() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsDestructable() and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_EXTRA,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_EXTRA)
end
function s.spfilter(c,e,tp) return c:IsCode(CARD_ORIGIN,CARD_FORMLESS_CORE) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not (c:IsRelateToEffect(e) and Duel.Destroy(c,REASON_EFFECT)>0) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_EXTRA,0,1,1,nil)
	if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
		Duel.ConfirmCards(1-tp,g)
		local sg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,nil,e,tp)
		if #sg>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			Duel.SpecialSummon(sg:Select(tp,1,1,nil),0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
function s.exfilter(c) return c:IsFaceup() and c:IsSetCard(SET_ETERNAL_MORPHER) and c:IsType(TYPE_PENDULUM) and c:IsAbleToGrave() end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.exfilter,tp,LOCATION_EXTRA,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_EXTRA)
	Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,nil,1,PLAYER_ALL,LOCATION_ONFIELD)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.exfilter,tp,LOCATION_EXTRA,0,1,1,nil)
	if #g>0 and Duel.SendtoGrave(g,REASON_EFFECT)>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local dg=Duel.SelectMatchingCard(tp,nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
		if #dg>0 then Duel.BreakEffect() Duel.HintSelection(dg) Duel.Destroy(dg,REASON_EFFECT) end
	end
end
function s.cpfilter(c) return c:IsSetCard(SET_ETERNAL_MORPHER) and c:IsType(TYPE_PENDULUM) and c:IsLocation(LOCATION_GRAVE) and c:IsAbleToRemove() end
function s.cptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=eg:Filter(s.cpfilter,nil)
	if chk==0 then return #g>0 end
	Duel.SetTargetCard(g)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
function s.cpop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetTargetCards(e):Filter(s.cpfilter,nil)
	if #g==0 then return end
	local tc=g:GetFirst()
	if #g>1 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE) tc=g:Select(tp,1,1,nil):GetFirst() end
	if Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)>0 and c:IsRelateToEffect(e) and c:IsFaceup() then
		c:UpdateAttack(math.max(tc:GetBaseAttack(),0),RESETS_STANDARD_PHASE_END)
		c:UpdateDefense(math.max(tc:GetBaseDefense(),0),RESETS_STANDARD_PHASE_END)
		c:CopyEffect(tc:GetOriginalCodeRule(),RESETS_STANDARD_PHASE_END,1)
	end
end
