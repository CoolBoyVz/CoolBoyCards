--Darkness Fusion
local s,id=GetID()
function s.initial_effect(c)
	--Fusion Summon 1 Fusion Monster that mentions a "Lord of Darkness" monster as material, using monsters from hand or Deck
	local e1=Fusion.CreateSummonEff({
		handler=c,
		fusfilter=aux.FilterBoolFunction(Card.ListsArchetypeAsMaterial,0xe0d),
		matfilter=aux.FilterBoolFunction(Card.IsLocation,LOCATION_HAND),
		extrafil=s.fextra,
		stage2=s.stage2,
		extratg=s.extratg
	})
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	c:RegisterEffect(e1)
end
s.listed_series={0xe0d}
function s.fextrafilter(c)
	return c:IsMonster() and c:IsAbleToGrave()
end
function s.fextra(e,tp,mg)
	return Duel.GetMatchingGroup(s.fextrafilter,tp,LOCATION_DECK,0,nil)
end
function s.extratg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetPossibleOperationInfo(0,CATEGORY_TOGRAVE,nil,0,tp,LOCATION_DECK)
end
function s.stage2(e,tc,tp,sg,chk)
	if chk==1 then
		--Cannot Special Summon monsters for the rest of the turn, except "Lord of Darkness" monsters
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(id,1))
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetTargetRange(1,0)
		e1:SetTarget(function(_,c) return not c:IsSetCard(0xe0d) end)
		e1:SetReset(RESET_PHASE+PHASE_END)
		Duel.RegisterEffect(e1,tp)
	end
end