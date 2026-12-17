--SPYRAL Report
local s,id=GetID()
function s.initial_effect(c)
	--Reveal any number of monsters that mention "SPYRAL Super Agent"; look at the top (revealed + 4) cards of opponent's Deck and rearrange them
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
s.listed_series={0xee}
s.listed_names={41091257}
function s.cfilter(c)
	return c:IsMonster() and c:ListsCode(41091257) and not c:IsPublic()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local maxc=Duel.GetFieldGroupCount(tp,0,LOCATION_DECK)-4
	if chk==0 then return maxc>=1 and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND,0,1,maxc,nil)
	Duel.ConfirmCards(1-tp,g)
	Duel.ShuffleHand(tp)
	e:SetLabel(#g)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetTargetParam(e:GetLabel()+4)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local ct=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
	if Duel.GetFieldGroupCount(tp,0,LOCATION_DECK)<ct then return end
	local g=Duel.GetDecktopGroup(1-tp,ct)
	Duel.ConfirmCards(tp,g)
	Duel.SortDecktop(tp,1-tp,ct)
end