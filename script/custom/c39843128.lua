--Re : Darkness
local s,id=GetID()
function s.initial_effect(c)
	--Fusion Summon 1 "Lord of Darkness" Fusion Monster by shuffling materials from hand, field, GY, or face-up banished into the Deck
	local e1=Fusion.CreateSummonEff({
		handler=c,
		fusfilter=aux.FilterBoolFunction(Card.IsSetCard,0xe0d),
		matfilter=Card.IsAbleToDeck,
		extrafil=s.fextra,
		extraop=Fusion.ShuffleMaterial,
		stage2=s.stage2,
		extratg=s.extratg
	})
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCountLimit(1,id)
	c:RegisterEffect(e1)
end
s.listed_series={0xe0d}
function s.fextrafilter(c)
	return c:IsMonster() and c:IsAbleToDeck() and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
end
function s.fextra(e,tp,mg)
	if not Duel.IsPlayerAffectedByEffect(tp,EFFECT_NECRO_VALLEY) then
		return Duel.GetMatchingGroup(s.fextrafilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	end
	return Duel.GetMatchingGroup(s.fextrafilter,tp,LOCATION_REMOVED,0,nil)
end
function s.extratg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.stage2(e,tc,tp,sg,chk)
	if chk==1 and tc then
		--Cannot be destroyed by battle or card effects during this turn
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(3008)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
		e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
		tc:RegisterEffect(e2)
	end
end