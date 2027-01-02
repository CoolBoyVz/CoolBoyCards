--Traptrix Hole Preparations
local s,id=GetID()
local SET_HOLE=0x4c

function s.initial_effect(c)
	--Reveal 3 "Hole" Normal Trap Cards with different names from your Deck;
	--your opponent randomly picks 1 for you to Set to your field, and you shuffle the rest into your Deck.
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
s.listed_series={SET_HOLE}

function s.filter(c)
	return c:IsSetCard(SET_HOLE) and c:IsNormalTrap() and c:IsSSetable()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_DECK,0,nil)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and g:GetClassCount(Card.GetCode)>=3 end
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_DECK,0,nil)
	if g:GetClassCount(Card.GetCode)<3 or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	local sg=aux.SelectUnselectGroup(g,e,tp,3,3,aux.dncheck,1,tp,HINTMSG_CONFIRM)
	if #sg==3 then
		Duel.ConfirmCards(1-tp,sg)
		Duel.ShuffleDeck(tp)
		local cg=sg:RandomSelect(1-tp,1)
		local tc=cg:GetFirst()
		if tc then
			Duel.SSet(tp,tc)
		end
	end
end