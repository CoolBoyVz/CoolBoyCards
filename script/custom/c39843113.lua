--Darkness Banishment Return
local s,id=GetID()
function s.initial_effect(c)
	--Fusion Summon 1 "Lord of Darkness" Fusion Monster by shuffling face-up banished monsters into the Deck
	local e1=Fusion.CreateSummonEff(c,aux.FilterBoolFunction(Card.IsSetCard,0xe0d),aux.FALSE,s.fextra,Fusion.ShuffleMaterial)
	e1:SetDescription(aux.Stringid(id,0))
	c:RegisterEffect(e1)
end
s.listed_series={0xe0d}
function s.fextrafilter(c)
	return c:IsMonster() and c:IsFaceup() and c:IsAbleToDeck()
end
function s.fextra(e,tp,mg)
	return Duel.GetMatchingGroup(s.fextrafilter,tp,LOCATION_REMOVED,0,nil)
end