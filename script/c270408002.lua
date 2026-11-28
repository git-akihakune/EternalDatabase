--Soulburner Overdrive
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
local WIN_REASON_OVERDRIVE=0x60
function s.initial_effect(c)
	EMU.RegisterSoulburnerTracker()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
s.listed_series={SET_SOULBURNER}
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	--this card itself is the (streak+1)-th consecutive "Soulburner" effect resolving in this Chain
	if EMU.SB.streak+1>=17 then
		Duel.Win(tp,WIN_REASON_OVERDRIVE)
		return
	end
	local cl=Duel.GetCurrentChain()
	if cl>=1 and cl<=3 then
		EMU.SB.after=false
		local c=e:GetHandler()
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_CHAIN_END)
		e1:SetCountLimit(1)
		e1:SetReset(RESET_CHAIN)
		e1:SetLabel(0)
		local list={}
		for _,tc in ipairs(EMU.SB.activated) do table.insert(list,tc) end
		--remember whether another "Soulburner" card resolved after this one
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_CHAIN_SOLVED)
		e2:SetReset(RESET_CHAIN)
		e2:SetOperation(function(_,_,_,_,_,sre) if sre:GetHandler():IsSetCard(SET_SOULBURNER) then e1:SetLabel(1) end end)
		Duel.RegisterEffect(e2,tp)
		e1:SetOperation(function(ce)
			if ce:GetLabel()==0 then
				local g=Group.CreateGroup()
				for _,tc in ipairs(list) do if tc:IsAbleToRemove() and not tc:IsLocation(LOCATION_REMOVED) then g:AddCard(tc) end end
				if #g>0 then Duel.Hint(HINT_CARD,0,id) Duel.Remove(g,POS_FACEUP,REASON_EFFECT) end
			end
		end)
		Duel.RegisterEffect(e1,tp)
	end
end
