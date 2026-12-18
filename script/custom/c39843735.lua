--Heretic of Albaz
local s,id=GetID()
function s.initial_effect(c)
	--Name becomes "Fallen of Albaz" while in the hand, on the field, or in the GY
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_CHANGE_CODE)
	e1:SetRange(LOCATION_HAND|LOCATION_MZONE|LOCATION_GRAVE)
	e1:SetValue(68468459)
	c:RegisterEffect(e1)
	--Quick Effect (hand): send 1 card you control to GY; Fusion Summon using this card and opponent's GY
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_REMOVE|CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_HAND)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER|TIMING_MAIN_END|TIMING_END_PHASE)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.fuscost)
	e2:SetTarget(s.fustg)
	e2:SetOperation(s.fusop)
	c:RegisterEffect(e2)
end
s.listed_names={68468459} --Fallen of Albaz

function s.matfilter(c,e)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
		and (not e or not c:IsImmuneToEffect(e))
end
function s.fusfilter(fc,e,tp,mg,gc,costc,chkf)
	if not (fc:IsType(TYPE_FUSION) and fc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)) then
		return false
	end
	if Duel.GetLocationCountFromEx(tp,tp,costc,fc)<=0 then
		return false
	end
	local fmg=mg:Filter(Card.IsCanBeFusionMaterial,nil,fc)
	if not fmg:IsContains(gc) then return false end
	return fc:CheckFusionMaterial(fmg,gc,chkf)
end
function s.has_valid_fusion(e,tp,c,costc,chkf)
	if not c:IsLocation(LOCATION_HAND) or not c:IsAbleToRemove() then return false end
	local mg=Duel.GetMatchingGroup(s.matfilter,tp,0,LOCATION_GRAVE,nil)
	mg:AddCard(c)
	return Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,c,costc,chkf)
end
function s.costfilter(cc,e,tp,c)
	return cc:IsAbleToGraveAsCost() and s.has_valid_fusion(e,tp,c,cc,PLAYER_NONE)
end
function s.fuscost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		e:SetLabel(100)
		return true
	end
	local c=e:GetHandler()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_ONFIELD,0,1,1,nil,e,tp,c)
	Duel.SendtoGrave(g,REASON_COST)
end
function s.fustg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local c=e:GetHandler()
		if e:GetLabel()==100 then
			e:SetLabel(0)
			return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_ONFIELD,0,1,nil,e,tp,c)
		else
			return s.has_valid_fusion(e,tp,c,nil,tp)
		end
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_GRAVE)
end
function s.fusop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsLocation(LOCATION_HAND) or not c:IsAbleToRemove() then return end
	local mat_f=(aux and aux.NecroValleyFilter) and aux.NecroValleyFilter(s.matfilter) or s.matfilter
	local mg=Duel.GetMatchingGroup(mat_f,tp,0,LOCATION_GRAVE,nil,e)
	mg:AddCard(c)
	local chkf=tp
	local sg=Duel.GetMatchingGroup(s.fusfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg,c,nil,chkf)
	if #sg>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local tc=sg:Select(tp,1,1,nil):GetFirst()
		local fmg=mg:Filter(Card.IsCanBeFusionMaterial,nil,tc)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)
		local mat=Duel.SelectFusionMaterial(tp,tc,fmg,c,chkf)
		if not mat or #mat==0 then return end
		tc:SetMaterial(mat)
		Duel.Remove(mat,POS_FACEUP,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)
		Duel.BreakEffect()
		Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		tc:CompleteProcedure()
	end
end