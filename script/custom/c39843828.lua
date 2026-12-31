--Erika - Paladin Queen of Flaring
local s,id=GetID()

function s.initial_effect(c)
	--Effect 1: During the Main Phase, when a monster activates its effect during the turn it was Special Summoned (Quick Effect):
	--Special Summon this card from your hand, then, you can banish that monster until the End Phase.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	--Effect 2: Target cards your opponent controls, up to the difference between the cards you control and your opponent's;
	--destroy them.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,{id,1})
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
end

--Effect 1: Main Phase, monster activated its effect during the turn it was Special Summoned
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	if not Duel.IsMainPhase() then return false end
	local rc=re:GetHandler()
	return re:IsActiveType(TYPE_MONSTER) and rc:IsStatus(STATUS_SPSUMMON_TURN)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	if re:GetHandler():IsRelateToEffect(re) and re:GetHandler():IsAbleToRemove() then
		if Duel.SetPossibleOperationInfo then
			Duel.SetPossibleOperationInfo(0,CATEGORY_REMOVE,eg,1,0,0)
		end
	end
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		local rc=re:GetHandler()
		if rc:IsRelateToEffect(re) and rc:IsLocation(LOCATION_MZONE) and rc:IsAbleToRemove()
			and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then --str2 in .cdb
			Duel.BreakEffect()
			if Duel.Remove(rc,POS_FACEUP,REASON_EFFECT|REASON_TEMPORARY)>0 then
				--Return it to the field during the End Phase
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
				e1:SetCode(EVENT_PHASE|PHASE_END)
				e1:SetReset(RESET_PHASE|PHASE_END)
				e1:SetLabelObject(rc)
				e1:SetCountLimit(1)
				e1:SetOperation(s.retop)
				Duel.RegisterEffect(e1,tp)
			end
		end
	end
end
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local rc=e:GetLabelObject()
	if rc and rc:IsLocation(LOCATION_REMOVED) then
		Duel.ReturnToField(rc)
	end
end

--Effect 2: Destroy opponent's cards up to the difference between cards you control and opponent controls
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local diff=math.abs(Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,0)-Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD))
	if chkc then return chkc:IsControler(1-tp) and chkc:IsOnField() end
	if chk==0 then return diff>0 and Duel.IsExistingTarget(nil,tp,0,LOCATION_ONFIELD,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectTarget(tp,nil,tp,0,LOCATION_ONFIELD,1,diff,nil)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetTargetCards(e)
	if #g>0 then
		Duel.Destroy(g,REASON_EFFECT)
	end
end