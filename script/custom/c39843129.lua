--Return of Darkness
local s,id=GetID()
function s.initial_effect(c)
	--Fusion Summon 1 "Lord of Darkness" Fusion Monster by banishing materials from hand, field, or GY
	local e1=Fusion.CreateSummonEff({
		handler=c,
		fusfilter=aux.FilterBoolFunction(Card.IsSetCard,0xe0d),
		matfilter=Card.IsAbleToRemove,
		extrafil=s.fextra,
		extraop=Fusion.BanishMaterial,
		extratg=s.extratg
	})
	e1:SetDescription(aux.Stringid(id,0))
	c:RegisterEffect(e1)
end
s.listed_series={0xe0d}
function s.fextra(e,tp,mg)
	if not Duel.IsPlayerAffectedByEffect(tp,EFFECT_NECRO_VALLEY) then
		return Duel.GetMatchingGroup(Fusion.IsMonsterFilter(Card.IsAbleToRemove),tp,LOCATION_GRAVE,0,nil)
	end
	return nil
end
function s.extratg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE)
end