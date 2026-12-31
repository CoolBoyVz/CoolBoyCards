--LaMoon's Locket
local s,id=GetID()

function s.initial_effect(c)
	--Discard 1 card; add 2 Fairy monsters from your Deck to your hand
	--with 1500 or less ATK and 1500 or more DEF, whose total Levels exactly equal 8.
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end

--Cost: Discard 1 card (excluding this card itself)
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST|REASON_DISCARD,e:GetHandler())
end

--Filter: Fairy monster with <=1500 ATK, >=1500 DEF, has a Level, and can be added to hand
function s.thfilter(c)
	return c:IsRace(RACE_FAIRY) and c:IsAttackBelow(1500) and c:IsDefenseAbove(1500)
		and c:HasLevel() and c:IsAbleToHand()
end

--Group check: exactly 2 monsters whose total Levels equal 8
function s.rescon(sg,e,tp,mg)
	return sg:GetSum(Card.GetLevel)==8
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
		return aux.SelectUnselectGroup(g,e,tp,2,2,s.rescon,0)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_DECK)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
	local sg=aux.SelectUnselectGroup(g,e,tp,2,2,s.rescon,1,tp,HINTMSG_ATOHAND)
	if #sg==2 then
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,sg)
	end
end